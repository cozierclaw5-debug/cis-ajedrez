import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import 'partida.dart';

import '../idioma/idioma.dart';

/// Fuerza con la que juega Nieve. Los dos primeros niveles combinan «Skill Level» con un límite de profundidad,
/// porque Stockfish no baja de 1320 con su límite de Elo. El resto usa ese límite («UCI_Elo»).
/// El Elo es orientativo: no está medido contra jugadores con puntuación FIDE.
enum Nivel {
  /// Para quien empieza: la mayoría de sus jugadas son al azar.
  gatito('Recién empiezo', 0, 1, Duration(milliseconds: 100), null, .7),
  siesta('Principiante', 0, 1, Duration(milliseconds: 100)),
  ovillo('Aficionado', 1, 2, Duration(milliseconds: 150)),
  zarpita('Elo aprox. 1400', 20, null, Duration(milliseconds: 500), 1400),
  curiosa('Elo aprox. 1600', 20, null, Duration(milliseconds: 600), 1600),
  vigia('Elo aprox. 1800', 20, null, Duration(milliseconds: 800), 1800),
  cazadora('Elo aprox. 2000', 20, null, Duration(milliseconds: 1000), 2000),
  tejado('Elo aprox. 2300', 20, null, Duration(milliseconds: 1200), 2300),
  luna('Fuerza máxima', 20, null, Duration(milliseconds: 2000));

  const Nivel(this._texto, this.habilidad, this.profundidad, this.tiempo, [this.elo, this.azar = 0]);
  final String _texto;
  String get texto => tr(_texto);
  final int habilidad;
  final int? profundidad;
  final Duration tiempo;
  final int? elo;

  /// Proporción de jugadas al azar.
  final double azar;

  /// Del 0 al 8.
  int get numero => index;
  static Nivel numerado(int n) => values[n.clamp(0, values.length - 1)];
}

enum Ritmo {
  libre('Sin reloj', null, 0),
  cinco('5 min', 5, 0),
  diez('10 min', 10, 0),
  quince('15 min + 10 s', 15, 10);

  const Ritmo(this._texto, this.minutos, this.extra);
  final String _texto;
  String get texto => tr(_texto);
  final int? minutos;

  /// Segundos que se suman por jugada.
  final int extra;
}

class Final {
  const Final(this.ganador, this.motivo);

  /// Nulo si son tablas.
  final Side? ganador;

  /// Se guarda en español; se traduce al mostrarlo.
  final String motivo;
  String get resultado => switch (ganador) {
    Side.white => '1-0',
    Side.black => '0-1',
    null => '1/2-1/2',
  };
}

/// Partida en curso contra Nieve: reglas de final, reloj y copia en texto. No conoce la interfaz.
class Juego {
  Juego({required this.persona, required this.nivel, this.ritmo = Ritmo.libre, required this.inicio, Partida? partida}) : partida = partida ?? Partida() {
    if (ritmo.minutos case final m?) reloj = {for (final s in Side.values) s: Duration(minutes: m)};
  }

  final Partida partida;
  final Side persona;
  final Nivel nivel;
  final Ritmo ritmo;
  final DateTime inicio;

  /// Tiempo que queda a cada bando. Nulo sin reloj.
  Map<Side, Duration>? reloj;

  /// Tiempo con la partida abierta en pantalla.
  var jugado = Duration.zero;

  /// Lo que lleva la jugada en curso.
  var _enTurno = Duration.zero;
  var pistas = 0, deshechas = 0;
  Final? fin;

  Position get posicion => partida.posicion;
  bool get tocaPersona => fin == null && posicion.turn == persona;

  void jugar(NormalMove m) {
    _deshechas.clear();
    final s = posicion.turn;
    partida.jugar(m);
    final t = partida.tiempos;
    while (t.length < partida.jugadas.length - 1) {
      t.add(null);
    }
    if (t.length < partida.jugadas.length) t.add(_enTurno.inMilliseconds);
    _enTurno = Duration.zero;
    if (reloj != null) reloj![s] = reloj![s]! + Duration(seconds: ritmo.extra);
    fin = _porReglas();
  }

