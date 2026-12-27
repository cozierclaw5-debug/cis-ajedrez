import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../idioma/idioma.dart';

/// Evaluación desde el lado de las blancas: positivo favorece a las blancas.
class Valor {
  const Valor.cp(int this.cp) : mate = null;

  /// Positivo: dan mate las blancas. Negativo: lo dan las negras.
  const Valor.mate(int this.mate) : cp = null;
  final int? cp, mate;

  /// Diferencia, en centipeones, a partir de la cual la app deja de decir «casi igual».
  static const margen = 50;

  /// 1 si están mejor las blancas, -1 si las negras y 0 si está casi igual.
  int get signo => mate != null ? mate!.sign : (cp!.abs() < margen ? 0 : cp!.sign);

  String get cifra {
    if (mate != null) return trf('Mate en {0}', [mate!.abs()]);
    final s = (cp!.abs() / 100).toStringAsFixed(2).replaceAll('.', ingles ? '.' : ',');
    return cp == 0 ? s : '${cp! > 0 ? '+' : '−'}$s';
  }

  /// Para sitios estrechos, sin signo: «0,4», «12» o «M3».
  String get breve => mate != null ? 'M${mate!.abs()}' : ((cp!.abs() / 10).round() / 10).toStringAsFixed(cp!.abs() < 995 ? 1 : 0).replaceAll('.', ingles ? '.' : ',');

  String get explicacion {
    final bando = tr(signo > 0 ? 'las blancas' : 'las negras');
    if (mate != null) return trf('Dan mate {0}.', [bando]);
    return switch (cp!.abs()) {
      < margen => tr('Casi igual.'),
      < 150 => trf('Algo mejor {0}.', [bando]),
      < 400 => trf('Mejor {0}.', [bando]),
      _ => trf('Mucho mejor {0}.', [bando]),
    };
  }
}

/// Probabilidades en milésimas que el motor estima para partidas entre motores.
typedef Reparto = ({int blancas, int tablas, int negras});

class LineaMotor {
  const LineaMotor({required this.orden, required this.profundidad, required this.valor, required this.nodos, required this.jugadas, this.reparto});
  final int orden, profundidad, nodos;
  final Valor valor;
  final Reparto? reparto;

  /// Variante en UCI.
  final List<String> jugadas;

  /// Lee una línea «info» de UCI. Nulo si no trae una evaluación exacta.
  static LineaMotor? leer(String texto, {required bool mueveBlancas}) {
    final p = texto.trim().split(RegExp(r'\s+'));
    if (p.first != 'info' || p.contains('string') || p.contains('lowerbound') || p.contains('upperbound')) return null;
    int? numero(String clave, [int salto = 1]) {
      final i = p.indexOf(clave);
      return i < 0 || i + salto >= p.length ? null : int.tryParse(p[i + salto]);
    }

    final pv = p.indexOf('pv');
    final fondo = numero('depth');
    final s = mueveBlancas ? 1 : -1;
    final cp = numero('cp'), mate = numero('mate');
    if (pv < 0 || pv + 1 >= p.length || fondo == null || (cp == null && mate == null)) return null;
    final gana = numero('wdl'), tablas = numero('wdl', 2), pierde = numero('wdl', 3);
    return LineaMotor(
      orden: numero('multipv') ?? 1,
      profundidad: fondo,
      nodos: numero('nodes') ?? 0,
      valor: mate != null ? Valor.mate(mate * s) : Valor.cp(cp! * s),
      reparto: gana == null || tablas == null || pierde == null
          ? null
          : (blancas: mueveBlancas ? gana : pierde, tablas: tablas, negras: mueveBlancas ? pierde : gana),
      jugadas: p.sublist(pv + 1),
    );
  }
}

class Informe {
  const Informe(this.lineas, {required this.terminado});
  final List<LineaMotor> lineas;
  final bool terminado;
  int get profundidad => lineas.first.profundidad;
  int get nodos => lineas.map((l) => l.nodos).reduce(max);
}

