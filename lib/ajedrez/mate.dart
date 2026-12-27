import 'package:dartchess/dartchess.dart';

import 'notacion.dart';

/// ¿Puede el bando al turno dar mate en [n] jugadas o menos? Búsqueda completa.
bool hayMateEn(Position p, int n) => jugadasLegales(p).any((m) => fuerzaMate(p, m, n));

/// ¿La jugada [m] fuerza el mate en [n] jugadas o menos, contra cualquier defensa?
bool fuerzaMate(Position p, NormalMove m, int n) {
  final q = p.play(m);
  if (q.isCheckmate) return true;
  if (n <= 1 || q.isStalemate || q.isInsufficientMaterial) return false;
  // Si basta una jugada más, el rival debe quedar siempre expuesto a mate.
  return jugadasLegales(q).every((r) => hayMateEn(q.play(r), n - 1));
}
