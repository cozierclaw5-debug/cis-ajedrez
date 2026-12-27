import 'dart:ui';

/// Lleva el tablero visto de frente a las cuatro esquinas marcadas en el video (perspectiva plana).
/// [esquinas] van en este orden: a1, h1, h8, a8.
class Perspectiva {
  Perspectiva(List<Offset> esquinas) {
    final [p0, p1, p2, p3] = esquinas;
    final sx = p0.dx - p1.dx + p2.dx - p3.dx, sy = p0.dy - p1.dy + p2.dy - p3.dy;
    final dx1 = p1.dx - p2.dx, dx2 = p3.dx - p2.dx, dy1 = p1.dy - p2.dy, dy2 = p3.dy - p2.dy;
    final det = dx1 * dy2 - dx2 * dy1;
    final g = det == 0 ? 0.0 : (sx * dy2 - dx2 * sy) / det, h = det == 0 ? 0.0 : (dx1 * sy - sx * dy1) / det;
    _m = [p1.dx - p0.dx + g * p1.dx, p3.dx - p0.dx + h * p3.dx, p0.dx, p1.dy - p0.dy + g * p1.dy, p3.dy - p0.dy + h * p3.dy, p0.dy, g, h];
  }

  late final List<double> _m;

  /// [columna] y [fila] de 0 a 8, contadas desde la esquina de a1.
  Offset punto(double columna, double fila) {
    final u = columna / 8, v = fila / 8, w = _m[6] * u + _m[7] * v + 1;
    return Offset((_m[0] * u + _m[1] * v + _m[2]) / w, (_m[3] * u + _m[4] * v + _m[5]) / w);
  }
}

/// Pone en orden a1, h1, h8, a8 cuatro toques dados en cualquier orden, con las blancas abajo en la imagen.
/// [giro] rota el tablero un cuarto de vuelta por cada unidad. Nulo si no forman un cuadrilátero que sirva.
List<Offset>? ordenar(List<Offset> toques, [int giro = 0]) {
  if (toques.length != 4) return null;
  final centro = toques.reduce((a, b) => a + b) / 4;
  // De menor a mayor ángulo se recorre en el sentido del reloj, porque la pantalla crece hacia abajo.
  final l = [...toques]..sort((a, b) => (a - centro).direction.compareTo((b - centro).direction));
  var area = 0.0;
  for (var i = 0; i < 4; i++) {
    final a = l[i], b = l[(i + 1) % 4], c = l[(i + 2) % 4];
    if ((b.dx - a.dx) * (c.dy - b.dy) - (b.dy - a.dy) * (c.dx - b.dx) <= 0) return null;
    area += a.dx * b.dy - b.dx * a.dy;
  }
  if (area.abs() / 2 < .02) return null;
  // El lado de abajo es el de mayor altura media: su extremo izquierdo es a1.
  var abajo = 0;
  for (var i = 1; i < 4; i++) {
    if (l[i].dy + l[(i + 1) % 4].dy > l[abajo].dy + l[(abajo + 1) % 4].dy) abajo = i;
  }
  final a1 = (abajo + 1 + giro) % 4;
  // Hacia atrás en el recorrido: a1, h1, h8, a8.
  return [for (var i = 0; i < 4; i++) l[(a1 - i + 4) % 4]];
}