class MotorNoDisponible implements Exception {
  const MotorNoDisponible(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

class _Pedido {
  _Pedido(this.orden, this.lineas, this.tiempo, this.blancas, {this.habilidad = 20, this.profundidad, this.mejor, this.nodos, this.elo});

  /// Límite de Elo de Stockfish. Nulo: sin límite.
  final int? elo;
  final String orden;
  final int lineas;
  final Duration tiempo;
  final bool blancas;

  /// «Skill Level» de UCI. 20 es toda la fuerza.
  final int habilidad;
  final int? profundidad;

  /// Búsqueda repetible: un solo hilo, sin memoria de búsquedas anteriores y este número de posiciones.
  final int? nodos;

  /// Recibe la jugada elegida cuando el motor juega en vez de analizar. Nulo si otro pedido lo sustituye.
  final Completer<String?>? mejor;
  final salida = StreamController<Informe>();
  var parcial = <int, LineaMotor>{};
  Informe? ultimo;

  void anular() {
    salida.close();
    if (mejor?.isCompleted == false) mejor!.complete(null);
  }
}

/// Stockfish en un proceso aparte. Si se cierra, la app sigue funcionando.
class Motor {
  Motor._(this._proceso);

  final Process _proceso;
  final _espera = <String, Completer<void>>{};
  var nombre = 'Motor';

  static final _hilos = Platform.isAndroid ? (Platform.numberOfProcessors ~/ 2).clamp(1, 2) : (Platform.numberOfProcessors - 1).clamp(1, 8);

  /// Opciones UCI que anuncia el motor, con su valor máximo si lo tienen.
  final opciones = <String, int?>{};
  _Pedido? _actual, _siguiente;
  var _cerrado = false;

  bool get cerrado => _cerrado;

  static Future<Motor> abrir(String ruta) async {
    final Process p;
    try {
      p = await Process.start(ruta, const []);
    } on ProcessException catch (e) {
      throw MotorNoDisponible(trf('No se pudo abrir Stockfish. ({0})', [e.message]));
    }
    final m = Motor._(p);
    unawaited(p.stdin.done.then<void>((_) {}, onError: (_) {}));
    unawaited(p.stderr.drain<void>());
    p.stdout.transform(const Utf8Decoder(allowMalformed: true)).transform(const LineSplitter()).listen(m._linea);
    unawaited(p.exitCode.then(m._salio));
    try {
      await m._pedir('uci', 'uciok');
      // En el teléfono se cuida la memoria y la batería: 2 hilos y 32 MB como máximo. En una computadora
      // se usa casi todo el procesador, dejando un núcleo libre para lo demás.
      m
        .._opcion('Threads', _hilos)
        .._opcion('Hash', Platform.isAndroid ? 32 : 256)
        .._opcion('UCI_ShowWDL', true);
      await m._pedir('isready', 'readyok');
    } on TimeoutException {
      m.cerrar();
      throw MotorNoDisponible(tr('Stockfish no responde en este dispositivo.'));
    }
    return m;
  }

  void _enviar(String s) {
    if (!_cerrado) _proceso.stdin.writeln(s);
  }

  /// Solo se envían las opciones que el motor anuncia.
  void _opcion(String clave, Object valor) {
    if (!opciones.containsKey(clave)) return;
    final tope = opciones[clave];
    _enviar('setoption name $clave value ${valor is int && tope != null ? min(valor, tope) : valor}');
  }

  Future<void> _pedir(String s, String respuesta) {
    final c = _espera[respuesta] = Completer<void>();
    _enviar(s);
    return c.future.timeout(const Duration(seconds: 20));
  }

  /// Analiza una posición. Sustituye al análisis que estuviera en marcha.
  Stream<Informe> analizar({required String fen, List<String> jugadas = const [], required bool mueveBlancas, required int lineas, required Duration tiempo, int? nodos}) {
    if (_cerrado) return Stream.error(MotorNoDisponible(tr('Stockfish se ha cerrado.')));
    final p = _Pedido(_posicion(fen, jugadas), lineas, tiempo, mueveBlancas, nodos: nodos);
    _poner(p);
    return p.salida.stream;
  }

  /// Elige una jugada con fuerza limitada. Nulo si otro pedido la interrumpe antes de empezar.
  Future<String?> jugar({required String fen, List<String> jugadas = const [], required int habilidad, int? profundidad, required Duration tiempo, int? elo}) {
    if (_cerrado) return Future.error(MotorNoDisponible(tr('Stockfish se ha cerrado.')));
    final p = _Pedido(_posicion(fen, jugadas), 1, tiempo, true, habilidad: habilidad, profundidad: profundidad, mejor: Completer(), elo: elo);
    _poner(p);
    return p.mejor!.future;
  }

  String _posicion(String fen, List<String> jugadas) => 'position fen $fen${jugadas.isEmpty ? '' : ' moves ${jugadas.join(' ')}'}';

  void _poner(_Pedido p) {
    if (_actual == null) return _empezar(p);
    // El motor debe cerrar la búsqueda anterior con «bestmove» antes de recibir otra.
    _siguiente?.anular();
    _siguiente = p;
    _enviar('stop');
  }

  void _empezar(_Pedido p) {
    _actual = p;
    _opcion('Skill Level', p.habilidad);
    _opcion('UCI_LimitStrength', p.elo != null);
    if (p.elo case final elo?) _opcion('UCI_Elo', elo);
    _opcion('MultiPV', p.lineas);
    _opcion('Threads', p.nodos == null ? _hilos : 1);
    if (p.nodos != null) _enviar('ucinewgame');
    _enviar(p.orden);
    // Con un número de posiciones, el reloj es solo un tope de seguridad para teléfonos lentos.
    _enviar('go ${p.profundidad == null ? '' : 'depth ${p.profundidad} '}${p.nodos == null ? '' : 'nodes ${p.nodos} '}movetime ${p.tiempo.inMilliseconds * (p.nodos == null ? 1 : 8)}');
  }

  void detener() {
    _siguiente?.anular();
    _siguiente = null;
    if (_actual != null) _enviar('stop');
  }

  void _linea(String s) {
    if (s.startsWith('id name ')) nombre = s.substring(8).trim();
    if (s.startsWith('option name ')) {
      final p = s.substring(12).split(' type ');
      opciones[p.first.trim()] = int.tryParse(RegExp(r' max (-?\d+)').firstMatch(p.last)?[1] ?? '');
    }
    _espera.remove(s.trim())?.complete();
    final a = _actual;
    if (a == null) return;
    if (s.startsWith('bestmove')) {
      _actual = null;
      if (_siguiente == null) {
        final l = a.ultimo?.lineas ?? (a.parcial.values.toList()..sort((x, y) => x.orden - y.orden));
        if (l.isNotEmpty) a.salida.add(Informe(l, terminado: true));
      }
      final jugada = s.split(' ').elementAtOrNull(1);
      a.mejor?.complete(jugada == '(none)' ? null : jugada);
      a.salida.close();
      final n = _siguiente;
      _siguiente = null;
      if (n != null) _empezar(n);
    } else if (_siguiente == null) {
      final l = LineaMotor.leer(s, mueveBlancas: a.blancas);
      if (l == null) return;
      if (l.orden == 1) a.parcial = {};
      a.parcial[l.orden] = l;
      // Solo se muestran grupos completos: mezclar profundidades daría líneas repetidas.
      // Y sin dos líneas con la misma primera jugada: pasa si se descartó una cota a medio grupo.
      if (a.parcial.length == a.lineas && {for (final x in a.parcial.values) x.jugadas.first}.length == a.lineas) {
        a.ultimo = Informe([for (var i = 1; i <= a.lineas; i++) a.parcial[i]!], terminado: false);
        a.salida.add(a.ultimo!);
      }
    }
  }

  void _salio(int codigo) {
    final inesperado = !_cerrado;
    _cerrado = true;
    for (final c in _espera.values) {
      c.completeError(MotorNoDisponible(tr('Stockfish no funciona en este dispositivo.')));
    }
    _espera.clear();
    for (final p in [?_actual, ?_siguiente]) {
      if (inesperado) {
        p.salida.addError(MotorNoDisponible(tr('Stockfish se cerró durante el análisis. Pulse Analizar para abrirlo de nuevo.')));
        p.mejor?.completeError(MotorNoDisponible(tr('Stockfish se cerró. Vuelva a intentarlo.')));
      }
      p.anular();
    }
    _actual = _siguiente = null;
  }

  void cerrar() {
    if (_cerrado) return;
    _enviar('quit');
    _cerrado = true;
    Timer(const Duration(seconds: 2), _proceso.kill);
  }
}
