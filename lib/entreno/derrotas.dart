import '../idioma/idioma.dart';
import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart';

import '../ajedrez/analizador.dart';
import '../ajedrez/huellas.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/repaso.dart';
import '../datos/base.dart';
import '../datos/preferencias.dart';
import 'entreno.dart' show dia, intervalos, masDias;

/// Clases de error que se comprueban con las reglas y con las respuestas del motor, sin interpretar nada más.
enum TipoError {
  mateRecibido('Permitió un mate', 'Antes de mover, mire todos los jaques que tendría su rival.', 'camino/V2-C17-8'),
  matePerdido('Dejó pasar un mate', 'Cuando el rey rival tenga pocas casillas, compruebe todos sus jaques.', 'camino/V2-C17-7'),
  piezaRegalada('Dejó material al alcance', 'Antes de soltar la pieza, cuente quién ataca y quién defiende la casilla.', 'camino/V1-C04-3'),
  capturaPerdida('No vio una captura', 'En cada turno, mire primero qué piezas de su rival están sin defensa.', 'camino/V1-C04-2'),
  apertura('Error en la apertura', 'Vuelva a las tres tareas: centro, piezas y rey seguro.', 'camino/V1-C04-1'),
  medioJuego('Error en el medio juego', 'Pregúntese qué amenaza su rival antes de elegir su jugada.', 'camino/V1-C04-2'),
  finales('Error en el final', 'Practique la oposición y la regla del cuadrado.', null);

  const TipoError(this._texto, this._consejo, this.parada);
  final String _texto, _consejo;
  String get texto => tr(_texto);
  String get consejo => tr(_consejo);

  /// Parada del Camino que lo explica. Sin ella, se practica con los teoremas del tablero.
  final String? parada;

  /// [respuesta] es la mejor contestación a [jugada]. Las evaluaciones son las de antes y después de moverla.
  static TipoError de({required Position antes, required NormalMove jugada, required NormalMove mejor, NormalMove? respuesta, required Valor valorAntes, Valor? valorDespues}) {
    final s = antes.turn == Side.white ? 1 : -1;
    int mate(Valor? v) => (v?.mate ?? 0).sign * s;
    final despues = antes.play(jugada);
    if (mate(valorAntes) > 0 && mate(valorDespues) <= 0) return matePerdido;
    if (mate(valorDespues) < 0 && mate(valorAntes) >= 0) return mateRecibido;
    if (respuesta != null && ganancia(despues, respuesta) - capturado(antes, jugada) >= 2) return piezaRegalada;
    if (ganancia(antes, mejor) >= 2) return capturaPerdida;
    if (antes.fullmoves <= 10) return apertura;
    final piezas = antes.board.occupied.diff(antes.board.pawns).diff(antes.board.kings);
    return piezas.size <= 4 ? finales : medioJuego;
  }
}

/// Puntos de probabilidad de ganar que tiene que perder una jugada para volver como ejercicio.
const perdidaSeria = 10.0;

/// Bando de la persona en una partida guardada. Nulo si no consta.
Side? ladoDe(PartidaGuardada g) {
  try {
    final d = jsonDecode(g.detail) as Map<String, dynamic>;
    final usuario = d['usuario'];
    return switch (d['persona']) {
      'white' => Side.white,
      'black' => Side.black,
      _ when usuario == null => null,
      _ when usuario == g.white.toLowerCase() => Side.white,
      _ when usuario == g.black.toLowerCase() => Side.black,
      _ => null,
    };
  } catch (_) {
    return null;
  }
}

bool esDerrota(PartidaGuardada g) => switch (ladoDe(g)) {
  Side.white => g.result == '0-1',
  Side.black => g.result == '1-0',
  null => false,
};

/// Un error propio convertido en ejercicio.
class Fallo {
  const Fallo({required this.id, required this.rival, required this.fecha, required this.tipo, required this.momento, required this.toca, this.nivel = 0});

  /// Partida y jugada: «abc#24».
  final String id;
  final String rival;

  /// Día de la partida.
  final DateTime fecha;
  final TipoError tipo;
  final Momento momento;

  /// Día en que conviene practicarlo.
  final DateTime toca;

  /// Aciertos seguidos sin ayuda. Con cuatro queda corregido.
  final int nivel;
  bool get corregido => nivel >= intervalos.length;

  /// Un acierto alarga la espera como en el repaso de los ejercicios; un fallo la empieza de nuevo.
  /// Acertar antes de la fecha no cambia nada.
  Fallo practicado(bool limpio, DateTime hoy) => limpio && toca.isAfter(hoy)
      ? this
      : Fallo(id: id, rival: rival, fecha: fecha, tipo: tipo, momento: momento, nivel: limpio ? nivel + 1 : 0, toca: masDias(dia(hoy), intervalos[limpio ? min(nivel, intervalos.length - 1) : 0]));

  Map<String, Object?> aJson() => {
    'id': id,
    'rival': rival,
    'fecha': fecha.toIso8601String(),
    'tipo': tipo.name,
    'fen': momento.posicion.fen,
    'previa': momento.previa?.uci,
    'jugada': momento.jugada.uci,
    'mejor': momento.mejor!.uci,
    'puntos': momento.puntos,
    'perdida': momento.perdida,
    'toca': toca.toIso8601String(),
    'nivel': nivel,
  };

