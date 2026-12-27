import '../idioma/idioma.dart';
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../datos/preferencias.dart';

/// Modelo de voz que se descarga una vez, con permiso. No va en el instalador.
const modeloVoz = (nombre: 'vosk-model-small-es-0.42', tamano: '39,8 MB', licencia: 'Apache 2.0', origen: 'huggingface.co');

enum EstadoModelo { falta, descargando, comprobando, listo }

/// Lo que se acaba de oír. Con dos reconocedores, [gramatica] es la lectura del que solo conoce las frases dadas.
class Oido {
  const Oido({this.libre = '', this.gramatica = '', this.confianza = 0, required this.fin});
  final String libre, gramatica;

  /// La menor de las palabras de [gramatica], de 0 a 1.
  final double confianza;

  /// Falso mientras la persona sigue hablando.
  final bool fin;
}

class VozNoDisponible implements Exception {
  const VozNoDisponible(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

/// Oído y habla de Nieve. Todo ocurre en el dispositivo y el audio no se guarda.
abstract class Voz extends ChangeNotifier {
  /// La de este dispositivo. Las pruebas ponen una falsa.
  static Voz actual = Platform.isAndroid ? VozAndroid() : SinVoz();

  /// Si este dispositivo puede escuchar.
  bool get disponible;
  EstadoModelo modelo = EstadoModelo.falta;

  /// Parte descargada, de 0 a 1.
  double avance = 0;
  var oyendo = false, hablando = false;

  /// Si hay una voz española instalada que funcione sin Internet. Nulo mientras no se sabe.
  bool? hayHabla;

  double velocidad = 1, tono = 1;
  bool get lista => disponible && modelo == EstadoModelo.listo;

  /// Lee el estado del modelo y de las voces del sistema.
  Future<void> preparar();

  /// Solo se llama después de que la persona lo acepte. Lanza [VozNoDisponible] si falla.
  Future<void> descargar();
  Future<void> cancelarDescarga();
  Future<void> borrarModelo();

  /// Pide el micrófono la primera vez.
  Future<bool> pedirMicrofono();

  /// Escucha hasta [detener]. Sin [frases], reconoce libremente; con ellas y sin [libre], solo esas frases.
  /// Empezar otra escucha cierra la anterior. [pausada] espera más antes de dar la frase por terminada.
  Stream<Oido> escuchar({Iterable<String>? frases, bool libre = true, bool pausada = false});
  Future<void> detener();

  /// Lee [texto] y termina al acabar o al [callar]. Deja de escuchar para no oírse. Falso si no pudo hablar.
  Future<bool> decir(String texto);
  Future<void> callar();

  void ajustar(Preferencias p) {
    velocidad = double.tryParse(p.leer('voz.velocidad') ?? '') ?? 1;
    tono = double.tryParse(p.leer('voz.tono') ?? '') ?? 1;
  }

  @protected
  void avisar() => notifyListeners();
}

/// Escritorio: la llamada funciona por escrito.
class SinVoz extends Voz {
  @override
  bool get disponible => false;
  @override
  bool? get hayHabla => false;
  @override
  Future<void> preparar() async {}
  @override
  Future<void> descargar() async => throw VozNoDisponible(tr('En este dispositivo no hay voz.'));
  @override
  Future<void> cancelarDescarga() async {}
  @override
  Future<void> borrarModelo() async {}
  @override
  Future<bool> pedirMicrofono() async => false;
  @override
  Stream<Oido> escuchar({Iterable<String>? frases, bool libre = true, bool pausada = false}) => Stream.error(VozNoDisponible(tr('En este dispositivo no hay voz.')));
  @override
  Future<void> detener() async {}
  @override
  Future<bool> decir(String texto) async => false;
  @override
  Future<void> callar() async {}
}

/// Vosk y la voz del sistema, a través de Voz.kt.
class VozAndroid extends Voz {
  VozAndroid() {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(
        ['Vosk', 'JNA', modeloVoz.nombre],
        'Reconocimiento de voz: Vosk, de Alpha Cephei Inc. (https://alphacephei.com/vosk/), y su modelo pequeño de español, que se descarga aparte. JNA (https://github.com/java-native-access/jna). Todos con licencia Apache 2.0.\n\n${await rootBundle.loadString('assets/licencias/Apache-2.0.txt')}',
      );
    });
  }

  static const _canal = MethodChannel('cis/voz'), _eventos = EventChannel('cis/voz/eventos');
  StreamSubscription<Object?>? _escucha;
  StreamController<Oido>? _salida;
  Completer<bool>? _habla;

