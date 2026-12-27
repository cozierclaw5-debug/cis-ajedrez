import 'package:material_ui/material_ui.dart';

import 'pixel.dart';
import '../idioma/idioma.dart';

/// Nieve en uno de sus siete estados.
class Nieve extends StatelessWidget {
  const Nieve(this.estado, {super.key, this.tamano = 96});
  final String estado;
  final double tamano;
  static const _texto = {
    'disponible': 'disponible',
    'escuchando': 'escuchando',
    'pensando': 'pensando',
    'consultando': 'consultando Stockfish',
    'hablando': 'hablando',
    'confirmar': 'esperando confirmación',
    'sin': 'modelo no disponible',
  };
  @override
  Widget build(BuildContext context) => Pixel('nieve/sprite', tamano: tamano, texto: 'Nieve, ${tr(_texto[estado] ?? estado)}');
}

/// Contenido desplazable con márgenes y ancho máximo de lectura.
class Pagina extends StatelessWidget {
  const Pagina({super.key, required this.hijos, this.ancho = 760, this.centrada = false});
  final List<Widget> hijos;
  final double ancho;
  final bool centrada;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Align(
        alignment: centrada ? Alignment.topCenter : Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ancho),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: hijos),
        ),
      ),
    ),
  );
}

class Titulo extends StatelessWidget {
  const Titulo(this.texto, {super.key, this.accion});
  final String texto;
  final Widget? accion;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 6),
    child: Row(
      children: [
        Expanded(child: Semantics(header: true, child: Text(texto, style: Theme.of(context).textTheme.titleMedium))),
        ?accion,
      ],
    ),
  );
}

class Fila extends StatelessWidget {
  const Fila(this.titulo, {super.key, this.sub, this.valor, this.icono, this.alPulsar});
  final String titulo;
  final String? sub, valor;
  final IconData? icono;
  final VoidCallback? alPulsar;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    // Con letra grande, el valor baja a su propia línea.
    final debajo = MediaQuery.textScalerOf(context).scale(10) > 13;
    final textoValor = valor == null ? null : Text(valor!, style: t.textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600));
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.dividerTheme.color!))),
      child: InkWell(
        onTap: alPulsar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                if (icono != null) ...[Icon(icono, size: 22, color: t.colorScheme.primary), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      if (sub != null) Text(sub!, style: t.textTheme.bodySmall),
                      if (debajo) ?textoValor,
                    ],
                  ),
                ),
                if (!debajo && textoValor != null) ...[const SizedBox(width: 10), textoValor],
                if (alPulsar != null) Icon(Icons.chevron_right, size: 20, color: t.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Vacio extends StatelessWidget {
  const Vacio({super.key, required this.titulo, required this.texto, this.estado = 'disponible', this.accion});
  final String titulo, texto, estado;
  final Widget? accion;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Nieve(estado, tamano: 132),
            const SizedBox(height: 16),
            Text(titulo, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(texto, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (accion != null) ...[const SizedBox(height: 20), accion!],
          ],
        ),
      ),
    ),
  );
}

Future<bool> confirmar(BuildContext context, {required String titulo, required String texto, required String si}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cancelar'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(si)),
        ],
      ),
    ) ??
    false;

void avisar(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(texto)));

const _meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
List<String> get meses => [for (final m in _meses) tr(m)];
String diaMes(DateTime d) => ingles ? '${tr(_meses[d.month - 1])} ${d.day}' : '${d.day} de ${_meses[d.month - 1]}';
String fecha(DateTime d) => '${diaMes(d)}${ingles ? ',' : ' de'} ${d.year}';
String duracion(Duration d) => switch (d) {
  _ when d.inHours > 0 => '${d.inHours} h ${d.inMinutes % 60} min',
  _ when d.inMinutes > 0 => '${d.inMinutes} min ${d.inSeconds % 60} s',
  _ => '${d.inSeconds} s',
};

/// Fila de acciones con dibujo y nombre debajo, a partes iguales. Sin acción, el botón se ve apagado.
class BarraIconos extends StatelessWidget {
  const BarraIconos(this.botones, {super.key});
  final List<({String icono, String texto, VoidCallback? accion})> botones;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final b in botones)
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              button: true,
              enabled: b.accion != null,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: b.accion,
                child: Opacity(
                  opacity: b.accion == null ? .4 : 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                    child: Column(
                      children: [
                        b.icono.isEmpty ? const Icon(Icons.more_vert, size: 32) : Pixel('iconos/${b.icono}', tamano: 32),
                        const SizedBox(height: 2),
                        FittedBox(fit: BoxFit.scaleDown, child: Text(b.texto, maxLines: 1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