  /// Descuenta [d] a quien le toca. Sin tiempo pierde, salvo que el rival no tenga con qué dar mate.
  void pasar(Duration d) {
    if (fin != null) return;
    jugado += d;
    _enTurno += d;
    final r = reloj;
    if (r == null) return;
    final s = posicion.turn;
    r[s] = r[s]! - d;
    if (r[s]! > Duration.zero) return;
    r[s] = Duration.zero;
    fin = posicion.hasInsufficientMaterial(s.opposite) ? const Final(null, 'Se acabó el tiempo, pero no quedan piezas para dar mate') : Final(s.opposite, 'Se acabó el tiempo');
  }

  bool get puedeDeshacer => fin == null && partida.jugadas.length > (persona == Side.white ? 0 : 1);

  /// Vuelve al último turno de la persona. El reloj no se devuelve.
  void deshacer() {
    if (!puedeDeshacer) return;
    final n = partida.jugadas.length - (tocaPersona ? 2 : 1);
    _deshechas.add(partida.jugadas.sublist(n));
    partida.cortar(n);
    deshechas++;
  }

  /// Lo deshecho desde la última jugada nueva, de lo más antiguo a lo más reciente.
  final _deshechas = <List<NormalMove>>[];
  bool get puedeRehacer => fin == null && _deshechas.isNotEmpty;

  /// Repite lo último que se deshizo. Si era solo la jugada de la persona, después le toca a Nieve.
  void rehacer() {
    if (puedeRehacer) _deshechas.removeLast().forEach(partida.jugar);
  }

  /// La triple repetición y los 50 movimientos cierran la partida sin reclamarlos.
  Final? _porReglas() {
    final p = posicion;
    if (p.isCheckmate) return Final(p.turn.opposite, 'Jaque mate');
    if (p.isStalemate) return const Final(null, 'Rey ahogado');
    if (p.isInsufficientMaterial) return const Final(null, 'No quedan piezas para dar mate');
    if (p.halfmoves >= 100) return const Final(null, 'Cincuenta movimientos sin capturas ni avances de peón');
    String clave(Position q) => q.fen.split(' ').take(4).join(' ');
    final esta = clave(p);
    if (partida.posiciones.where((q) => clave(q) == esta).length >= 3) return const Final(null, 'La posición se repitió tres veces');
    return null;
  }

  /// Antes de la jugada 10 de cada bando, Nieve no habla de tablas.
  static const minimoTablas = 20;

  String guardar() => jsonEncode({
    'fen': partida.inicial.fen,
    'jugadas': partida.uci.join(' '),
    'persona': persona.name,
    'nivel': nivel.name,
    'ritmo': ritmo.name,
    'inicio': inicio.toIso8601String(),
    'reloj': reloj == null ? null : [reloj![Side.white]!.inMilliseconds, reloj![Side.black]!.inMilliseconds],
    'jugado': jugado.inMilliseconds,
    'tiempos': partida.tiempos,
    'pistas': pistas,
    'deshechas': deshechas,
  });

  /// Nulo si no hay partida guardada, no se entiende o ya había terminado.
  static Juego? leer(String? texto) {
    if (texto == null) return null;
    try {
      final d = jsonDecode(texto) as Map<String, dynamic>;
      final j = Juego(
        persona: Side.values.byName(d['persona'] as String),
        nivel: Nivel.values.byName(d['nivel'] as String),
        ritmo: Ritmo.values.byName(d['ritmo'] as String),
        inicio: DateTime.parse(d['inicio'] as String),
        partida: Partida.desdeUci(d['fen'] as String, d['jugadas'] as String),
      );
      j.partida.tiempos.addAll(tiemposDe(d['tiempos']));
      if (d['reloj'] case [final int b, final int n] when j.reloj != null) {
        j.reloj = {Side.white: Duration(milliseconds: b), Side.black: Duration(milliseconds: n)};
      }
      j
        ..jugado = Duration(milliseconds: d['jugado'] as int)
        ..pistas = d['pistas'] as int
        ..deshechas = d['deshechas'] as int
        ..fin = j._porReglas();
      return j.fin == null ? j : null;
    } catch (_) {
      return null;
    }
  }
}
