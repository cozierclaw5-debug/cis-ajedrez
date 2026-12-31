import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/audio_mes.dart';
import '../entreno/informe.dart';
import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../nieve/voz.dart';
import '../ui/comunes.dart';
import 'libro.dart' show BarraAudio;

/// «El audio de su mes»: Nieve lo cuenta en voz alta en Android, y se lee en cualquier dispositivo.
class PantallaAudioMes extends StatefulWidget {
  const PantallaAudioMes({super.key, required this.informe});
  final InformeMes informe;
  @override
  State<PantallaAudioMes> createState() => _PantallaAudioMesState();
}

class _PantallaAudioMesState extends State<PantallaAudioMes> {
  late final _audio = Ambito.audiolibro(context);
  late final Future<List<String>> _texto = Future.value(Estudio.cargar()).then((e) => narrarMes(widget.informe, e));

  Future<void> _oir(List<String> l) async {
    try {
      if (Voz.actual.hayHabla == null) await Voz.actual.preparar();
      if (Voz.actual.hayHabla != true) throw VozNoDisponible(tr('Falta una voz en español en su teléfono. Instálela en los ajustes de Android, en «Salida de texto a voz», y vuelva a pedírmelo.'));
      await _audio.contar(trf('El audio de {0}', [widget.informe.nombre]), l);
    } on VozNoDisponible catch (e) {
      if (mounted) avisar(context, e.motivo);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trf('El audio de {0}', [widget.informe.nombre]))),
    body: Column(
      children: [
        const BarraAudio(),
        Expanded(
          child: FutureBuilder(
            future: _texto,
            builder: (context, s) {
              final l = s.data;
              if (l == null) return const Center(child: CircularProgressIndicator());
              if (l.isEmpty) return Pagina(hijos: [Text(tr('No hay nada guardado de este mes.'))]);
              return Pagina(
                ancho: 620,
                hijos: [
                  // Unas 150 palabras por minuto, a velocidad normal.
                  Text(trf('Unos {0} minutos. Sale solo de lo que tiene guardado en este dispositivo.', [(l.join(' ').split(' ').length / 150).ceil()])),
                  if (ingles) Text(tr('El audio está en español.')),
                  const SizedBox(height: 10),
                  if (_audio.disponible)
                    FilledButton.icon(onPressed: () => _oir(l), icon: const Icon(Icons.headphones), label: Text(tr('Escuchar')))
                  else
                    Text(tr('Por ahora solo puedo leer en voz alta en Android. Aquí tiene el texto.')),
                  const SizedBox(height: 14),
                  for (final x in l) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(x, style: Theme.of(context).textTheme.bodyLarge)),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
