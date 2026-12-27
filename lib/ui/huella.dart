import 'package:material_ui/material_ui.dart';

import '../ajedrez/huellas.dart';

const _pata = ['.#.#.#.', '#.#.#.#', '..###..', '.#####.', '.#####.', '..#.#..'];
const _rota = ['.#.#.#.', '#.#.#.#', '..#.#..', '.##.##.', '.#.###.', '..#.#..'];

/// Color de cada huella, con contraste de 3:1 o más sobre los dos fondos. La forma también cambia, para no depender del color.
Color colorHuella(Huella h) => switch (h) {
  Huella.firme => const Color(0xff8c8279),
  Huella.rodeo => const Color(0xffa9781a),
  Huella.grieta => const Color(0xffc8652f),
  Huella.vuelco => const Color(0xffd1432f),
  Huella.rescate => const Color(0xff2f8f83),
};

/// Pata pixelada: de lado en un rodeo, partida en una grieta y boca abajo en un vuelco. El rescate lleva marco.
class IconoHuella extends StatelessWidget {
  const IconoHuella(this.huella, {super.key, this.tamano = 16});
  final Huella huella;
  final double tamano;
  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: switch (huella) {
      Huella.rodeo => 1,
      Huella.vuelco => 2,
      _ => 0,
    },
    child: CustomPaint(size: Size.square(tamano), painter: _Pintor(huella)),
  );
}

class _Pintor extends CustomPainter {
  const _Pintor(this.huella);
  final Huella huella;
  @override
  void paint(Canvas c, Size s) {
    final n = huella == Huella.rescate ? 11 : 7, p = s.width / n, m = (n - 7) / 2, pincel = Paint()..color = colorHuella(huella)..isAntiAlias = false;
    if (huella == Huella.rescate) c.drawRect((Offset.zero & s).deflate(p / 2), Paint()..color = pincel.color..style = PaintingStyle.stroke..strokeWidth = p);
    for (final (y, fila) in (huella == Huella.grieta ? _rota : _pata).indexed) {
      for (var x = 0; x < 7; x++) {
        if (fila[x] == '#') c.drawRect(Rect.fromLTWH((x + m) * p, (y + m + .5) * p, p, p), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor v) => v.huella != huella;
}
