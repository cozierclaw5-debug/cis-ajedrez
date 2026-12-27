import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/base.dart';
import '../entreno/libro.dart';
import '../ui/comunes.dart';
import 'ejercicio.dart';
import 'libro.dart';
import '../idioma/idioma.dart';

/// Crea una nota o edita [nota]. Devuelve verdadero si se guardó.
Future<bool> editarNota(BuildContext context, {Nota? nota, String? edicion, int? pagina, String? ejercicio}) async {
  final repo = Ambito.de(context);
  final texto = await showDialog<String>(context: context, barrierDismissible: false, builder: (_) => _Editor(inicial: nota?.content ?? '', referencia: _referencia(nota?.page ?? pagina, nota?.exerciseId ?? ejercicio, nota?.editionId ?? edicion)));
  if (texto == null) return false;
  nota == null ? await repo.crearNota(texto, edicion: edicion, pagina: pagina, ejercicio: ejercicio) : await repo.editarNota(nota.noteId, texto);
  if (context.mounted) avisar(context, tr('Nota guardada'));
  return true;
}

String _referencia(int? pagina, String? ejercicio, String? edicion) => switch ((pagina, ejercicio)) {
  (_, final e?) => trf('Ejercicio {0}', [e]),
  (final p?, _) => trf('{0}, página {1}', [nombreEdicion(edicion), p]),
  _ => tr('Sin referencia al libro'),
};

class _Editor extends StatefulWidget {
  const _Editor({required this.inicial, required this.referencia});
  final String inicial, referencia;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final _c = TextEditingController(text: widget.inicial)..addListener(() => setState(() {}));
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Con algo escrito sin guardar, «atrás» no lo borra: hay que pulsar Cancelar o Guardar.
    canPop: _c.text == widget.inicial,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) avisar(context, tr('Pulse Guardar o Cancelar.'));
    },
    child: _dialogo(context),
  );

  Widget _dialogo(BuildContext context) => AlertDialog(
    title: Text(widget.inicial.isEmpty ? tr('Nueva nota') : tr('Editar nota')),
    content: SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.referencia, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          TextField(controller: _c, autofocus: true, minLines: 3, maxLines: 8, decoration: InputDecoration(labelText: tr('Texto de la nota'))),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancelar'))),
      FilledButton(onPressed: _c.text.trim().isEmpty ? null : () => Navigator.pop(context, _c.text), child: Text(tr('Guardar'))),
    ],
  );
}

class PantallaNotas extends StatefulWidget {
  const PantallaNotas({super.key});
  @override
  State<PantallaNotas> createState() => _PantallaNotasState();
}

class _PantallaNotasState extends State<PantallaNotas> {
  late final _repo = Ambito.de(context);
  late final _notas = _repo.notas();
  var _busca = '', _filtro = 'Todas';

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _notas,
    builder: (context, s) {
      final todas = s.data;
      if (todas == null) return const SizedBox.expand();
      if (todas.isEmpty) {
        return Vacio(
          titulo: tr('Aún no hay notas'),
          texto: tr('Escriba aquí sus ideas, o añádalas desde una página del libro o un ejercicio.'),
          accion: FilledButton(onPressed: () => editarNota(context), child: Text(tr('Escribir nota'))),
        );
      }
      final b = _busca.trim().toLowerCase();
      final ver = todas.where(
        (n) =>
            (_filtro == 'Todas' || (_filtro == 'Libro' ? n.page != null : n.exerciseId != null)) &&
            '${n.content} ${_referencia(n.page, n.exerciseId, n.editionId)}'.toLowerCase().contains(b),
      );
      return Pagina(
        hijos: [
          TextField(onChanged: (v) => setState(() => _busca = v), decoration: InputDecoration(labelText: tr('Buscar en las notas'), prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [for (final f in ['Todas', 'Libro', 'Ejercicios']) ChoiceChip(label: Text(tr(f)), selected: _filtro == f, onSelected: (_) => setState(() => _filtro = f))],
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: FilledButton.icon(onPressed: () => editarNota(context), icon: const Icon(Icons.add), label: Text(tr('Escribir nota')))),
          if (ver.isEmpty) Padding(padding: EdgeInsets.only(top: 24), child: Text(tr('Ninguna nota coincide con la búsqueda.'))),
          for (final n in ver) _nota(context, n),
        ],
      );
    },
  );

  Widget _nota(BuildContext context, Nota n) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.dividerTheme.color!))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.content),
                const SizedBox(height: 4),
                if (n.page != null || n.exerciseId != null)
                  InkWell(
                    onTap: () async {
                      if (n.exerciseId case final id?) {
                        final e = await _repo.ejercicio(id);
                        if (e != null && context.mounted) await abrirEjercicio(context, e);
                      } else {
                        await abrirLector(context, pagina: n.page, edicion: n.editionId);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(_referencia(n.page, n.exerciseId, n.editionId), style: t.textTheme.bodySmall!.copyWith(color: t.colorScheme.tertiary, fontWeight: FontWeight.w600)),
                    ),
                  ),
                Text(fecha(n.updatedAt), style: t.textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(tooltip: tr('Editar nota'), onPressed: () => editarNota(context, nota: n), icon: const Icon(Icons.edit_outlined)),
          IconButton(
            tooltip: tr('Eliminar nota'),
            onPressed: () async {
              if (await confirmar(context, titulo: tr('¿Eliminar esta nota?'), texto: tr('No se puede deshacer.'), si: tr('Eliminar'))) await _repo.borrarNota(n.noteId);
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
