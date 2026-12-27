import 'package:dartchess/dartchess.dart';

/// Si quien mueve puede capturar algo que luego no se puede recuperar.
bool hayPiezaSinDefensa(Position p) {
  for (final MapEntry(key: desde, value: casillas) in p.legalMoves.entries) {
    for (final hasta in casillas.squares) {
      final victima = p.board.pieceAt(hasta);
      if (victima == null || victima.color == p.turn) continue;
      final corona = p.board.roleAt(desde) == Role.pawn && (hasta.rank == Rank.first || hasta.rank == Rank.eighth);
      final q = p.play(NormalMove(from: desde, to: hasta, promotion: corona ? Role.queen : null));
      if (!q.legalMoves.values.any((s) => s.has(hasta))) return true;
    }
  }
  return false;
}
