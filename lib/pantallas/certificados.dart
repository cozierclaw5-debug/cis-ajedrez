import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/preferencias.dart';
import '../entreno/certificados.dart';
import '../entreno/entreno.dart' hide Material;
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/sonido.dart';
import '../ui/tema.dart';
import 'inicio.dart';
import '../idioma/idioma.dart';

/// No se ve. Cuando la app vuelve a su pantalla principal, entrega el certificado de lo recién conseguido.
class VigiaCertificados extends StatelessWidget {
  const VigiaCertificados({super.key});
  @override
  Widget build(BuildContext context) => ConEntreno(construir: (_, e) => _Vigia(e));
}

class _Vigia extends StatelessWidget {
  const _Vigia(this.e);
  final Entreno e;

  @override
  Widget build(BuildContext context) {
    final p = Ambito.prefs(context);
    if (ModalRoute.isCurrentOf(context) == true && porEntregar(e, p).isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Otro aviso del mismo cuadro pudo entregarlos ya.
        final l = porEntregar(e, p);
        if (l.isEmpty || !context.mounted) return;
        entregar(l, e, p);
        final c = certificados(p).firstWhere((c) => c.meta == l.last);
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaCertificado(c, otros: l.length - 1, nuevo: true)));
      });
    }
    return const SizedBox();
  }
}

/// Felicitación con el nivel de la persona el día en que llegó a la meta.
class PantallaCertificado extends StatefulWidget {
  const PantallaCertificado(this.certificado, {super.key, this.otros = 0, this.nuevo = false});
  final Certificado certificado;

  /// Certificados conseguidos a la vez, que se ven en Progreso.
  final int otros;

  /// Con celebración.
  final bool nuevo;
  @override
  State<PantallaCertificado> createState() => _PantallaCertificadoState();
}

class _PantallaCertificadoState extends State<PantallaCertificado> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: const Duration(seconds: 3), animationBehavior: AnimationBehavior.preserve);
  var _mirado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mirado || !widget.nuevo) return;
    _mirado = true;
    final p = Ambito.prefs(context);
    Sonido.tocar(p, const [Efecto.coronacion]);
    if (p.anima(Efecto.coronacion) && !MediaQuery.disableAnimationsOf(context)) _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), p = Paleta.de(context), c = widget.certificado, nombre = Ambito.prefs(context).nombre;
    final otros = widget.otros;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Certificado'))),
      body: Stack(
        children: [
          FondoPixel(
            child: Pagina(
              ancho: 460,
              centrada: true,
              hijos: [
                const SizedBox(height: 8),
                Tarjeta(
                  relleno: const EdgeInsets.all(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), border: Border.all(color: p.oro, width: 3)),
                    child: Column(
                      children: [
                        Text(nombre.isEmpty ? tr('¡Felicidades!') : trf('¡Felicidades, {0}!', [nombre]), textAlign: TextAlign.center, style: t.textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        Pixel(c.meta.dibujo, tamano: 112),
                        const SizedBox(height: 16),
                        Text(tr(c.meta.titulo), textAlign: TextAlign.center, style: t.textTheme.titleLarge),
                        const SizedBox(height: 14),
                        DecoratedBox(
                          decoration: BoxDecoration(color: p.crema, borderRadius: BorderRadius.circular(10), border: Border.all(color: p.tinta, width: 2)),
                          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Text(tr(c.nivel), textAlign: TextAlign.center, style: t.textTheme.titleMedium)),
                        ),
                        const SizedBox(height: 14),
                        Text(trf('Entregado por Nieve el {0}', [fecha(c.fecha)]), textAlign: TextAlign.center, style: t.textTheme.bodySmall),
                        const Nieve('disponible', tamano: 84),
                      ],
                    ),
                  ),
                ),
                if (otros > 0) ...[
                  const SizedBox(height: 14),
                  Tarjeta(child: Text(otros == 1 ? tr('Hay otro certificado nuevo en Progreso.') : trf('Hay otros {0} certificados nuevos en Progreso.', [otros]))),
                ],
                const SizedBox(height: 18),
                FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Seguir'))),
              ],
            ),
          ),
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Confeti(_anim, [p.oro, p.principal, p.azul, p.acento, p.papel], p.tinta)))),
        ],
      ),
    );
  }
}

/// Cuadraditos que caen una vez.
class _Confeti extends CustomPainter {
  _Confeti(this.anim, this.colores, this.borde) : super(repaint: anim);
  final Animation<double> anim;
  final List<Color> colores;
  final Color borde;

  @override
  void paint(Canvas canvas, Size s) {
    if (!anim.isAnimating) return;
    final azar = Random(7);
    for (var i = 0; i < 70; i++) {
      final x = azar.nextDouble(), retraso = azar.nextDouble() * .35, vaiven = azar.nextDouble() * 6, lado = 6.0 + azar.nextInt(3) * 3;
      final v = (anim.value - retraso) / .65;
      if (v <= 0 || v >= 1) continue;
      // A saltos de cuatro puntos, como el resto de los dibujos.
      double salto(double d) => (d / 4).round() * 4;
      final r = Rect.fromLTWH(salto(x * s.width + sin(v * 6 + vaiven) * 14), salto(v * (s.height + 40) - 20), lado, lado);
      canvas
        ..drawRect(r.inflate(1.5), Paint()..color = borde)
        ..drawRect(r, Paint()..color = colores[i % colores.length]);
    }
  }

  @override
  bool shouldRepaint(_Confeti a) => a.anim != anim || a.borde != borde;
}

/// Los conseguidos, para volver a verlos, y los que faltan.
class PantallaCertificados extends StatelessWidget {
  const PantallaCertificados({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Certificados'))),
    body: ConEntreno(
      construir: (context, e) {
        final l = certificados(Ambito.prefs(context)), hechas = {for (final c in l) c.meta.id};
        return Pagina(
          hijos: [
            if (l.isEmpty) Text(tr('Aquí guardará Nieve sus certificados.')),
            for (final c in l) Fila(tr(c.meta.titulo), sub: fecha(c.fecha), icono: Icons.workspace_premium, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaCertificado(c)))),
            if (hechas.length < metas.length) Titulo(tr('Por conseguir')),
            for (final m in metas.where((m) => !hechas.contains(m.id))) Fila(tr(m.titulo)),
          ],
        );
      },
    ),
  );
}
