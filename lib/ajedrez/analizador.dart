import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as ruta;

import 'motor.dart';
import 'juego.dart';
import 'notacion.dart';
import 'partida.dart';
import 'repaso.dart';

import '../idioma/idioma.dart';

enum EstadoMotor { parado, abriendo, analizando, fallo }

enum Tiempo {
  rapido('Rápido', Duration(seconds: 3)),
  normal('Normal', Duration(seconds: 10)),
  profundo('Profundo', Duration(seconds: 60));

  const Tiempo(this._texto, this.duracion);
  final String _texto;
  String get texto => tr(_texto);
  final Duration duracion;
}

/// Abre el Stockfish que viene con la app.
Future<Motor> abrirMotorIncluido() async {
  final String donde;
  if (Platform.isAndroid) {
    donde = (await const MethodChannel('cis/motor').invokeMethod<String>('ruta'))!;
  } else {
    donde = ruta.join(ruta.dirname(Platform.resolvedExecutable), Platform.isWindows ? 'stockfish.exe' : 'stockfish');
  }
  if (!File(donde).existsSync()) throw MotorNoDisponible(tr('Esta instalación no incluye Stockfish para su dispositivo.'));
  return Motor.abrir(donde);
}

/// Une la partida que se estudia con el motor.
class Analizador extends ChangeNotifier {
  Analizador({Future<Motor> Function()? abrirMotor}) : _abrir = abrirMotor ?? abrirMotorIncluido;

  final Future<Motor> Function() _abrir;
  Future<Motor>? _motor;
  StreamSubscription<Informe>? _escucha;
  var _turno = 0;
  var _desechado = false;

  var partida = Partida();
  var estado = EstadoMotor.parado;
  var tiempo = Tiempo.normal;
  var nombre = 'Stockfish';
  Informe? informe;
  String? fallo;

  /// Si está activo, cada posición nueva se analiza sin volver a pedirlo.
  var _seguir = false;

  /// Pide a la persona su valoración antes de mostrar la del motor.
  var antes = false;

  /// Valoración de la persona: 1 blancas, 0 igual, -1 negras.
  int? juicio;

  /// Repaso de la partida abierta. Sigue disponible aunque se pruebe otra variante.
  Repaso? repaso;

  /// Puntuaciones ya calculadas del repaso en marcha. Nulo si no hay ninguno.
  List<double>? avance;

  /// Posiciones que tiene el repaso en marcha.
  var totalRepaso = 0;
  String? falloRepaso;

  /// Cada repaso nuevo, o cancelar, invalida el anterior.
  var _repasoActual = 0;
  var _consultas = 0;
  final _esperas = <Completer<void>>[];

  Position get posicion => partida.posicion;
  bool get oculto => antes && juicio == null;

  /// Dice si el plan deja analizar una partida. Nulo: siempre.
  bool Function(Partida)? permiso;

  /// Se llegó al tope del día: hay que decirlo en vez de analizar.
  var tope = false;
  bool _dejan() => !(tope = repaso == null && !(permiso?.call(partida) ?? true));

  /// La partida tal como estaba antes de probar otra jugada sobre ella.
  Partida? apartada;

  void volver() {
    if (apartada case final p?) abrir(p, repaso: repaso);
  }

  void abrir(Partida p, {Repaso? repaso}) {
    apartada = null;
    tope = false;
    if (avance != null) _repasoActual++;
    avance = null;
    falloRepaso = null;
    this.repaso = repaso;
    partida = p;
    _seguir = false;
    _cambio();
  }

  void jugar(NormalMove m) {
    final i = partida.indice;
    if (i < partida.jugadas.length && partida.jugadas[i] != m) apartada ??= partida.copia();
    partida.jugar(m);
    _cambio();
  }

  void ir(int i) {
    if (i.clamp(0, partida.jugadas.length) == partida.indice) return;
    partida.ir(i);
    _cambio();
  }

  void cambiarTiempo(Tiempo t) {
    tiempo = t;
    if (estado == EstadoMotor.analizando) unawaited(analizar());
    notifyListeners();
  }

  void cambiarAntes(bool v) {
    antes = v;
    juicio = null;
    notifyListeners();
  }

  void juzgar(int v) {
    juicio = v;
    notifyListeners();
  }

  void _cambio() {
    juicio = null;
    informe = null;
    fallo = null;
    if (_seguir && !posicion.isGameOver) {
      unawaited(analizar());
    } else {
      _parar();
    }
    notifyListeners();
  }

