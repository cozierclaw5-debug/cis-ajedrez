import 'dart:typed_data';

/// Un cuadro YUV420 de la cámara, en RGBA y girado [giro] grados a la derecha (0, 90, 180 o 270).
({Uint8List rgba, int ancho, int alto}) yuvARgba({
  required int ancho,
  required int alto,
  required Uint8List y,
  required Uint8List u,
  required Uint8List v,
  required int filaY,
  required int filaUv,
  required int pasoUv,
  int giro = 0,
}) {
  final girado = giro % 180 != 0;
  final an = girado ? alto : ancho, al = girado ? ancho : alto;
  final r = Uint8List(an * al * 4);
  for (var fila = 0; fila < alto; fila++) {
    for (var col = 0; col < ancho; col++) {
      final luz = y[fila * filaY + col];
      final j = (fila >> 1) * filaUv + (col >> 1) * pasoUv;
      final cb = u[j] - 128, cr = v[j] - 128;
      final (x, z) = switch (giro) {
        90 => (alto - 1 - fila, col),
        180 => (ancho - 1 - col, alto - 1 - fila),
        270 => (fila, ancho - 1 - col),
        _ => (col, fila),
      };
      final k = (z * an + x) * 4;
      final rojo = luz + ((91881 * cr) >> 16), verde = luz - ((22554 * cb + 46802 * cr) >> 16), azul = luz + ((116130 * cb) >> 16);
      r[k] = rojo < 0 ? 0 : (rojo > 255 ? 255 : rojo);
      r[k + 1] = verde < 0 ? 0 : (verde > 255 ? 255 : verde);
      r[k + 2] = azul < 0 ? 0 : (azul > 255 ? 255 : azul);
      r[k + 3] = 255;
    }
  }
  return (rgba: r, ancho: an, alto: al);
}
