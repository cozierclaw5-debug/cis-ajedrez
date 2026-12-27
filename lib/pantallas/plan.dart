import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/calendario.dart';
import '../entreno/plan.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../idioma/idioma.dart';

/// La semana: se arrastran los días, se cambian los minutos y se marcan los descansos.
class PantallaPlan extends StatelessWidget {
  const PantallaPlan({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = Ambito.prefs(context);
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        final plan = PlanSemana.leer(prefs.leer('plan')) ?? PlanSemana.inicial(), t = Theme.of(context);
        void guardar(PlanSemana p) => prefs.poner('plan', p.aJson());
        return Scaffold(
          appBar: AppBar(title: Text(tr('Mi plan'))),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ReorderableListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  buildDefaultDragHandles: false,
                  onReorderItem: (de, a) => guardar(plan.mover(de, a)),
                  header: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (plan.perfil case final p?) Text(trf('Perfil orientativo: {0}', [tr(p.texto).toLowerCase()]), style: t.textTheme.titleMedium),
                        Text(trf('Arrastre un día para llevarlo a otro. Cada día de práctica guarda unos minutos para {0}, su punto por reforzar.', [tr(plan.debil.texto).toLowerCase()])),
                      ],
                    ),
                  ),
                  footer: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(onPressed: () => _recordar(context, plan), icon: const Icon(Icons.event_available), label: Text(tr('Recordármelo en mi calendario'))),
                        const SizedBox(height: 8),
                        OutlinedButton(onPressed: () => Puertas.bienvenida(context), child: Text(tr('Repetir las preguntas'))),
                      ],
                    ),
                  ),
                  children: [for (final (i, d) in plan.dias.indexed) Padding(key: ValueKey('$i${d.area.name}'), padding: const EdgeInsets.only(bottom: 12), child: _dia(context, plan, i, d, guardar))],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _recordar(BuildContext context, PlanSemana plan) async {
    final hora = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 18, minute: 0), helpText: tr('¿A qué hora entrena?'));
    if (hora == null || !context.mounted) return;
    try {
      final destino = await FilePicker.saveFile(fileName: 'mi-semana-de-ajedrez.ics', bytes: utf8.encode(calendarioIcs(plan, desde: Ambito.de(context).ahora(), hora: hora.hour, minuto: hora.minute)), mimeType: 'text/calendar');
      if (destino != null && context.mounted) avisar(context, tr('Guardado. Abra el archivo para añadirlo a su calendario.'));
    } catch (e) {
      if (context.mounted) avisar(context, trf('No se pudo guardar el calendario. ({0})', [e]));
    }
  }

  Widget _dia(BuildContext context, PlanSemana plan, int i, DiaPlan d, void Function(PlanSemana) guardar) {
    final t = Theme.of(context), nombre = tr(diasSemana[i]);
    return Tarjeta(
      relleno: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${nombre[0].toUpperCase()}${nombre.substring(1)}', style: t.textTheme.titleMedium),
                    Text(d.descanso ? tr('Descanso') : [for (final (a, m) in plan.reparto(i)) '${tr(a.texto)}, $m min'].join(' · '), style: t.textTheme.bodySmall),
                  ],
                ),
              ),
              ReorderableDragStartListener(
                index: i,
                child: Tooltip(message: trf('Arrastrar el {0}', [nombre]), child: const SizedBox(width: 48, height: 48, child: Icon(Icons.drag_handle))),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!d.descanso) ...[
                IconButton(tooltip: trf('Menos minutos el {0}', [nombre]), onPressed: d.minutos > DiaPlan.minimo ? () => guardar(plan.cambiar(i, d.con(minutos: d.minutos - DiaPlan.paso))) : null, icon: const Icon(Icons.remove)),
                Text('${d.minutos} min', style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(tooltip: trf('Más minutos el {0}', [nombre]), onPressed: d.minutos < DiaPlan.maximo ? () => guardar(plan.cambiar(i, d.con(minutos: d.minutos + DiaPlan.paso))) : null, icon: const Icon(Icons.add)),
                const SizedBox(width: 8),
              ],
              FilterChip(label: Text(tr('Descanso')), selected: d.descanso, onSelected: (v) => guardar(plan.cambiar(i, d.con(descanso: v)))),
            ],
          ),
        ],
      ),
    );
  }
}
