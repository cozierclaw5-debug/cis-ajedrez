import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/repaso.dart';
import '../ui/huella.dart';
import '../ui/tema.dart';

/// La partida en un plano cartesiano: en X, el tiempo transcurrido; en Y, la calidad de cada jugada, de 0 a 100.
///
/// Y es 100 menos los puntos de probabilidad de ganar que la jugada pierde según Stockfish. Sin los relojes
/// de todas las jugadas, X es el número de jugada.
class GraficoTiempo extends StatefulWidget {
  const GraficoTiempo(this.repaso, {super.key, required this.indice, required this.alIr, required this.alto});
  final Repaso repaso;

  /// Jugadas hechas en la posición que se ve.
  final int indice;
  final void Function(int) alIr;
  final double alto;

  static double calidad(JugadaRepasada j) => (100 - j.perdida).clamp(0, 100).toDouble();

  /// El valor de x de cada jugada: milisegundos transcurridos, o su número.
  static ({List<double> x, bool hayTiempo}) ejeX(Repaso r) {
    final t = r.partida.tiempos, n = r.jugadas.length;
    if (t.length < n || t.take(n).contains(null) || t.take(n).every((v) => v == 0)) return (x: [for (var i = 1; i <= n; i++) i.toDouble()], hayTiempo: false);
    var suma = 0.0;
    return (x: [for (var i = 0; i < n; i++) suma += t[i]!], hayTiempo: true);
  }

  /// Fin del eje X y separación de las marcas, en valores redondos: segundos o jugadas.
  static ({double fin, double paso}) escala(double maximo, bool hayTiempo) {
    final pasos = hayTiempo
        ? const [1000, 2000, 5000, 10000, 15000, 30000, 60000, 120000, 300000, 600000, 900000, 1800000, 3600000]
        : const [1, 2, 5, 10, 20, 50, 100];
    final paso = pasos.firstWhere((p) => maximo / p <= 6, orElse: () => pasos.last).toDouble();
    return (fin: max(1, (maximo / paso).ceil()) * paso, paso: paso);
  }

  /// Rótulo de una marca del eje X.
  static String marca(double v, bool hayTiempo) {
    if (!hayTiempo) return '${v.round()}';
    final s = (v / 1000).round();
    return s < 60 ? '$s' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  static String reloj(num ms) {
    final s = ms / 1000;
    if (s < 60) return '${s < 10 ? s.toStringAsFixed(1).replaceAll('.', ingles ? '.' : ',') : s.round()} s';
    return '${s ~/ 60} min ${(s % 60).floor()} s';
  }

  @override
  State<GraficoTiempo> createState() => _GraficoTiempoState();
}

class _GraficoTiempoState extends State<GraficoTiempo> {
  int? _sobre;
  static const _izquierda = 34.0, _derecha = 16.0, _arriba = 28.0, _abajo = 22.0;

  static Offset _punto(double x, double y, double fin, Size s) => Offset(_izquierda + (s.width - _izquierda - _derecha) * x / fin, _Pintor.alturaDe(y, s.height));

  int _cercana(Offset o, Size s, List<double> x, double fin) {
    var mejor = 0;
    var d = double.infinity;
    for (var i = 0; i < x.length; i++) {
      final p = _punto(x[i], GraficoTiempo.calidad(widget.repaso.jugadas[i]), fin, s);
      final e = (p - o).distanceSquared;
      if (e < d) (d, mejor) = (e, i);
    }
    return mejor;
  }

  String _describir(int i, bool hayTiempo) {
    final j = widget.repaso.jugadas[i];
    final pensado = hayTiempo ? trf(' · pensó {0}', [GraficoTiempo.reloj(widget.repaso.partida.tiempos[i]!)]) : '';
    return '${j.texto}$pensado · Y = ${GraficoTiempo.calidad(j).round()} · ${j.titular.toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.repaso, t = Theme.of(context);
    if (r.jugadas.isEmpty) return const SizedBox.shrink();
    final (:x, :hayTiempo) = GraficoTiempo.ejeX(r);
    final n = r.jugadas.length;
    final i = (_sobre ?? widget.indice - 1).clamp(0, n - 1);
    final suave = t.textTheme.bodySmall!;
    final (:fin, paso: _) = GraficoTiempo.escala(x.last, hayTiempo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr(hayTiempo ? 'Calidad de cada jugada (Y) según el tiempo (X)' : 'Calidad de cada jugada (Y) según el número de jugada (X)'), style: t.textTheme.titleSmall),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(_describir(i, hayTiempo), style: suave.copyWith(color: t.colorScheme.onSurface, fontWeight: FontWeight.w600)),
        ),
        Semantics(
          slider: true,
          label: tr(hayTiempo ? 'Gráfico de calidad por tiempo' : 'Gráfico de calidad por jugada'),
          value: _describir(i, hayTiempo),
          increasedValue: _describir(min(i + 1, n - 1), hayTiempo),
          decreasedValue: _describir(max(i - 1, 0), hayTiempo),
          onIncrease: () => widget.alIr(min(i + 2, n)),
          onDecrease: () => widget.alIr(max(i, 1)),
          child: LayoutBuilder(
            builder: (context, c) {
              final tam = Size(c.maxWidth, widget.alto);
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onHover: (e) => setState(() => _sobre = _cercana(e.localPosition, tam, x, fin)),
                onExit: (_) => setState(() => _sobre = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (e) => widget.alIr(_cercana(e.localPosition, tam, x, fin) + 1),
                  child: CustomPaint(
                    size: tam,
                    painter: _Pintor(r, x, hayTiempo, i, Paleta.de(context).tinta, t.colorScheme.surfaceContainer, suave),
                  ),
                ),
              );
            },
          ),
        ),
        Text(tr(hayTiempo ? 'X: tiempo de la partida (segundos o minutos:segundos). Y: calidad, de 0 a 100.' : 'X: número de jugada. Y: calidad, de 0 a 100.'), style: suave),
        const SizedBox(height: 4),
        Text(tr('Círculos claros, blancas. Oscuros, negras. Con borde de color, la jugada tiene un fallo.'), style: suave),
        if (!hayTiempo) Text(tr('Esta partida no trae el tiempo de cada jugada.'), style: suave),
      ],
    );
  }
}

