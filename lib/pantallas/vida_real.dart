import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ui/comunes.dart';

/// «Jugar en la vida real»: lo básico de una partida de torneo, con dibujos hechos por código.
/// Las reglas salen de las Leyes del Ajedrez de la FIDE.
class PantallaVidaReal extends StatelessWidget {
  const PantallaVidaReal({super.key});

  static const temas = <(String, Dibujo, List<String>)>[
    ('Antes de empezar', Dibujo.tablero, [
      'Cada jugador tiene una casilla clara en su esquina derecha.',
      'La dama va en la casilla de su color.',
      'Apague el celular. Está prohibido tener aparatos electrónicos en la sala sin permiso del árbitro.',
    ]),
    ('El reloj digital', Dibujo.digital, [
      'Muestra el tiempo que le queda a cada uno. Algunos suman segundos en cada jugada: se llama incremento.',
      'Mueva y después pulse el reloj con la misma mano.',
      'No lo golpee, no lo levante y no deje el dedo encima.',
    ]),
    ('El reloj analógico', Dibujo.analogico, [
      'Tiene dos esferas. La bandera es una aguja pequeña que sube al acercarse la hora y cae cuando el tiempo se agota.',
      'El reloj se ajusta para que el tiempo acabe cuando el minutero llega a las 12.',
    ]),
    ('Pieza tocada, pieza jugada', Dibujo.mano, [
      'Si en su turno toca una pieza suya para moverla, debe moverla si se puede.',
      'Si toca una pieza rival para capturarla, debe capturarla si se puede.',
      'Para acomodar una pieza, avise antes: «compongo».',
      'Mueva siempre con una sola mano.',
    ]),
    ('Jugadas ilegales', Dibujo.alto, [
      'Una jugada ilegal queda hecha cuando se pulsa el reloj.',
      'En ritmo clásico, la primera vez el rival recibe dos minutos más; la segunda, se pierde la partida, salvo que el rival no pueda dar mate de ninguna forma.',
    ]),
    ('La planilla y las tablas', Dibujo.planilla, [
      'En ritmo clásico hay que anotar las jugadas propias y las del rival.',
      'Para ofrecer tablas: mueva, ofrezca y después pulse su reloj. Algunos torneos no permiten acordarlas.',
      'Al terminar, los dos firman la planilla. Antes de firmar, revise el resultado.',
    ]),
    ('Si cree que le hacen trampa', Dibujo.arbitro, [
      'No discuta ni acuse delante de todos. Detenga el reloj y llame al árbitro.',
      'Cuente solo lo que vio.',
      'Si hay duda sobre el resultado, no recoja las piezas: llame al árbitro con el tablero como quedó.',
      'Puede pedir al árbitro que le explique una regla.',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Jugar en la vida real'))),
      body: Pagina(
        ancho: 620,
        hijos: [
          Text(tr('Lo básico para su primer torneo, según las Leyes del Ajedrez de la FIDE. Cada torneo puede tener reglas propias y el blitz cambia algunas: pregunte al árbitro.')),
          for (final (titulo, dibujo, frases) in temas) ...[
            Titulo(tr(titulo)),
            Center(
              child: ExcludeSemantics(
                child: CustomPaint(size: const Size(240, 140), painter: _Dibujante(dibujo, t.colorScheme)),
              ),
            ),
            for (final f in frases) Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr(f), style: t.textTheme.bodyLarge)),
          ],
        ],
      ),
    );
  }
}

enum Dibujo { tablero, digital, analogico, mano, alto, planilla, arbitro }