  Future<void> analizar() async {
    if (posicion.isGameOver) return;
    if (!_dejan()) {
      _seguir = false;
      _parar();
      return notifyListeners();
    }
    _seguir = true;
    final yo = ++_turno;
    unawaited(_escucha?.cancel());
    fallo = null;
    estado = EstadoMotor.abriendo;
    notifyListeners();
    try {
      final m = await _listo();
      if (yo != _turno || _desechado) return;
      final p = partida;
      estado = EstadoMotor.analizando;
      notifyListeners();
      _escucha = m
          .analizar(
            fen: p.inicial.fen,
            jugadas: p.uci.take(p.indice).toList(),
            mueveBlancas: posicion.turn == Side.white,
            lineas: jugadasLegales(posicion).length.clamp(1, 3),
            tiempo: tiempo.duracion,
          )
          .listen(
            (i) {
              informe = i;
              if (i.terminado) estado = EstadoMotor.parado;
              notifyListeners();
            },
            onError: (Object e) => _fallar(e),
            onDone: () {
              if (yo == _turno && estado == EstadoMotor.analizando) {
                estado = EstadoMotor.parado;
                notifyListeners();
              }
            },
          );
    } catch (e) {
      if (yo == _turno && !_desechado) _fallar(e);
    }
  }

  /// El motor abierto. Si se había cerrado, lo abre otra vez.
  Future<Motor> _listo() async {
    final f = _motor ??= _abrir();
    try {
      var m = await f;
      if (m.cerrado) {
        if (identical(_motor, f)) _motor = _abrir();
        m = await _motor!;
      }
      nombre = m.nombre;
      return m;
    } catch (e) {
      _motor = null;
      throw e is MotorNoDisponible ? e : MotorNoDisponible(trf('No se pudo abrir Stockfish. ({0})', [e]));
    }
  }

  /// Da prioridad a [f] sobre el repaso, que espera y sigue después.
  Future<T> _consultando<T>(Future<T> Function() f) async {
    _seguir = false;
    _consultas++;
    try {
      return await f();
    } finally {
      _consultas--;
      if (!_desechado) notifyListeners();
    }
  }

  /// Consulta breve sobre otra posición, sin cambiar la partida. Detiene el análisis en marcha.
  Future<Informe> consultar(Position p, {Duration tiempo = const Duration(seconds: 3), int lineas = 1}) => _consultando(() async {
    final m = await _listo();
    Informe? ultimo;
    await for (final i in m.analizar(fen: p.fen, mueveBlancas: p.turn == Side.white, lineas: lineas, tiempo: tiempo)) {
      ultimo = i;
    }
    return ultimo ?? (throw MotorNoDisponible(tr('El análisis se interrumpió. Vuelva a preguntar.')));
  });

  /// Cierra un motor que dejó de contestar. La siguiente consulta abre otro.
  final _azar = Random();

  void reiniciarMotor() {
    final f = _motor;
    _motor = null;
    unawaited(f?.then((m) => m.cerrar(), onError: (_) {}));
  }

  /// Jugada de Stockfish en la posición actual de [p], con la fuerza de [nivel].
  Future<NormalMove> responder(Partida p, Nivel nivel) => _consultando(() async {
    if (nivel.azar > 0 && _azar.nextDouble() < nivel.azar) {
      final posicion = p.posicion;
      final legales = [
        for (final MapEntry(key: desde, value: casillas) in posicion.legalMoves.entries)
          for (final hasta in casillas.squares)
            NormalMove(from: desde, to: hasta, promotion: posicion.board.roleAt(desde) == Role.pawn && (hasta.rank == Rank.first || hasta.rank == Rank.eighth) ? Role.queen : null),
      ];
      if (legales.isNotEmpty) return legales[_azar.nextInt(legales.length)];
    }
    final m = await _listo();
    final u = await m.jugar(fen: p.inicial.fen, jugadas: p.uci.take(p.indice).toList(), habilidad: nivel.habilidad, profundidad: nivel.profundidad, tiempo: nivel.tiempo, elo: nivel.elo);
    return (u == null ? null : leerUci(p.posicion, u)) ?? (throw MotorNoDisponible(tr('Stockfish no llegó a responder. Vuelva a intentarlo.')));
  });

