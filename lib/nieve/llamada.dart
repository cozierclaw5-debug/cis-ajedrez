import '../idioma/idioma.dart';
import 'ingles.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../ajedrez/analizador.dart';
import '../datos/preferencias.dart';
import '../pantallas/armazon.dart' show Seccion;
import 'acciones.dart';
import 'asistente.dart';
import 'hablado.dart';
import 'intencion.dart';
import 'voz.dart';

enum Fase {
  esperando('Le leo'),
  escuchando('Escuchando'),
  pensando('Pensando'),
  hablando('Hablando');

  const Fase(this._es);
  final String _es;
  String get texto => tr(_es);
}

/// Conversación de voz con Nieve. Usa el mismo [Asistente] que el chat, así que la charla continúa en los dos.
/// Nunca escucha mientras habla.
class Llamada extends ChangeNotifier {
  Llamada({required this.asistente, required this.analizador, required this.preferencias, required this.acciones});
  final Asistente asistente;
  final Analizador analizador;
  final Preferencias preferencias;
  final Acciones acciones;
  Voz get voz => Voz.actual;

  var activa = false, silencio = false, fase = Fase.esperando;

  /// Otra pantalla usa la voz: la llamada espera.
  var _cedida = false;
  bool get cedida => _cedida;
  var _pausada = false, _microfono = false;

  /// Lo que se está oyendo, lo que dice Nieve y un aviso sobre la voz.
  String oido = '', subtitulo = '';
  String? aviso;

  /// Respuesta que espera un sí, un no o una elección.
  Mensaje? ultimo;

  /// Muestran y quitan la pantalla de la llamada. Los pone la interfaz.
  VoidCallback? mostrar;
  Future<void> Function(bool visible)? desvanecer;
  VoidCallback? quitar;

  StreamSubscription<Oido>? _escucha;

  /// Cambia al colgar: lo que quedara pendiente de la llamada anterior se abandona.
  var _numero = 0;

  bool get porEscrito => !voz.lista || !_microfono;

  Future<void> llamar() async {
    if (activa) return mostrar?.call();
    final yo = ++_numero;
    activa = true;
    silencio = false;
    oido = '';
    aviso = null;
    ultimo = null;
    subtitulo = tr('Un momento…');
    fase = Fase.pensando;
    // En una partida la llamada se queda en pequeño: hay que ver el tablero.
    if (asistente.mesa == null) mostrar?.call();
    notifyListeners();
    voz.ajustar(preferencias);
    try {
      await voz.callar();
      await voz.detener();
      await voz.preparar();
      _microfono = voz.lista && await voz.pedirMicrofono();
    } on VozNoDisponible catch (e) {
      _microfono = false;
      aviso = tr(e.motivo);
    }
    if (yo != _numero) return;
    aviso ??= !voz.disponible
        ? tr('En este dispositivo la llamada funciona por escrito.')
        : !voz.lista
        ? tr('Para que pueda escucharle hay que descargar antes la voz. Mientras tanto, escríbame.')
        : !_microfono
        ? tr('No tengo permiso para usar el micrófono. Puede darlo en los ajustes del teléfono. Mientras tanto, escríbame.')
        : voz.hayHabla == false
        ? tr('No hay ninguna voz española instalada que funcione sin Internet. Le contesto con subtítulos.')
        : null;
    final n = preferencias.nombre;
    await _hablar(trf('Hola{0}. ¿En qué le ayudo?', [n.isEmpty ? '' : ', $n']));
    _seguir(yo);
  }

  void colgar() {
    if (!activa) return;
    _numero++;
    activa = false;
    asistente.esperaNota = false;
    fase = Fase.esperando;
    _soltar();
    unawaited(voz.callar());
    unawaited(voz.detener());
    quitar?.call();
    notifyListeners();
  }

  /// Deja la voz a otra pantalla. Cuando esa pantalla termina, la llamada también: el micrófono no se vuelve a abrir solo.
  void ceder(bool v) {
    if (_cedida == v) return;
    _cedida = v;
    v ? _soltar() : colgar();
    notifyListeners();
  }

  /// La app deja de verse: no se escucha ni se habla.
  void pausar() {
    _pausada = true;
    if (!activa || _cedida) return;
    _soltar();
    unawaited(voz.callar());
    unawaited(voz.detener());
  }

  void reanudar() {
    _pausada = false;
    if (activa && fase != Fase.pensando && !voz.hablando) _seguir(_numero);
  }

  void cambiarSilencio() {
    silencio = !silencio;
    if (silencio) {
      _soltar();
      unawaited(voz.detener());
      if (fase == Fase.escuchando) fase = Fase.esperando;
    } else if (fase == Fase.esperando) {
      _seguir(_numero);
    }
    notifyListeners();
  }

  /// Tocar a Nieve la interrumpe.
  void interrumpir() => unawaited(voz.callar());

  void _soltar() {
    unawaited(_escucha?.cancel());
    _escucha = null;
  }

  void _seguir(int yo) {
    if (yo != _numero || !activa) return;
    oido = '';
    if (porEscrito || silencio || _cedida || _pausada) {
      fase = Fase.esperando;
      notifyListeners();
      return;
    }
    fase = Fase.escuchando;
    // El contenido de una nota se toma tal como se oye: puede parecerse a cualquier orden.
    final nota = asistente.esperaNota;
    final frases = nota ? const <String>{} : {...ordenesDichas, if (asistente.hayPosicion) ...frasesDeJugadas(asistente.posicion), if (!ingles) for (final p in ultimo?.propuestas ?? const <Propuesta>[]) p.boton.toLowerCase()};
    _soltar();
    _escucha = voz
        .escuchar(frases: frases)
        .listen(
          (o) {
            if (!o.fin) {
              oido = o.libre;
              notifyListeners();
              return;
            }
            final t = valeLaGramatica(o.gramatica, o.confianza, o.libre, frases) ? o.gramatica : o.libre;
            if (t.isEmpty) return;
            // Un ruido suelto no merece una respuesta entera.
            if (!nota && t.split(' ').length <= 2 && _eleccion(t) == null && asistente.entender(t) is NoEntiendo) {
              oido = '';
              aviso = tr('No le he entendido. Repítalo, por favor.');
              notifyListeners();
              return;
            }
            unawaited(entender(t));
          },
          onError: (Object e) {
            aviso = '${tr('$e')} ${tr('Puede escribirme.')}';
            _microfono = false;
            fase = Fase.esperando;
            notifyListeners();
          },
        );
    notifyListeners();
  }