  static Fallo deJson(Map<String, dynamic> j) {
    final p = Chess.fromSetup(Setup.parseFen(j['fen'] as String));
    final previa = j['previa'] as String?;
    return Fallo(
      id: j['id'] as String,
      rival: j['rival'] as String,
      fecha: DateTime.parse(j['fecha'] as String),
      tipo: TipoError.values.byName(j['tipo'] as String),
      toca: DateTime.parse(j['toca'] as String),
      nivel: j['nivel'] as int,
      momento: Momento(
        posicion: p,
        previa: previa == null ? null : NormalMove.fromUci(previa),
        jugada: NormalMove.fromUci(j['jugada'] as String),
        mejor: NormalMove.fromUci(j['mejor'] as String),
        puntos: (j['puntos'] as num).toDouble(),
        perdida: (j['perdida'] as num).toDouble(),
      ),
    );
  }
}

/// Los errores guardados y las partidas en las que ya se buscaron.
class Derrotas {
  const Derrotas([this.fallos = const [], this.revisadas = const {}]);
  final List<Fallo> fallos;
  final Set<String> revisadas;
  static const _clave = 'derrotas', _maximo = 300;

  static Derrotas leer(Preferencias p) {
    final s = p.leer(_clave);
    if (s == null) return const Derrotas();
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      return Derrotas([for (final x in j['fallos'] as List) Fallo.deJson(x as Map<String, dynamic>)], {...(j['revisadas'] as List).cast<String>()});
    } catch (_) {
      return const Derrotas();
    }
  }

  Future<void> guardar(Preferencias p) => p.poner(_clave, jsonEncode({'fallos': [for (final f in fallos) f.aJson()], 'revisadas': revisadas.toList()}));

  /// Los que toca practicar, primero los de más pérdida entre los más atrasados.
  List<Fallo> para(DateTime hoy) => [
    for (final f in fallos)
      if (!f.corregido && !f.toca.isAfter(hoy)) f,
  ]..sort((a, b) => a.toca != b.toca ? a.toca.compareTo(b.toca) : b.momento.perdida.compareTo(a.momento.perdida));

  /// Derrotas en las que aún no se han buscado errores, en el orden de [partidas].
  List<PartidaGuardada> sinRevisar(Iterable<PartidaGuardada> partidas) => [
    for (final g in partidas)
      if (esDerrota(g) && !revisadas.contains(g.gameId)) g,
  ];

  /// Al llenarse, salen los corregidos y después los más antiguos.
  Derrotas con(String partida, List<Fallo> nuevos) {
    final l = [...fallos.where((f) => !f.id.startsWith('$partida#')), ...nuevos];
    if (l.length > _maximo) {
      l.sort((a, b) => a.corregido != b.corregido ? (a.corregido ? 1 : -1) : b.fecha.compareTo(a.fecha));
      l.length = _maximo;
    }
    return Derrotas(l, {...revisadas, partida});
  }

  Derrotas practicado(String id, bool limpio, DateTime hoy) => Derrotas([for (final f in fallos) f.id == id ? f.practicado(limpio, hoy) : f], revisadas);
}

/// Convierte en ejercicios los tres mayores errores de la persona. Cada uno se comprueba otra vez con más tiempo de motor
/// y se descarta si la pérdida no se confirma. Lanza [RepasoCancelado] cuando [sigue] deja de cumplirse.
Future<List<Fallo>> fallosDe(Analizador motor, PartidaGuardada g, Repaso r, {required DateTime hoy, bool Function()? sigue, Duration tiempo = const Duration(milliseconds: 1500)}) async {
  final lado = ladoDe(g), l = <Fallo>[];
  if (lado == null) return l;
  Future<Informe> consultar(Position p) async {
    if (sigue?.call() == false) throw const RepasoCancelado();
    return motor.consultar(p, tiempo: tiempo);
  }

  for (final j in r.momentos(de: lado)) {
    if (j.perdida < perdidaSeria) continue;
    final antes = r.partida.posiciones[j.indice], despues = antes.play(j.jugada);
    final a = (await consultar(antes)).lineas.first, mejor = leerUci(antes, a.jugadas.first);
    if (mejor == null || mejor == j.jugada) continue;
    final d = despues.isGameOver ? null : (await consultar(despues)).lineas.first;
    final puntos = probabilidad(a.valor);
    final perdida = (puntos - (d == null ? puntosFinales(despues)! : probabilidad(d.valor))) * (lado == Side.white ? 1 : -1);
    if (perdida < perdidaSeria) continue;
    l.add(
      Fallo(
        id: '${g.gameId}#${j.indice}',
        rival: lado == Side.white ? g.black : g.white,
        fecha: g.playedAt,
        tipo: TipoError.de(antes: antes, jugada: j.jugada, mejor: mejor, respuesta: d == null ? null : leerUci(despues, d.jugadas.first), valorAntes: a.valor, valorDespues: d?.valor),
        momento: Momento(posicion: antes, previa: j.indice == 0 ? null : r.partida.jugadas[j.indice - 1], jugada: j.jugada, mejor: mejor, puntos: puntos, perdida: perdida),
        toca: dia(hoy),
      ),
    );
  }
  return l;
}

/// Repasa una partida guardada y devuelve sus errores.
Future<List<Fallo>> buscarFallos(Analizador motor, PartidaGuardada g, {required DateTime hoy, required Duration porJugada, bool Function()? sigue, void Function(double avance)? alAvanzar}) async {
  final r = await motor.repasar(Partida.desdeUci(g.startFen, g.moves), porJugada: porJugada, alAvanzar: (h, n) => alAvanzar?.call(h.length / n));
  return fallosDe(motor, g, r, hoy: hoy, sigue: sigue);
}