class _Dibujante extends CustomPainter {
  _Dibujante(this.dibujo, this.c);
  final Dibujo dibujo;
  final ColorScheme c;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = c.onSurface;
    final linea = Paint()
      ..color = c.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final clara = Paint()..color = const Color(0xfff3e9da);
    final oscura = Paint()..color = const Color(0xff7d95ad);
    final acento = Paint()..color = c.primary;
    void caja(Rect r, Paint p, [double radio = 10]) => canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radio)), p);
    void texto(String s, Offset centro, double alto, Color color) {
      final p = TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontSize: alto, fontWeight: FontWeight.w800, color: color)),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(canvas, centro - Offset(p.width / 2, p.height / 2));
    }

    switch (dibujo) {
      case Dibujo.tablero:
        for (var x = 0; x < 8; x++) {
          for (var y = 0; y < 8; y++) {
            canvas.drawRect(Rect.fromLTWH(56 + x * 16, 4 + y * 16.0, 16, 16), (x + y).isEven ? clara : oscura);
          }
        }
        canvas.drawRect(const Rect.fromLTWH(56, 4, 128, 128), linea..strokeWidth = 2);
        // La esquina clara, a la derecha de quien juega.
        canvas.drawCircle(const Offset(176, 124), 13, linea..color = c.primary..strokeWidth = 4);
      case Dibujo.digital:
        caja(const Rect.fromLTWH(10, 35, 220, 85), tinta);
        caja(const Rect.fromLTWH(22, 52, 92, 52), clara, 6);
        caja(const Rect.fromLTWH(126, 52, 92, 52), clara, 6);
        texto('1:30', const Offset(68, 78), 28, const Color(0xff33261d));
        texto('1:12', const Offset(172, 78), 28, const Color(0xff33261d));
        caja(const Rect.fromLTWH(40, 14, 56, 16), acento, 5);
        caja(const Rect.fromLTWH(144, 24, 56, 8), acento, 3);
      case Dibujo.analogico:
        caja(const Rect.fromLTWH(10, 20, 220, 115), acento);
        for (final (cx, minuto) in [(65.0, 9), (175.0, 11)]) {
          final o = Offset(cx, 78);
          canvas.drawCircle(o, 45, clara);
          canvas.drawCircle(o, 45, linea);
          for (var h = 0; h < 12; h++) {
            final a = h * pi / 6, d = Offset(sin(a), -cos(a));
            canvas.drawLine(o + d * 38, o + d * 42, linea..strokeWidth = 2);
          }
          final m = minuto * pi / 6;
          canvas.drawLine(o, o + Offset(sin(m), -cos(m)) * 34, linea..strokeWidth = 3);
          canvas.drawLine(o, o + const Offset(16, 8), linea..strokeWidth = 5);
          // La bandera, junto a las 12.
          canvas.drawPath(Path()..addPolygon([Offset(cx - 2, 40), Offset(cx - 14, minuto == 11 ? 36 : 50), Offset(cx - 2, 49)], true), Paint()..color = const Color(0xffc0392b));
        }
      case Dibujo.mano:
        // Un peón y el dedo que lo toca.
        canvas.drawCircle(const Offset(90, 56), 18, tinta);
        canvas.drawPath(Path()..addPolygon(const [Offset(78, 70), Offset(102, 70), Offset(112, 118), Offset(68, 118)], true), tinta);
        caja(const Rect.fromLTWH(60, 116, 60, 14), tinta, 4);
        canvas.drawLine(const Offset(190, 20), const Offset(116, 56), linea..strokeWidth = 18..color = const Color(0xffd9a57b));
        canvas.drawCircle(const Offset(198, 17), 20, Paint()..color = const Color(0xffd9a57b));
      case Dibujo.alto:
        final centro = const Offset(120, 72);
        canvas.drawPath(Path()..addPolygon([for (var i = 0; i < 8; i++) centro + Offset(cos((i + .5) * pi / 4), sin((i + .5) * pi / 4)) * 66], true), Paint()..color = const Color(0xffc0392b));
        texto(tr('2 min'), centro, 30, Colors.white);
      case Dibujo.planilla:
        caja(const Rect.fromLTWH(65, 4, 110, 132), clara, 6);
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(65, 4, 110, 132), const Radius.circular(6)), linea..strokeWidth = 2);
        for (final (i, j) in const ['1. e4 e5', '2. Cf3 Cc6', '3. Ac4 Ac5', '4. O-O Cf6'].indexed) {
          texto(tr(j), Offset(120, 24 + i * 24.0), 16, const Color(0xff33261d));
        }
        canvas.drawLine(const Offset(80, 120), const Offset(160, 120), linea..strokeWidth = 2);
      case Dibujo.arbitro:
        // Una mano en alto.
        final piel = Paint()..color = const Color(0xffd9a57b);
        caja(const Rect.fromLTWH(92, 60, 56, 56), piel, 18);
        for (var i = 0; i < 4; i++) {
          caja(Rect.fromLTWH(93 + i * 14.0, i == 0 || i == 3 ? 24 : 12, 12, 60), piel, 6);
        }
        canvas.drawLine(const Offset(95, 100), const Offset(74, 70), linea..strokeWidth = 13..color = piel.color);
        caja(const Rect.fromLTWH(96, 112, 48, 26), acento, 4);
    }
  }

  @override
  bool shouldRepaint(_Dibujante o) => o.dibujo != dibujo || o.c != c;
}