  /// Contesta a lo dicho o escrito.
  Future<void> entender(String texto) async {
    if (!activa || fase == Fase.pensando || texto.trim().isEmpty) return;
    final e = asistente.esperaNota ? null : _eleccion(texto);
    if (e == null && ultimo != null && _niega(texto) && _pregunta(ultimo!)) {
      ultimo = null;
      return _atender(asistente.informar(Mensaje.nieve(tr('De acuerdo, no hago nada.'))), texto);
    }
    await _procesar(texto, () => e == null ? asistente.decir(texto) : asistente.aceptar(ultimo!, e, acciones), sale: e != null && _sale(e));
  }

  /// La persona pulsa una de las opciones de la pantalla.
  Future<void> elegir(Propuesta p) => _procesar(p.boton, () => asistente.aceptar(ultimo!, p, acciones), sale: _sale(p));

  bool _sale(Propuesta p) => p is IrAPagina || p is IrAEjercicio || p is VerTablero || p is Hacer;

  Future<void> _procesar(String dicho, Future<Mensaje?> Function() f, {required bool sale}) async {
    final yo = _numero;
    _soltar();
    fase = Fase.pensando;
    oido = dicho;
    aviso = null;
    notifyListeners();
    await voz.callar();
    await voz.detener();
    if (sale) await desvanecer?.call(false);
    final m = await f();
    if (yo != _numero) return;
    if (sale) await (m == null ? _fuera() : desvanecer?.call(true));
    if (m == null) return _seguir(yo);
    await _atender(m, dicho);
  }

  Future<void> _fuera() async => quitar?.call();

  Future<void> _atender(Mensaje m, String dicho) async {
    final yo = _numero;
    ultimo = m;
    oido = dicho;
    final habla = _hablar(_conOpciones(m));
    if (m.orden?.accion ?? (m.tablero ? (Acciones a) => a.irA(Seccion.analizar) : null) case final accion?) {
      // El contenido se desvanece y aparece lo pedido; Nieve sigue en pequeño.
      await desvanecer?.call(false);
      final no = await accion(acciones);
      if (yo != _numero) return;
      no == null ? quitar?.call() : await desvanecer?.call(true);
      await habla;
      if (yo != _numero) return;
      if (no != null) await _hablar(asistente.informar(Mensaje.nieve(no)).texto);
    } else {
      await habla;
    }
    if (yo != _numero) return;
    if (m.cuelga) return colgar();
    _seguir(yo);
  }

  String _conOpciones(Mensaje m) {
    final l = [for (final p in m.propuestas) if (p is! Preguntar && p is! Recuperar) p.boton];
    return _pregunta(m) && l.length > 1 ? '${m.texto}\n\n${trf('Puede elegir: {0}.', [l.join('; ')])}' : m.texto;
  }

  Future<void> _hablar(String t) async {
    if (_cedida) return;
    subtitulo = t;
    fase = Fase.hablando;
    notifyListeners();
    if (!_pausada) await voz.decir(paraVoz(t));
  }

  static bool _pregunta(Mensaje m) => m.texto.contains(ingles ? '?' : '¿') && !m.usada;
  static bool _niega(String t) => RegExp(r'^(?:no|mejor no|cancela|dejalo|nada)\b').hasMatch(simplificar(t)) || ingles && RegExp(r'^(?:cancel|never ?mind|forget it)\b').hasMatch(llanoIngles(t));

  /// La propuesta que se acepta con «sí», «la segunda» o diciendo su nombre.
  Propuesta? _eleccion(String texto) {
    final m = ultimo;
    if (m == null || m.usada) return null;
    final t = simplificar(texto);
    final l = m.propuestas;
    for (final p in l) {
      if (simplificar(p.boton) == t) return p;
    }
    if (!_pregunta(m)) return null;
    final reales = l.where((p) => p is! Preguntar || m.propuestas.every((x) => x is Preguntar)).toList();
    if (RegExp(r'^(?:si|claro|vale|adelante|hazlo|de acuerdo|correcto)(?: (?:por favor|si|hazlo|guardala|juegala))*$').hasMatch(t) || ingles && RegExp(r'^(?:yes|yeah|sure|ok|okay|go ahead|do it)(?: (?:please|do it|save it|play it))*$').hasMatch(t)) return reales.length == 1 ? reales.single : null;
    var n = const ['primera', 'segunda', 'tercera', 'cuarta'].indexWhere((x) => RegExp('^(?:la )?$x\$').hasMatch(t));
    if (n < 0 && ingles) n = const ['first', 'second', 'third', 'fourth'].indexWhere((x) => RegExp('^(?:the )?$x(?: one)?\$').hasMatch(t));
    return n < 0 ? null : reales.elementAtOrNull(n);
  }

  var _desechada = false;
  @override
  void notifyListeners() {
    if (!_desechada) super.notifyListeners();
  }

  @override
  void dispose() {
    _desechada = true;
    _numero++;
    activa = false;
    _soltar();
    super.dispose();
  }
}
