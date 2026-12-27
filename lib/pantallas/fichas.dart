import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/base.dart';
import '../entreno/fichas.dart';
import '../entreno/libro.dart';
import '../ui/comunes.dart';
import '../idioma/idioma.dart';

/// Elegir un capítulo y guardar una hoja para imprimir.
class PantallaFichas extends StatefulWidget {
  const PantallaFichas({super.key});
  @override
  State<PantallaFichas> createState() => _PantallaFichasState();
}

class _PantallaFichasState extends State<PantallaFichas> {
  static const _cuantos = 12;
  late final _repo = Ambito.de(context);
  late final _datos = () async {
    final ejercicios = paraFicha(await _repo.ejercicios().first);
    return [
      for (final c in await _repo.capitulos())
        if ([for (final e in ejercicios) if (e.capitulo == c.clave) e] case final l when l.isNotEmpty) (c, l),
    ];
  }();
  String? _haciendo;

  Future<void> _hacer(String clave, String titulo, List<Ejercicio> todos) async {
    if (_haciendo != null) return;
    setState(() => _haciendo = clave);
    try {
      // Cada vez salen otros.
      final l = ([...todos]..shuffle(Random())).take(_cuantos).toList()..sort((a, b) => a.number - b.number);
      final destino = await FilePicker.saveFile(fileName: 'ficha-$clave.pdf', bytes: await hacerFicha(titulo, l), mimeType: 'application/pdf');
      if (destino != null && mounted) avisar(context, tr('Ficha guardada. Ábrala para imprimirla.'));
    } catch (e) {
      if (mounted) avisar(context, trf('No se pudo crear la ficha. ({0})', [e]));
    } finally {
      if (mounted) setState(() => _haciendo = null);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Fichas para imprimir'))),
    body: FutureBuilder(
      future: _datos,
      builder: (context, s) {
        final l = s.data;
        if (l == null) return const Center(child: CircularProgressIndicator());
        return Pagina(
          hijos: [
            Text(tr('Elija un capítulo. Se guarda un PDF con hasta 12 diagramas y sus soluciones en hoja aparte. Es gratis y puede copiarlo para su clase.')),
            const SizedBox(height: 10),
            for (final (c, ejercicios) in l)
              Fila(c.nombre, sub: trf('Volumen {0}', [romanos[c.volumen]]), valor: _haciendo == c.clave ? tr('Creando…') : null, alPulsar: () => _hacer(c.clave, c.nombre, ejercicios)),
          ],
        );
      },
    ),
  );
}
