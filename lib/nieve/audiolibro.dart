import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../datos/preferencias.dart';
import '../datos/repositorio.dart';
import '../idioma/idioma.dart';
import 'estudio.dart';
import 'hablado.dart';
import 'intencion.dart' show simplificar;
import 'voz.dart';

/// Una frase para leer y de dónde sale.
typedef Trozo = ({String edicion, int pagina, String tema, String texto});

/// Parte en frases que la voz del sistema lee sin cortarse, para parar pronto y seguir donde quedó.
List<String> enFrases(String s, [int largo = 260]) {
  final r = <String>[];
  for (final f in s.split(RegExp(r'(?<=[.!?…:;])\s+'))) {
    if (r.isNotEmpty && r.last.length + f.length < largo && r.last.length < 60) {
      r.last = '${r.last} $f';
    } else {
      r.add(f);
    }
  }
  return [for (final x in r) if (x.trim().isNotEmpty) x.trim()];
}

/// Lo que se lee desde [pagina] de [edicion] hasta el final de lo que la persona tiene.
List<Trozo> trozosDesde(Estudio e, String edicion, int pagina) {
  final l = e.pasajes, i = l.indexWhere((p) => p.edicion == edicion && p.pagina >= pagina);
  final r = <Trozo>[];
  String? tema;
  for (final p in i < 0 ? const <Pasaje>[] : l.skip(i)) {
    void poner(String s) => r.add((edicion: p.edicion, pagina: p.pagina, tema: p.tema, texto: s));
    if (p.tema != tema) poner('${p.tema}.');
    tema = p.tema;
    enFrases(p.texto).forEach(poner);
  }
  return r;
}

