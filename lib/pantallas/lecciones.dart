import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/repositorio.dart';
import '../entreno/libro.dart';
import '../ui/comunes.dart';
import '../ui/minitablero.dart';
import 'libro.dart';
import '../idioma/idioma.dart';

/// Índice de temas de todos los capítulos, con la frase del libro que presenta cada uno.
class PantallaLecciones extends StatefulWidget {
  const PantallaLecciones({super.key});
  @override
  State<PantallaLecciones> createState() => _PantallaLeccionesState();
}

class _PantallaLeccionesState extends State<PantallaLecciones> {
  late final _repo = Ambito.de(context);
  late final _capitulos = _repo.capitulos();

  void _ver(Concepto k) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), child: Center(child: MiniTablero.de(k, lado: 300))),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Lecciones'))),
    body: FutureBuilder(
      future: _capitulos,
      builder: (context, c) => Pagina(
        hijos: [
          Titulo(tr('Ideas en movimiento')),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final k in Concepto.values) ActionChip(label: Text(tr(k.secuencia.titulo)), onPressed: () => _ver(k))]),
          const SizedBox(height: 16),
          Text(tr('Cada lección abre el libro en su página.')),
          for (final x in c.data ?? const <Capitulo>[]) ...[
            Titulo('${trf('Volumen {0}', [romanos[x.volumen]])}. ${x.nombre}'),
            for (final s in x.secciones)
              if (_repo.breves[s.locationId] case final breve?) Fila(s.topic, sub: breve, valor: trf('Pág. {0}', [s.pageStart]), alPulsar: () => abrirLector(context, edicion: s.editionId, pagina: s.pageStart)),
          ],
        ],
      ),
    ),
  );
}