class _Pintor extends CustomPainter {
  const _Pintor(this.repaso, this.x, this.hayTiempo, this.elegida, this.tinta, this.fondo, this.letra);
  final Repaso repaso;
  final List<double> x;
  final bool hayTiempo;
  final int elegida;
  final Color tinta, fondo;
  final TextStyle letra;

  static double alturaDe(double y, double alto) => _GraficoTiempoState._arriba + (alto - _GraficoTiempoState._arriba - _GraficoTiempoState._abajo) * (1 - y / 100);

  @override
  void paint(Canvas canvas, Size s) {
    const izq = _GraficoTiempoState._izquierda;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(8)), Paint()..color = fondo);
    final (:fin, :paso) = GraficoTiempo.escala(x.last, hayTiempo);
    final cuadricula = Paint()..color = tinta.withValues(alpha: .16);
    final eje = Paint()
      ..color = tinta
      ..strokeWidth = 2;
    final origen = Offset(izq, alturaDe(0, s.height));
    void texto(String t, Offset Function(Size) donde, {bool fuerte = false}) {
      final p = TextPainter(text: TextSpan(text: t, style: fuerte ? letra.copyWith(color: tinta, fontWeight: FontWeight.w700) : letra), textDirection: TextDirection.ltr)..layout();
      p.paint(canvas, donde(p.size));
    }

    // Cuadrícula y marcas: en Y de 25 en 25; en X, en valores redondos.
    for (var v = 0; v <= 100; v += 25) {
      final y = alturaDe(v.toDouble(), s.height);
      canvas.drawLine(Offset(izq, y), Offset(s.width - _GraficoTiempoState._derecha, y), cuadricula);
      texto('$v', (t) => Offset(izq - t.width - 6, y - t.height / 2));
    }
    for (var v = 0.0; v <= fin + paso / 2; v += paso) {
      final dx = _GraficoTiempoState._punto(v, 0, fin, s).dx;
      canvas.drawLine(Offset(dx, alturaDe(100, s.height)), Offset(dx, origen.dy), cuadricula);
      if (v > 0) texto(GraficoTiempo.marca(v, hayTiempo), (t) => Offset(dx - t.width / 2, origen.dy + 4));
    }
    // Los dos ejes, con su flecha y su nombre.
    final puntaX = Offset(s.width - 4, origen.dy), puntaY = Offset(izq, 4);
    canvas.drawLine(origen, puntaX, eje);
    canvas.drawLine(origen, puntaY, eje);
    canvas.drawPath(Path()..addPolygon([puntaX, puntaX + const Offset(-8, -4), puntaX + const Offset(-8, 4)], true), Paint()..color = tinta);
    canvas.drawPath(Path()..addPolygon([puntaY, puntaY + const Offset(-4, 8), puntaY + const Offset(4, 8)], true), Paint()..color = tinta);
    texto('X', (t) => Offset(s.width - t.width - 3, origen.dy - t.height - 4), fuerte: true);
    texto('Y', (t) => Offset(izq - t.width - 8, 2), fuerte: true);
    Offset punto(int i) => _GraficoTiempoState._punto(x[i], GraficoTiempo.calidad(repaso.jugadas[i]), fin, s);
    // Una línea por bando: unir las dos haría dientes de sierra sin sentido.
    for (final bando in Side.values) {
      final camino = Path();
      var primero = true;
      for (final (i, j) in repaso.jugadas.indexed) {
        if (j.bando != bando) continue;
        final p = punto(i);
        primero ? camino.moveTo(p.dx, p.dy) : camino.lineTo(p.dx, p.dy);
        primero = false;
      }
      canvas.drawPath(camino, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = bando == Side.white ? tinta.withValues(alpha: .3) : tinta.withValues(alpha: .6));
    }
    for (final (i, j) in repaso.jugadas.indexed) {
      final p = punto(i), grande = i == elegida ? 7.0 : 4.5;
      canvas.drawCircle(p, grande, Paint()..color = j.bando == Side.white ? const Color(0xfffbf6ec) : const Color(0xff3b2a22));
      canvas.drawCircle(p, grande, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = j.huella.estropea ? 2.5 : 1
        ..color = j.huella.estropea ? colorHuella(j.huella) : tinta);
    }
  }

  @override
  bool shouldRepaint(_Pintor o) => o.repaso != repaso || o.elegida != elegida || o.tinta != tinta || o.fondo != fondo;
}
