import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import '../idioma/idioma.dart';

/// Evaluación que se arrastra: de -3, ventaja decisiva de las negras, a 3, de las blancas.
/// La línea blanca se inclina hacia quien está mejor y suelta chispas.
class Balanza extends StatefulWidget {
  const Balanza({super.key, required this.valor, required this.texto, required this.alCambiar});
  final int valor;
  final String Function(int) texto;
  final void Function(int)? alCambiar;
  @override
  State<Balanza> createState() => _BalanzaState();
}

class _BalanzaState extends State<Balanza> with TickerProviderStateMixin {
  late final _linea = AnimationController.unbounded(vsync: this, value: widget.valor.toDouble(), animationBehavior: AnimationBehavior.preserve);
  late final _chispas = AnimationController(vsync: this, duration: const Duration(milliseconds: 750), animationBehavior: AnimationBehavior.preserve);
  var _lado = 1;

  @override
  void didUpdateWidget(Balanza v) {
    super.didUpdateWidget(v);
    if (v.valor == widget.valor) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _linea.value = widget.valor.toDouble();
      return;
    }
    _linea.animateTo(widget.valor.toDouble(), duration: const Duration(milliseconds: 260), curve: Curves.easeOutBack);
    _lado = widget.valor > v.valor ? 1 : -1;
    _chispas.forward(from: 0);
  }

  @override
  void dispose() {
    _linea.dispose();
    _chispas.dispose();
    super.dispose();
  }

  void _poner(int v) {
    final n = v.clamp(-3, 3);
    if (n == widget.valor || widget.alCambiar == null) return;
    HapticFeedback.selectionClick();
    widget.alCambiar!(n);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.valor, activo = widget.alCambiar != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            void ir(Offset o) => _poner(((o.dx / c.maxWidth - .5) / _Pintor.paso).round());
            return Semantics(
              slider: true,
              label: tr('Evaluación'),
              value: widget.texto(v),
              increasedValue: v < 3 ? widget.texto(v + 1) : null,
              decreasedValue: v > -3 ? widget.texto(v - 1) : null,
              onIncrease: activo && v < 3 ? () => _poner(v + 1) : null,
              onDecrease: activo && v > -3 ? () => _poner(v - 1) : null,
              child: GestureDetector(
                key: const ValueKey('balanza'),
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: (d) => ir(d.localPosition),
                onHorizontalDragUpdate: (d) => ir(d.localPosition),
                child: SizedBox(height: 84, child: CustomPaint(painter: _Pintor(_linea, _chispas, () => _lado, Paleta.de(context).tinta))),
              ),
            );
          },
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Flexible(child: Text(tr('Negras'))), Flexible(child: Text(tr('Blancas')))]),
        const SizedBox(height: 6),
        ExcludeSemantics(child: Text(widget.texto(v), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
      ],
    );
  }
}

class _Pintor extends CustomPainter {
  _Pintor(this.linea, this.chispas, this.lado, this.tinta) : super(repaint: Listenable.merge([linea, chispas]));
  final Animation<double> linea, chispas;
  final int Function() lado;
  final Color tinta;

  /// Separación entre dos valores, en partes del ancho.
  static const paso = .145;

  @override
  void paint(Canvas c, Size s) {
    final caja = RRect.fromRectAndRadius(Rect.fromLTWH(1, 18, s.width - 2, s.height - 36), const Radius.circular(12));
    double en(num v) => s.width * (.5 + v * paso);
    c
      ..drawRRect(caja, Paint()..shader = const LinearGradient(colors: [Color(0xff2b1f1a), Color(0xff5f7994), Color(0xffc9b391)]).createShader(caja.outerRect))
      ..drawRRect(caja, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = tinta);
    for (var v = -3; v <= 3; v++) {
      c.drawRect(Rect.fromCenter(center: Offset(en(v), s.height / 2), width: 3, height: 3), Paint()..color = Colors.white54);
    }
    final x = en(linea.value), giro = linea.value * .1;
    c
      ..save()
      ..translate(x, s.height / 2)
      ..rotate(giro)
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: 6, height: 70), Paint()..color = const Color(0xff2b1b14))
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: 3, height: 68), Paint()..color = Colors.white)
      ..restore();
    final t = chispas.value;
    if (t == 0 || t == 1) return;
    // Saltan de la línea, sobre todo de la punta, hacia donde se inclina, y caen.
    for (var i = 0; i < 24; i++) {
      final r = Random(i * 7 + 3), vx = lado() * (14 + r.nextDouble() * 62) - lado() * (i % 4 == 0 ? 40 : 0), vy = -10 + r.nextDouble() * 34;
      final alto = 34 - (i % 3) * 14.0;
      final o = Offset(x + sin(giro) * alto + vx * t, s.height / 2 - cos(giro) * alto + vy * t + 52 * t * t), l = (r.nextInt(3) + 3) * (1 - t * .5);
      final a = 1 - t * t;
      c
        ..drawRect(Rect.fromCenter(center: o, width: l + 1.5, height: l + 1.5), Paint()..color = const Color(0xff2b1b14).withValues(alpha: a * .7))
        ..drawRect(Rect.fromCenter(center: o, width: l, height: l), Paint()..color = Colors.white.withValues(alpha: a));
    }
  }

  @override
  bool shouldRepaint(_Pintor v) => v.tinta != tinta;
}
