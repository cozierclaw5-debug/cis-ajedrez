import 'dart:ui' as ui;

import 'package:dartchess/dartchess.dart';

import '../ajedrez/partida.dart';
import 'rastreo.dart';

/// Las jugadas en notación inglesa numerada, como las pide el lector.
String jugadasEnIngles(Partida p) {
  final b = StringBuffer();
  final posiciones = p.posiciones;
  for (final (i, m) in p.jugadas.indexed) {
    final q = posiciones[i];
    if (q.turn == Side.white) b.write('${q.fullmoves}. ');
    b.write('${q.makeSan(m).$2} ');
  }
  return b.toString().trim();
}

/// Partida contra Nieve en un tablero de verdad: la cámara lee las jugadas de la persona y la flecha marca las de Nieve.
/// La flecha nunca muestra qué jugar a la persona.
class PartidaReal {
  PartidaReal(this.rastreador, {required this.persona, required this.responder});

  final Rastreador rastreador;
  final Side persona;
  final Future<NormalMove> Function(Partida) responder;
  var partida = Partida();

  /// La jugada de Nieve que aún no se ve hecha en el tablero.
  NormalMove? porMover;
  var _pensando = false;

  bool get leToca => !partida.posicion.isGameOver && partida.posicion.turn == persona;

  Future<void> cuadro(ui.Image imagen, Duration momento) async {
    await rastreador.paso(imagen, momento);
    if (rastreador.cuantas > partida.jugadas.length) {
      final leida = leerPartida(rastreador.jugadas).partida;
      partida = leida..ir(leida.jugadas.length);
      porMover = null;
    } else if (porMover != null && rastreador.coincide == true) {
      porMover = null;
    }
    // Volver a coincidir borra el aviso: aquí solo importa cómo está el tablero ahora.
    if (rastreador.coincide == true) rastreador.desajuste = null;
    await moverNieve();
  }

  /// Si le toca a Nieve, piensa su jugada y la anota.
  Future<void> moverNieve() async {
    if (_pensando || partida.posicion.isGameOver || partida.posicion.turn == persona) return;
    _pensando = true;
    final antes = partida;
    try {
      final m = await responder(antes);
      if (!identical(antes, partida)) return;
      antes.jugar(m);
      porMover = m;
      rastreador.poner(jugadasEnIngles(antes), deNieve: true);
    } finally {
      _pensando = false;
    }
  }

  /// Borra la última jugada de la persona y la respuesta de Nieve, por si se leyó mal.
  void deshacer() {
    var n = partida.jugadas.length - 1;
    while (n >= 0 && partida.posiciones[n].turn != persona) {
      n--;
    }
    if (n < 0) return;
    partida = partida.copia(indice: n)..cortar(n);
    porMover = null;
    rastreador.poner(jugadasEnIngles(partida));
  }
}
