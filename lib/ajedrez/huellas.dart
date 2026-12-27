import 'package:dartchess/dartchess.dart';

import 'explicacion.dart' show conArticulo;
import 'motor.dart';
import 'notacion.dart';

import '../idioma/idioma.dart';

/// Lo que una jugada hace con el resultado que se podía esperar. No es una nota: dice qué cambió.
enum Huella {
  firme('Firme', 'Conserva lo que tenía'),
  rodeo('Rodeo', 'Conserva el resultado, pero alarga el camino'),
  grieta('Grieta', 'Le da al rival una oportunidad concreta'),
  vuelco('Vuelco', 'Cambia el resultado esperado'),
  rescate('Rescate', 'Era la única jugada que salvaba la posición');

  const Huella(this._texto, this._explicacion);
  final String _texto, _explicacion;
  String get texto => tr(_texto);
  String get explicacion => tr(_explicacion);

  /// Conviene volver a ella.
  bool get estropea => this == grieta || this == vuelco;

  /// Con 75 o más se espera ganar, y con 25 o menos, perder. Son unos tres peones de ventaja.
  static int _espera(double p) => p >= 75 ? 1 : p <= 25 ? -1 : 0;

  /// Lo que baja de aquí no se cuenta: con poco tiempo, el motor cambia de opinión.
  static const leve = 3.0, seria = 8.0;

  /// [antes] y [despues] son la probabilidad de ganar de quien mueve, de 0 a 100.
  /// [segunda], la que le habría dejado la segunda mejor jugada, si la había.
  static Huella de({required double antes, required double despues, required bool esMejor, double? segunda}) {
    if (esMejor) return segunda != null && _espera(antes) >= 0 && _espera(antes) < 1 && _espera(segunda) < 0 && antes - segunda >= 15 ? rescate : firme;
    final pierde = antes - despues;
    if (pierde < leve) return firme;
    if (_espera(despues) < _espera(antes) && pierde >= seria) return vuelco;
    return pierde < seria || _espera(antes) == 1 ? rodeo : grieta;
  }
}

/// De dónde viene una grieta o un vuelco. Se decide con las reglas y con las respuestas del motor.
enum Causa {
  rey('rey'),
  material('material'),
  tactica('táctica'),
  apertura('apertura'),
  finales('final'),

  /// Ninguna de las otras se puede comprobar.
  posicion('posición');

  const Causa(this._texto);
  final String _texto;
  String get texto => tr(_texto);

  /// La causa y el hecho que la demuestra, con mayúscula y punto. [respuesta] es la mejor contestación a [jugada].
  static (Causa, String) de({required Position antes, required NormalMove jugada, NormalMove? mejor, NormalMove? respuesta, Valor? valorAntes, Valor? valorDespues}) {
    final s = antes.turn == Side.white ? 1 : -1, despues = antes.play(jugada);
    int mate(Valor? v) => (v?.mate ?? 0) * s;
    final preferia = mejor == null ? tr('Había algo mejor.') : trf('Stockfish prefería {0}.', [sanEspanol(antes, mejor)]);
    if (mate(valorDespues) < 0 && mate(valorAntes) >= 0) return (rey, trf('Permite un mate en {0}.', [mate(valorDespues).abs()]));
    if (despues.isCheckmate) return (rey, tr('Es mate.'));
    if (mate(valorAntes) > 0 && mate(valorDespues) <= 0) return (tactica, trf('Había un mate en {0}. {1}', [mate(valorAntes), preferia]));
    if (respuesta != null && ganancia(despues, respuesta) - capturado(antes, jugada) >= 2) {
      final en = respuesta.to, sola = !jugadasLegales(despues.play(respuesta)).any((x) => x.to == en);
      final papel = despues.board.roleAt(en)!;
      return (material, trf(sola ? '{0} captura {1}, que no tenía defensa.' : '{0} captura {1}.', [sanEspanol(despues, respuesta), conArticulo(papel, en)]));
    }
    if (mejor != null && ganancia(antes, mejor) >= 2) return (tactica, trf('{0} capturaba {1}.', [sanEspanol(antes, mejor), conArticulo(antes.board.roleAt(mejor.to)!, mejor.to)]));
    // Un jaque o una entrega que era lo mejor también es táctica.
    if (mejor != null && antes.play(mejor).isCheck) return (tactica, trf('{0} daba jaque.', [sanEspanol(antes, mejor)]));
    if (mejor != null && capturado(antes, mejor) > 0 && ganancia(antes, mejor) < 0) return (tactica, trf('Había una entrega: {0}.', [sanEspanol(antes, mejor)]));
    if (respuesta != null && despues.play(respuesta).isCheck) return (tactica, trf('La respuesta {0} llega con jaque. {1}', [sanEspanol(despues, respuesta), preferia]));
    if (antes.fullmoves <= 10) return (apertura, preferia);
    final piezas = antes.board.occupied.diff(antes.board.pawns).diff(antes.board.kings);
    return (piezas.size <= 4 ? finales : posicion, preferia);
  }
}

const _valor = {Role.pawn: 1, Role.knight: 3, Role.bishop: 3, Role.rook: 5, Role.queen: 9, Role.king: 0};

/// Valor de la pieza que [m] captura.
int capturado(Position p, NormalMove m) {
  final suya = p.board.pieceAt(m.to);
  if (suya != null) return suya.color == p.turn ? 0 : _valor[suya.role]!; // Rey y torre propia: enroque.
  return p.board.roleAt(m.from) == Role.pawn && m.from.file != m.to.file ? 1 : 0;
}

/// Material que gana una captura, descontando la pieza que captura si se la pueden comer.
int ganancia(Position p, NormalMove m) {
  final gana = capturado(p, m);
  if (gana == 0) return 0;
  final recapturan = jugadasLegales(p.play(m)).any((x) => x.to == m.to);
  return gana - (recapturan ? _valor[p.board.roleAt(m.from)]! : 0);
}
