import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import '../ajedrez/analizador.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/repaso.dart';
import '../datos/base.dart';
import 'derrotas.dart';

/// Los tiempos por jugada de una partida guardada. Vacío si no tiene reloj.
List<int?> relojDe(PartidaGuardada g) {
  try {
    return tiemposDe((jsonDecode(g.detail) as Map<String, dynamic>)['tiempos']);
  } catch (_) {
    return const [];
  }
}

/// Qué pedía una posición: solo había una jugada buena, o daba casi igual.
enum Pide { pensar, mover }

/// Una jugada propia cuyo tiempo no encaja con lo que pedía la posición.
class Momentos {
  Momentos(this.posicion, this.previa, this.pide, this.gastado, this.normal);
  final Position posicion;
  final NormalMove? previa;
  final Pide pide;

  /// Milisegundos en esta jugada y lo habitual en la partida.
  final int gastado, normal;

  bool get deprisa => pide == Pide.pensar && gastado < normal * .6;
  bool get demasiado => pide == Pide.mover && gastado > normal * 2 && gastado > 10000;
}

/// Puntos de ventaja de la primera respuesta sobre la segunda a partir de los cuales solo hay una buena.
const _unica = 15.0, _igual = 5.0;

/// Recorre las jugadas propias de partidas ya terminadas. No mira la apertura (las seis primeras de cada bando).
Future<List<Momentos>> revisarReloj(Analizador motor, List<PartidaGuardada> partidas, {Duration tiempo = const Duration(milliseconds: 250), bool Function()? sigue, void Function(double)? alAvanzar}) async {
  final r = <Momentos>[];
  for (final (n, g) in partidas.indexed) {
    final lado = ladoDe(g), relojes = relojDe(g);
    if (lado == null) continue;
    final p = Partida.desdeUci(g.startFen, g.moves);
    final mias = [for (var i = 12; i < p.jugadas.length && i < relojes.length; i++) if (p.posiciones[i].turn == lado && relojes[i] != null) i];
    if (mias.length < 4) continue;
    final orden = [for (final i in mias) relojes[i]!]..sort();
    final normal = orden[orden.length ~/ 2];
    for (final (k, i) in mias.indexed) {
      if (sigue?.call() == false) return r;
      alAvanzar?.call((n + k / mias.length) / partidas.length);
      final pos = p.posiciones[i];
      final lineas = (await motor.consultar(pos, tiempo: tiempo, lineas: 2)).lineas;
      if (lineas.isEmpty) continue;
      final Pide pide;
      if (lineas.length < 2) {
        pide = Pide.mover;
      } else {
        final ventaja = (probabilidad(lineas[0].valor) - probabilidad(lineas[1].valor)).abs();
        // Recuperar la pieza que acaban de tomar se ve sin pensar.
        final mejor = leerUci(pos, lineas[0].jugadas.first);
        final recupera = i > 0 && mejor != null && p.posiciones[i - 1].board.pieceAt(p.jugadas[i - 1].to) != null && mejor.to == p.jugadas[i - 1].to;
        if (ventaja >= _unica && !recupera) {
          pide = Pide.pensar;
        } else if (ventaja <= _igual || recupera) {
          pide = Pide.mover;
        } else {
          continue;
        }
      }
      r.add(Momentos(pos, i == 0 ? null : p.jugadas[i - 1], pide, relojes[i]!, normal));
    }
  }
  return r;
}