  bool get _ocupado => _consultas > 0 || estado == EstadoMotor.abriendo || estado == EstadoMotor.analizando;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!_ocupado) _soltar();
  }

  void _soltar() {
    for (final c in _esperas) {
      c.complete();
    }
    _esperas.clear();
  }

  /// Evalúa todas las posiciones de [p], con [porJugada] para cada una, y clasifica las jugadas.
  /// Trabaja sobre una copia: no cambia la partida abierta. [alAvanzar] recibe las puntuaciones ya hechas y el total.
  /// Solo hay un repaso a la vez. Lanza [RepasoCancelado] si se cancela o empieza otro, y [MotorNoDisponible] si falla el motor.
  Future<Repaso> repasar(Partida p, {Duration porJugada = const Duration(milliseconds: 500), void Function(List<double> hechas, int total)? alAvanzar}) async {
    final yo = ++_repasoActual;
    void seguir() {
      if (yo != _repasoActual || _desechado) throw const RepasoCancelado();
    }

    final copia = p.copia();
    final posiciones = copia.posiciones, uci = copia.uci;
    final puntos = <double>[], valores = <Valor?>[], mejores = <NormalMove?>[], segundas = <double?>[];
    var fallos = 0;
    while (puntos.length < posiciones.length) {
      final i = puntos.length, q = posiciones[i];
      final fin = puntosFinales(q);
      if (fin != null) {
        valores.add(null);
        mejores.add(null);
        segundas.add(null);
        puntos.add(fin);
      } else {
        if (_ocupado) {
          final c = Completer<void>();
          _esperas.add(c);
          await c.future;
          seguir();
          continue;
        }
        final m = await _listo();
        seguir();
        if (_ocupado) continue;
        Informe? r;
        await for (final x in m.analizar(fen: copia.inicial.fen, jugadas: uci.take(i).toList(), mueveBlancas: q.turn == Side.white, lineas: 2, tiempo: porJugada, nodos: porJugada.inMilliseconds * 400)) {
          r = x;
        }
        seguir();
        if (r == null || !r.terminado) {
          // Otra consulta la interrumpió: se repite esta posición.
          if (!_ocupado && ++fallos > 3) throw MotorNoDisponible(tr('Stockfish no completó el repaso. Vuelva a intentarlo.'));
          continue;
        }
        final l = r.lineas.first;
        valores.add(l.valor);
        mejores.add(leerUci(q, l.jugadas.first));
        segundas.add(r.lineas.length < 2 ? null : probabilidad(r.lineas[1].valor));
        puntos.add(probabilidad(l.valor));
      }
      alAvanzar?.call(List.unmodifiable(puntos), posiciones.length);
    }
    return Repaso(partida: copia, puntos: puntos, valores: valores, mejores: mejores, segundas: segundas);
  }

  /// Repasa la partida abierta y deja el resultado en [repaso].
  Future<void> repasarAbierta({Duration porJugada = const Duration(milliseconds: 500)}) async {
    if (partida.jugadas.isEmpty) return;
    if (!_dejan()) return notifyListeners();
    _seguir = false;
    if (estado != EstadoMotor.parado) _parar();
    final yo = _repasoActual + 1;
    avance = const [];
    totalRepaso = partida.jugadas.length + 1;
    repaso = null;
    falloRepaso = null;
    // Se entrega antes de avisar: así [_repasoActual] ya es el de este repaso.
    final f = repasar(
      partida,
      porJugada: porJugada,
      alAvanzar: (hechas, _) {
        avance = hechas;
        notifyListeners();
      },
    );
    notifyListeners();
    try {
      final r = await f;
      if (yo == _repasoActual) repaso = r;
    } on RepasoCancelado {
      // Quien lo cancela ya dejó el estado como quería.
    } on MotorNoDisponible catch (e) {
      if (yo == _repasoActual) falloRepaso = e.motivo;
    }
    if (yo == _repasoActual && !_desechado) {
      avance = null;
      notifyListeners();
    }
  }

  void cancelarRepaso() {
    _repasoActual++;
    avance = null;
    if (!_ocupado) unawaited(_motor?.then((m) => m.detener(), onError: (_) {}));
    notifyListeners();
  }

  /// La partida abierta se apartó de la que se repasó.
  bool get enVariante => repaso != null && !listEquals(partida.jugadas, repaso!.partida.jugadas);

  /// Jugadas iniciales que comparten la partida abierta y la repasada.
  int get compartidas {
    final a = partida.jugadas, b = repaso!.partida.jugadas;
    var i = 0;
    while (i < a.length && i < b.length && a[i] == b[i]) {
      i++;
    }
    return i;
  }

  /// Punto de la partida repasada más cercano a la posición que se mira.
  int get comunes => min(compartidas, partida.indice);

  /// Vuelve a la partida repasada, en el punto donde empezó la variante.
  void volverALaPartida() => abrir(repaso!.partida.copia(indice: comunes), repaso: repaso);

  /// Va a la jugada [i] de la partida repasada, aunque se esté viendo una variante.
  void irEnPartida(int i) {
    if (enVariante) {
      abrir(repaso!.partida.copia(indice: i), repaso: repaso);
    } else {
      ir(i);
    }
  }

  void _fallar(Object e) {
    _seguir = false;
    estado = EstadoMotor.fallo;
    fallo = e is MotorNoDisponible ? e.motivo : trf('No se pudo usar Stockfish. ({0})', [e]);
    notifyListeners();
  }

  void detener() {
    if (!_seguir) return;
    _seguir = false;
    // Con el motor en marcha se espera su última línea, que llega enseguida.
    if (estado == EstadoMotor.analizando) {
      unawaited(_motor?.then((m) => m.detener(), onError: (_) {}));
    } else {
      _parar();
      notifyListeners();
    }
  }

  void _parar() {
    _turno++;
    unawaited(_escucha?.cancel());
    _escucha = null;
    if (estado == EstadoMotor.analizando) unawaited(_motor?.then((m) => m.detener(), onError: (_) {}));
    estado = EstadoMotor.parado;
  }

  @override
  void dispose() {
    _desechado = true;
    _turno++;
    _soltar();
    unawaited(_escucha?.cancel());
    unawaited(_motor?.then((m) => m.cerrar(), onError: (_) {}));
    super.dispose();
  }
}