/// Lo que se pide con «activa el audiolibro por 1 hora y 25 minutos» o «para el audiolibro». Nulo si no se habla de él.
({bool parar, bool empezar, Duration? tiempo})? pedidoAudiolibro(String texto) {
  final s = simplificar(texto).replaceAll(RegExp(r'audio (?=libro|book)'), 'audio');
  if (!RegExp(r'\baudio(?:libro|book)s?\b').hasMatch(s)) return null;
  final empezar = RegExp(r'\b(?:activ\w*|enciend\w*|pon|ponme|ponlo|empiez\w*|empez\w*|inici\w*|comienz\w*|sigue|continua|reanuda|quiero|leeme|start|play|turn on|resume|activate|begin)\b').hasMatch(s);
  final parar = !empezar && RegExp(r'\b(?:para|pare|parar|paralo|deten\w*|apag\w*|desactiv\w*|quita\w*|termina\w*|callate|stop|turn off|end|pause|pausa)\b').hasMatch(s);
  final w = s.split(RegExp('[^a-z0-9ñ]+'))..removeWhere((x) => x.isEmpty);
  const en = {'one': 1, 'an': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'ten': 10, 'fifteen': 15, 'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50, 'sixty': 60, 'ninety': 90};
  var min = 0;
  for (var i = 0; i < w.length; i++) {
    final hora = RegExp(r'^(?:horas?|hours?|h)$').hasMatch(w[i]), minuto = RegExp(r'^(?:minutos?|minutes?|min|mins)$').hasMatch(w[i]);
    if (!hora && !minuto) continue;
    // El número más largo que acabe justo delante: «una hora», «noventa minutos», «25 minutos».
    int? n;
    for (var j = i - 1; j >= 0 && j >= i - 4; j--) {
      if (numeroEn(w, j) case (final v, final k) when k == i) n = v;
    }
    n ??= i > 0 ? en[w[i - 1]] ?? (w[i - 1] == 'un' || w[i - 1] == 'una' ? 1 : null) : null;
    if (hora && i > 0 && w[i - 1] == 'media' || hora && i > 1 && w[i - 2] == 'half') {
      min += 30;
      continue;
    }
    if (n == null) continue;
    min += hora ? n * 60 : n;
    final tras = w.skip(i + 1).take(4).join(' ');
    if (hora && RegExp(r'^(?:y media\b|and a half\b)').hasMatch(tras)) min += 30;
    if (hora && RegExp(r'^y cuarto\b').hasMatch(tras)) min += 15;
  }
  return (parar: parar, empezar: empezar || min > 0, tiempo: min == 0 ? null : Duration(minutes: min.clamp(1, 12 * 60)));
}

String tiempoDicho(Duration d) {
  final m = (d.inSeconds / 60).ceil(), h = m ~/ 60, r = m % 60;
  final hs = h == 0 ? null : h == 1 ? tr('1 hora') : trf('{0} horas', [h]);
  final ms = r == 0 && h > 0 ? null : r == 1 ? tr('1 minuto') : trf('{0} minutos', [r]);
  return hs == null ? ms! : ms == null ? hs : trf('{0} y {1}', [hs, ms]);
}

/// El libro leído en voz alta, también con la pantalla apagada. Solo hay voz en Android.
class Audiolibro extends ChangeNotifier {
  Audiolibro(this._repo, this._prefs, {bool? disponible}) : disponible = disponible ?? Platform.isAndroid {
    if (this.disponible) canal.setMethodCallHandler((c) async => c.method == 'cambio' ? _cambio(c.arguments as Map<Object?, Object?>) : null);
  }
  static const canal = MethodChannel('cis/audiolibro');
  final Repositorio _repo;
  final Preferencias _prefs;
  final bool disponible;

  var _trozos = const <Trozo>[];
  var _indice = 0;

  /// Lo que suena no es el libro, sino un texto suelto: no mueve la página guardada.
  var suelto = false;
  var abierto = false, sonando = false;

  /// Lo que falta para que pare solo. Nulo: hasta que la persona lo pare.
  Duration? quedan;
  String? fallo;
  Trozo? get actual => _indice < _trozos.length ? _trozos[_indice] : null;

  /// Verdadero si había algo que leer desde ahí.
  Future<bool> empezar(String edicion, int pagina, {Duration? tiempo}) async => _leer(trozosDesde(await Estudio.paraLeer(), edicion, pagina), tiempo);

  /// Lee un texto que no es del libro, como el resumen del mes.
  Future<bool> contar(String tema, List<String> parrafos) =>
      _leer([for (final p in parrafos) for (final f in enFrases(p)) (edicion: '', pagina: 0, tema: tema, texto: f)], null);

  Future<bool> _leer(List<Trozo> l, Duration? tiempo) async {
    if (l.isEmpty) return false;
    final voz = Voz.actual..ajustar(_prefs);
    await voz.callar();
    if (voz.oyendo) await voz.detener();
    _trozos = l;
    _indice = 0;
    suelto = l.first.edicion.isEmpty;
    fallo = null;
    final f = File('${Directory.systemTemp.path}/audiolibro.json');
    await f.writeAsString(jsonEncode([for (final t in l) paraVoz(t.texto)]));
    try {
      await canal.invokeMethod<void>('empezar', {
        'ruta': f.path,
        'tiempo': tiempo?.inMilliseconds,
        'velocidad': voz.velocidad,
        'tono': voz.tono,
        // La voz es española: la despedida no se traduce.
        'despedida': 'Ha pasado el tiempo que me pidió. Guardo la página para la próxima vez.',
        'textoPausar': tr('Pausar'),
        'textoSeguir': tr('Seguir'),
        'textoParar': tr('Parar'),
      });
    } on PlatformException catch (e) {
      throw VozNoDisponible(tr(e.message ?? 'No se pudo usar la voz.'));
    }
    abierto = sonando = true;
    quedan = tiempo;
    notifyListeners();
    return true;
  }

  Future<void> pausar() => canal.invokeMethod('pausar');
  Future<void> seguir() => canal.invokeMethod('seguir');
  Future<void> parar() => canal.invokeMethod('parar');

  /// Al volver a la app se pregunta por dónde va.
  Future<void> alDia() async {
    if (!disponible || !abierto) return;
    _cambio(await canal.invokeMapMethod<Object?, Object?>('estado') ?? {'indice': _indice, 'estado': 'parado'});
  }

  void _cambio(Map<Object?, Object?> d) {
    if (_trozos.isEmpty) return;
    final antes = actual;
    _indice = d['indice'] as int? ?? _indice;
    sonando = d['estado'] == 'suena';
    abierto = d['estado'] != 'parado';
    fallo = d['fallo'] as String?;
    quedan = switch (d['quedan']) {
      final int n => Duration(milliseconds: n),
      _ => null,
    };
    final a = actual;
    if (!suelto && a != null && (a.edicion != antes?.edicion || a.pagina != antes?.pagina || !abierto)) unawaited(_repo.guardarPagina(a.edicion, a.pagina));
    notifyListeners();
  }

  @override
  void dispose() {
    if (disponible) canal.setMethodCallHandler(null);
    super.dispose();
  }
}
