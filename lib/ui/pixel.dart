import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Dibujo pixelado de la app, sin suavizar.
class Pixel extends StatelessWidget {
  const Pixel(this.ruta, {super.key, this.tamano = 28, this.texto});

  /// Ruta dentro de assets/pixel, sin extensión: «iconos/entrenar», «rango/oro_k», «piezas/wn».
  final String ruta;
  final double tamano;

  /// Descripción para el lector de pantalla. Nula si es solo decoración.
  final String? texto;
  @override
  Widget build(BuildContext context) => Image.asset('assets/pixel/$ruta.png', width: tamano, height: tamano, filterQuality: ruta.startsWith('iconos/') ? FilterQuality.medium : FilterQuality.none, fit: BoxFit.contain, semanticLabel: texto, excludeFromSemantics: texto == null);
}

/// Fondo de ajedrez pixelado del estilo elegido. El texto nunca va directamente encima: use [Tarjeta].
class FondoPixel extends StatelessWidget {
  const FondoPixel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Paleta.de(context).papel,
      image: DecorationImage(
        image: AssetImage(Paleta.de(context).fondo),
        // El dibujo mide 66 píxeles: a 400 de ancho llena un teléfono, y en una ventana ancha se repite.
        scale: 66 / 400,
        repeat: ImageRepeat.repeat,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.none,
        colorFilter: Theme.of(context).brightness == Brightness.dark ? const ColorFilter.mode(Color(0xff8a6f5e), BlendMode.multiply) : null,
      ),
    ),
    child: SizedBox.expand(child: child),
  );
}

/// Panel de papel con contorno, para leer sobre el fondo.
class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.child, this.alPulsar, this.color, this.relleno = const EdgeInsets.all(16)});
  final Widget child;
  final VoidCallback? alPulsar;
  final Color? color;
  final EdgeInsets relleno;
  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final r = BorderRadius.circular(16);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: [BoxShadow(color: const Color(0xff3b2a22).withValues(alpha: .4), offset: const Offset(0, 4))]),
      child: Material(
        color: color ?? p.papel,
        shape: RoundedRectangleBorder(borderRadius: r, side: BorderSide(color: p.tinta, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: alPulsar, child: Padding(padding: relleno, child: child)),
      ),
    );
  }
}
