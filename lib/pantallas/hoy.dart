import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/entreno.dart';
import '../entreno/libro.dart';
import '../entreno/plan.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/efectos.dart';
import '../ui/pixel.dart';
import 'inicio.dart';
import '../idioma/idioma.dart';

/// Lo que toca hoy, con un solo botón para empezar.
class TarjetaHoy extends StatelessWidget {
  const TarjetaHoy(this.e, {super.key});
  final Entreno e;
  @override
  Widget build(BuildContext context) {
    final t = e.pendiente;
    return Tarjeta(
      relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Fila(t == null ? e.saludo : trf('Lo de hoy: {0}', [t.titulo]), sub: t?.detalle, alPulsar: () => t == null ? Puertas.entrenarConNieve(context) : Puertas.tarea(context, t)),
    );
  }
}

/// Las tareas del día, con las hechas marcadas.
class ListaHoy extends StatelessWidget {
  const ListaHoy(this.e, {super.key});
  final Entreno e;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (e.pendiente == null) Text(e.saludo),
      for (final t in e.tareas)
        Fila(
          t.titulo,
          sub: t.hecha ? trf('Hecho. {0}', [t.detalle]) : t.detalle,
          valor: t.minutos == 0 ? null : '${t.minutos} min',
          icono: t.hecha ? Icons.check_circle : Icons.radio_button_unchecked,
          alPulsar: t.hecha ? null : () => Puertas.tarea(context, t),
        ),
    ],
  );
}

/// Si queda algo de hoy y se elige otra cosa, propone lo de hoy. Una sola vez al día y sin insistir.
/// Verdadero si se sigue con lo elegido.
Future<bool> primeroLoDeHoy(BuildContext context, {Area? area}) async {
  final p = Ambito.prefs(context);
  if (PlanSemana.leer(p.leer('plan')) == null) return true; // Sin plan propio no se propone nada.
  final e = await Entreno.leer(Ambito.de(context), p);
  final t = e.pendiente, clave = e.hoy.toIso8601String();
  if (!context.mounted) return false;
  // Lo elegido ya es parte de hoy, o ya se preguntó.
  if (t == null || p.leer('hoy.propuesto') == clave || area != null && e.tareas.any((x) => !x.hecha && x.area == area)) return true;
  await p.poner('hoy.propuesto', clave);
  if (!context.mounted) return false;
  final hoy = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      scrollable: true,
      icon: const Nieve('disponible', tamano: 88),
      title: Text(tr('Primero, lo de hoy')),
      content: Text(t.area == null ? e.saludo : '${e.saludo}\n${t.detalle}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Seguir con lo que elegí'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Hacer lo de hoy'))),
      ],
    ),
  );
  if (hoy == true && context.mounted) await Puertas.tarea(context, t);
  return hoy == false;
}

/// Nieve saluda, propone lo de hoy y ofrece las cuatro prácticas.
class PantallaConNieve extends StatelessWidget {
  const PantallaConNieve({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Entrenar con Nieve'))),
    body: FondoPixel(
      child: ConEntreno(
        construir: (context, e) {
          final t = Theme.of(context), nombre = Ambito.prefs(context).nombre, tarea = e.pendiente;
          final escala = MediaQuery.textScalerOf(context).scale(10) / 10;
          return Pagina(
            ancho: 620,
            centrada: true,
            hijos: [
              Tarjeta(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Nieve('hablando', tamano: escala > 1.3 ? 64 : 96),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [Text(nombre.isEmpty ? tr('Hola') : trf('Hola, {0}', [nombre]), style: t.textTheme.titleLarge), const SizedBox(height: 4), Text(e.saludo, style: t.textTheme.bodyLarge)],
                          ),
                        ),
                      ],
                    ),
                    if (tarea != null) ...[
                      const SizedBox(height: 14),
                      FilledButton(onPressed: () => Puertas.tarea(context, tarea), child: Text(trf('Empezar: {0}', [tarea.titulo.toLowerCase()]))),
                      const SizedBox(height: 6),
                      ListaHoy(e),
                    ] else if (e.tareas.isNotEmpty && e.dias.containsKey(e.hoy)) ...[
                      const SizedBox(height: 14),
                      PintarDia(hoy: e.hoy, hechos: e.dias.keys.toList()),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, c) {
                  final ancho = escala > 1.3 || c.maxWidth < 300 ? c.maxWidth : (c.maxWidth - 14) / 2;
                  return Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final (texto, sub, dibujo, abrir) in [
                        ('Colores de casillas', 'Clara u oscura, sin mirar', 'iconos/entrenar', Puertas.colores),
                        ('Teoremas matemáticos', 'Cuadrado, caballo, rey y oposición', 'rango/oro_k', Puertas.teoremas),
                        ('A ciegas', 'Siga la partida de memoria', 'nieve/sprite', Puertas.jugarACiegas),
                        ('Partida', 'Juegue contra Nieve', 'piezas/wn', Puertas.jugarPartida),
                      ])
                        SizedBox(
                          width: ancho,
                          child: Tarjeta(
                            alPulsar: () => abrir(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Pixel(dibujo, tamano: 44), const SizedBox(height: 8), Text(tr(texto), style: t.textTheme.titleMedium), Text(tr(sub), style: t.textTheme.bodySmall)],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    ),
  );
}