  /// Número de la escucha y de la frase en curso: los avisos atrasados de otras se descartan.
  var _turno = 0, _frase = 0;

  @override
  bool get disponible => true;

  Future<T?> _pedir<T>(String que, [Object? con]) async {
    try {
      return await _canal.invokeMethod<T>(que, con);
    } on PlatformException catch (e) {
      throw VozNoDisponible(e.message ?? tr('No se pudo usar la voz.'));
    }
  }

  Future<void>? _preparando;
  @override
  Future<void> preparar() => _preparando ??= _preparar().whenComplete(() => _preparando = null);

  Future<void> _preparar() async {
    _escucha ??= _eventos.receiveBroadcastStream().listen(_evento);
    final r = await _pedir<Map<Object?, Object?>>('preparar');
    if (modelo == EstadoModelo.falta || modelo == EstadoModelo.listo) modelo = r?['modelo'] == true ? EstadoModelo.listo : EstadoModelo.falta;
    hayHabla = r?['habla'] == true;
    avisar();
  }

  void _evento(Object? e) {
    final d = e! as Map<Object?, Object?>;
    switch (d['tipo']) {
      case 'descarga':
        avance = d['avance']! as double;
        modelo = avance < 1 ? EstadoModelo.descargando : EstadoModelo.comprobando;
        avisar();
      case 'oido' when d['turno'] == _turno:
        _salida?.add(Oido(libre: d['libre']! as String, gramatica: d['gramatica']! as String, confianza: d['confianza']! as double, fin: d['fin']! as bool));
      case 'detenido' when d['turno'] == _turno:
        if (d['error'] case final String m) _salida?.addError(VozNoDisponible(m));
        _cerrar();
      case 'dicho' when d['frase'] == _frase:
        _terminarFrase(d['bien']! as bool);
    }
  }

  @override
  Future<void> descargar() async {
    if (modelo != EstadoModelo.falta) return;
    modelo = EstadoModelo.descargando;
    avance = 0;
    avisar();
    var bien = false;
    try {
      bien = await _pedir<bool>('descargar') ?? false;
    } finally {
      modelo = bien ? EstadoModelo.listo : EstadoModelo.falta;
      avisar();
    }
  }

  @override
  Future<void> cancelarDescarga() async => _pedir<void>('cancelarDescarga');

  @override
  Future<void> borrarModelo() async {
    await detener();
    await _pedir<void>('borrarModelo');
    modelo = EstadoModelo.falta;
    avisar();
  }

  @override
  Future<bool> pedirMicrofono() async => await _pedir<bool>('permiso') ?? false;

  @override
  Stream<Oido> escuchar({Iterable<String>? frases, bool libre = true, bool pausada = false}) {
    _cerrar();
    final yo = ++_turno;
    final s = _salida = StreamController<Oido>();
    oyendo = true;
    avisar();
    unawaited(
      _pedir<void>('escuchar', {'turno': yo, 'frases': frases?.toList(), 'libre': libre, 'pausada': pausada}).catchError((Object e) {
        if (yo != _turno) return;
        s.addError(e);
        _cerrar();
      }),
    );
    return s.stream;
  }

  void _cerrar() {
    final s = _salida;
    _salida = null;
    unawaited(s?.close());
    if (!oyendo) return;
    oyendo = false;
    avisar();
  }

  @override
  Future<void> detener() async {
    // Se pide siempre, y antes de avisar: el micrófono no puede quedarse abierto porque aquí se crea cerrado, ni apagarse la escucha que empiece quien reciba el aviso.
    final hecho = _pedir<void>('detener');
    _turno++;
    _cerrar();
    await hecho;
  }

  @override
  Future<bool> decir(String texto) async {
    final callado = callar(), yo = _frase;
    await callado;
    do {
      await detener();
    } while (oyendo);
    // Mientras tanto se pidió silencio, por ejemplo al colgar, o decir otra cosa.
    if (yo != _frase) return false;
    if (hayHabla != true || texto.trim().isEmpty) return false;
    final c = _habla = Completer<bool>();
    hablando = true;
    avisar();
    try {
      await _pedir<void>('decir', {'texto': texto, 'frase': ++_frase, 'velocidad': velocidad, 'tono': tono});
    } on VozNoDisponible {
      _terminarFrase(false);
    }
    return c.future;
  }

  void _terminarFrase(bool bien) {
    final c = _habla;
    if (c == null) return;
    _habla = null;
    hablando = false;
    avisar();
    c.complete(bien);
  }

  @override
  Future<void> callar() async {
    _frase++;
    if (_habla == null) return;
    _terminarFrase(true);
    await _pedir<void>('callar');
  }
}
