import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'huellas.dart';
import 'motor.dart';
import 'notacion.dart';
import 'partida.dart';

import '../idioma/idioma.dart';

/// Probabilidad de ganar de las blancas, de 0 a 100, según la evaluación del motor.
///
/// Es una curva logística: una ventaja de un peón pesa mucho con la posición igualada y casi nada
/// cuando ya hay una dama de más. El factor 0,00368208 es el que publica Lichess, ajustado con partidas
/// reales entre personas. Un centipeón no vale lo mismo en cada versión de Stockfish: la cifra
/// orienta, no predice.
double probabilidad(Valor v) => v.mate != null ? (v.mate! > 0 ? 100 : 0) : 100 / (1 + exp(-0.00368208 * v.cp!));

/// Puntuación de una partida terminada en el tablero: 100, 50 o 0. Nulo si sigue.
double? puntosFinales(Position p) => p.isCheckmate
    ? (p.turn == Side.white ? 0 : 100)
    : p.isGameOver
    ? 50
    : null;

class JugadaRepasada {
  const JugadaRepasada({required this.indice, required this.bando, required this.jugada, required this.mejor, required this.perdida, required this.huella, required this.texto, this.causa, this.detalle = ''});

  /// Jugadas hechas antes de esta.
  final int indice;
  final Side bando;
  final NormalMove jugada;

  /// Primera elección del motor en esa posición.
  final NormalMove? mejor;

  /// Puntos de probabilidad de ganar que pierde, de 0 a 100.
  final double perdida;
  final Huella huella;

  /// Solo en grietas y vuelcos: de dónde vienen y el hecho que lo demuestra.
  final Causa? causa;
  final String detalle;

  /// «Grieta por táctica».
  String get titular => causa == null ? huella.texto : trf('{0} por {1}', [huella.texto, causa!.texto]);

  /// La jugada con su número: «12…Cxe4».
  final String texto;
}

/// Posición en la que se jugó algo flojo, para buscar una jugada mejor.
class Momento {
  const Momento({required this.posicion, this.previa, required this.jugada, required this.mejor, required this.puntos, required this.perdida});
  final Position posicion;

  /// La jugada anterior, para marcarla en el tablero.
  final NormalMove? previa;
  final NormalMove jugada;
  final NormalMove? mejor;

  /// Probabilidad de ganar de las blancas antes de mover, de 0 a 100, y puntos que perdió [jugada].
  final double puntos, perdida;
  Side get bando => posicion.turn;

  /// La jugada con su número: «12…Cxe4».
  String get texto => '${posicion.fullmoves}${bando == Side.white ? '.' : '…'}${sanEspanol(posicion, jugada)}';
}

/// Partida entera evaluada, jugada a jugada.
class Repaso {
  Repaso({required this.partida, required this.puntos, required this.valores, required List<NormalMove?> mejores, List<double?>? segundas}) {
    final q = partida.posiciones;
    for (final (i, m) in partida.jugadas.indexed) {
      final bando = q[i].turn;
      final esMejor = m == mejores[i];
      final perdida = esMejor ? 0.0 : max(0.0, (puntos[i] - puntos[i + 1]) * (bando == Side.white ? 1 : -1));
      double suya(double x) => bando == Side.white ? x : 100 - x;
      // Recuperar una pieza no es un rescate, aunque sea lo único que sirve.
      final recupera = i > 0 && q[i - 1].board.pieceAt(m.to) != null && partida.jugadas[i - 1].to == m.to;
      final segunda = recupera ? null : segundas?[i];
      final huella = Huella.de(antes: suya(puntos[i]), despues: suya(puntos[i + 1]), esMejor: esMejor, segunda: segunda == null ? null : suya(segunda));
      final (causa, detalle) = huella.estropea
          ? Causa.de(antes: q[i], jugada: m, mejor: mejores[i], respuesta: mejores.elementAtOrNull(i + 1), valorAntes: valores[i], valorDespues: valores[i + 1])
          : (null, '');
      jugadas.add(
        JugadaRepasada(
          indice: i,
          bando: bando,
          jugada: m,
          mejor: mejores[i],
          perdida: perdida,
          huella: huella,
          causa: causa,
          detalle: detalle,
          texto: '${q[i].fullmoves}${bando == Side.white ? '.' : '…'}${sanEspanol(q[i], m)}',
        ),
      );
    }
  }

  final Partida partida;

  /// Probabilidad de ganar de las blancas en cada posición, de 0 a 100. Tiene una más que [jugadas].
  final List<double> puntos;

  /// Evaluación de cada posición. Nula si la partida ya había terminado.
  final List<Valor?> valores;
  final jugadas = <JugadaRepasada>[];

  /// Las [cuantos] mayores pérdidas, en el orden de la partida. Con [de], solo las de un bando.
  /// Hay menos si no hubo tantas grietas y vuelcos.
  List<JugadaRepasada> momentos({Side? de, int cuantos = 3}) {
    final l = [
      for (final j in jugadas)
        if (j.huella.estropea && (de == null || j.bando == de)) j,
    ]..sort((a, b) => b.perdida.compareTo(a.perdida));
    return l.take(cuantos).toList()..sort((a, b) => a.indice - b.indice);
  }

  Momento momento(JugadaRepasada j) =>
      Momento(posicion: partida.posiciones[j.indice], previa: j.indice == 0 ? null : partida.jugadas[j.indice - 1], jugada: j.jugada, mejor: j.mejor, puntos: puntos[j.indice], perdida: j.perdida);

  int cuantas(Huella h, Side s) => jugadas.where((j) => j.huella == h && j.bando == s).length;

  /// La causa que más se repite en las grietas y vuelcos de [s], cuántas veces y de cuántas. Nula si no hubo ninguna.
  (Causa, int, int)? causaDe(Side s) {
    final l = [for (final j in jugadas) if (j.bando == s) ?j.causa];
    if (l.isEmpty) return null;
    int n(Causa c) => l.where((x) => x == c).length;
    final c = Causa.values.where(l.contains).reduce((a, b) => n(b) > n(a) ? b : a);
    return (c, n(c), l.length);
  }
}

class RepasoCancelado implements Exception {
  const RepasoCancelado();
  @override
  String toString() => tr('Repaso cancelado.');
}
