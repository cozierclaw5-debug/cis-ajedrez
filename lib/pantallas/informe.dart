import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/camino.dart';
import '../entreno/derrotas.dart';
import '../entreno/informe.dart';
import '../entreno/libro.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import 'audio_mes.dart';
import 'camino.dart';
import 'cuenta.dart';
import 'derrotas.dart';
import 'ejercicio.dart';
import 'inicio.dart';
import '../idioma/idioma.dart';

/// El informe mensual de Nieve: lo hecho, lo que se repitió y cómo corregirlo.
class PantallaInforme extends StatefulWidget {
  const PantallaInforme({super.key, this.mes});

  /// Nulo abre el informe pendiente o, si no hay, el del mes en curso.
  final DateTime? mes;
  @override
  State<PantallaInforme> createState() => _PantallaInformeState();
}

class _PantallaInformeState extends State<PantallaInforme> {
  late final _prefs = Ambito.prefs(context);
  late final _partidas = Ambito.de(context).partidas();
  late DateTime? _mes = widget.mes;

  /// El primer informe abierto quita el aviso de Inicio, después de dibujar.
  void _visto(DateTime? pendiente) {
    if (pendiente == null || _mes != pendiente) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefs.poner('informe.visto', InformeMes.clave(pendiente)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Informe del mes'))),
    body: ConEntreno(
      construir: (context, e) => StreamBuilder(
        stream: _partidas,
        builder: (context, s) {
          if (!s.hasData) return const SizedBox();
          final t = Theme.of(context), pendiente = InformeMes.pendiente(e, _prefs.leer('informe.visto'));
          final mes = _mes ??= pendiente ?? DateTime(e.hoy.year, e.hoy.month);
          _visto(pendiente);
          final i = InformeMes(e, s.data!, mes);
          final horas = i.tiempo.inHours, minutos = i.tiempo.inMinutes % 60;
          return Pagina(
            hijos: [
              Row(
                children: [
                  IconButton(tooltip: tr('Mes anterior'), onPressed: () => setState(() => _mes = DateTime(mes.year, mes.month - 1)), icon: const Icon(Icons.chevron_left)),
                  Expanded(child: Text('${i.nombre[0].toUpperCase()}${i.nombre.substring(1)}', textAlign: TextAlign.center, style: t.textTheme.titleLarge)),
                  IconButton(tooltip: tr('Mes siguiente'), onPressed: i.terminado ? () => setState(() => _mes = DateTime(mes.year, mes.month + 1)) : null, icon: const Icon(Icons.chevron_right)),
                ],
              ),
              const SizedBox(height: 10),
              Tarjeta(
                child: Row(
                  children: [
                    const Nieve('hablando', tamano: 64),
                    const SizedBox(width: 14),
                    Expanded(child: Text(i.resumen, style: t.textTheme.bodyLarge)),
                  ],
                ),
              ),
              if (!i.vacio) ...[
                const SizedBox(height: 10),
                FilaPlan(tr('El audio de su mes'), oro: true, sub: tr('Nieve se lo cuenta, para escuchar sin mirar la pantalla'), icono: Icons.headphones, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaAudioMes(informe: i)))),
                Titulo(tr('Lo que hizo')),
                Fila(tr('Tiempo'), valor: horas == 0 ? '$minutos min' : '$horas h $minutos min'),
                Fila(tr('Ejercicios del libro'), valor: '${i.ejercicios}'),
                if (i.partidas.isNotEmpty) Fila(tr('Partidas'), sub: tr('Ganadas, tablas y perdidas'), valor: trf('{0}, {1} y {2}', [i.victorias, i.tablas, i.derrotas])),
                Titulo(tr('Errores que se repitieron')),
                if (i.sinRevisar > 0) ...[
                  Text(i.sinRevisar == 1 ? tr('Hay 1 derrota de este mes sin revisar.') : trf('Hay {0} derrotas de este mes sin revisar.', [i.sinRevisar])),
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () => Puertas.derrotas(context), child: Text(tr('Buscar mis errores')))),
                  const SizedBox(height: 8),
                ],
                if (i.repetidos.isEmpty && i.temas.isEmpty && i.sinRevisar == 0) Text(tr('No se repitió ningún error. Buen trabajo.')),
                for (final x in i.repetidos)
                  _error(
                    trf('{0}: {1} veces', [tr(x.key.texto), x.value.length]),
                    tr(x.key.consejo),
                    [
                      FilledButton(onPressed: () => practicarDerrotas(context, x.value), child: Text(x.value.length > 5 ? trf('Practicar {0}', ['5']) : trf('Practicar los {0}', [x.value.length]))),
                      OutlinedButton(onPressed: () => _leccion(x.key), child: Text(tr('Ver la lección'))),
                    ],
                  ),
                for (final l in i.temas)
                  _error(
                    trf('{0}: {1} ejercicios fallados', [l.first.nombreBloque, l.length]),
                    tr('Repita solo los que falló. Si vuelve a dudar, relea antes su página del libro.'),
                    [FilledButton(onPressed: () => abrirSerie(context, l.take(10).toList(), titulo: l.first.nombreBloque), child: Text(tr('Repetirlos')))],
                  ),
                if (i.errores.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(tr('Solo cuentan los errores de partidas perdidas que Stockfish confirmó.'), style: t.textTheme.bodySmall),
                ],
              ],
            ],
          );
        },
      ),
    ),
  );

  Widget _error(String titulo, String consejo, List<Widget> botones) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(consejo),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: botones),
        ],
      ),
    ),
  );

  Future<void> _leccion(TipoError t) => t.parada == null
      ? Puertas.teoremas(context)
      : Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaParada(camino.firstWhere((p) => p.id == t.parada))));
}
