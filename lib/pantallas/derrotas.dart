import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/repaso.dart';
import '../app.dart';
import '../datos/base.dart';
import '../entreno/derrotas.dart';
import '../entreno/entreno.dart' show Entreno, repasos;
import '../entreno/libro.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import 'analizar.dart';
import 'ejercicio.dart';
import 'inicio.dart';
import 'partidas.dart' show nombreVisible;
import 'repaso.dart';

/// Practica seguidos los errores dados o, sin ellos, los de hoy. Se guarda cada uno al terminarlo.
Future<void> practicarDerrotas(BuildContext context, [List<Fallo>? lista]) async {
  final nav = Navigator.of(context), repo = Ambito.de(context), prefs = Ambito.prefs(context);
  final l = (lista ?? Derrotas.leer(prefs).para(repo.ahora())).take(5).toList();
  for (final (i, f) in l.indexed) {
    final inicio = repo.ahora();
    final limpio = await nav.push(
      MaterialPageRoute<bool>(
        builder: (_) => PantallaPracticar(f.momento, titulo: l.length == 1 ? tr('Su error') : trf('Sus errores: {0} de {1}', [i + 1, l.length]), nota: trf('{0}. Contra {1}, {2}.', [f.tipo.texto, nombreVisible(f.rival), fecha(f.fecha)])),
      ),
    );
    if (limpio == null) return;
    await Derrotas.leer(prefs).practicado(f.id, limpio, repo.ahora()).guardar(prefs);
    await repo.guardarPractica('derrotas', inicio: inicio, tiempo: repo.ahora().difference(inicio), detalle: limpio ? 'Resuelto a la primera' : 'Para repetir');
  }
}

/// Los errores de las partidas perdidas, convertidos en ejercicios.
class PantallaDerrotas extends StatefulWidget {
  const PantallaDerrotas({super.key});
  @override
  State<PantallaDerrotas> createState() => _PantallaDerrotasState();
}

class _PantallaDerrotasState extends State<PantallaDerrotas> {
  /// Partidas por tanda: unos minutos de motor en un teléfono.
  static const _tanda = 5;
  late final _repo = Ambito.de(context);
  late final _prefs = Ambito.prefs(context);
  late final _motor = Ambito.motor(context);
  late final _partidas = _repo.partidas();
  String? _aviso, _progreso;
  double? _avance;

  Future<void> _buscar(List<PartidaGuardada> l) async {
    final porJugada = tiempoRepaso(context);
    var hallados = 0;
    setState(() {
      _aviso = null;
      _avance = 0;
    });
    String aviso;
    try {
      for (final (i, g) in l.indexed) {
        setState(() => _progreso = trf('Partida {0} de {1}: {2} contra {3}', [i + 1, l.length, nombreVisible(g.white), nombreVisible(g.black)]));
        final f = await buscarFallos(
          _motor,
          g,
          hoy: _repo.ahora(),
          porJugada: porJugada,
          sigue: () => mounted && _avance != null,
          alAvanzar: (x) {
            if (mounted && _avance != null) setState(() => _avance = (i + x) / l.length);
          },
        );
        await Derrotas.leer(_prefs).con(g.gameId, f).guardar(_prefs);
        hallados += f.length;
        if (!mounted) return;
        if (_avance == null) throw const RepasoCancelado();
      }
      aviso = switch (hallados) {
        0 => tr('Stockfish no encontró errores claros en esas partidas.'),
        1 => tr('Se añadió 1 ejercicio.'),
        final n => trf('Se añadieron {0} ejercicios.', [n]),
      };
    } on RepasoCancelado {
      aviso = tr('Búsqueda detenida. Lo encontrado queda guardado.');
    } on MotorNoDisponible catch (e) {
      aviso = e.motivo;
    }
    if (!mounted) return;
    setState(() {
      _avance = null;
      _aviso = aviso;
    });
  }

  void _detener() {
    _avance = null;
    _motor.cancelarRepaso();
  }

  @override
  void dispose() {
    if (_avance != null) _detener();
    super.dispose();
  }

  /// Los ejercicios fallados, con el día en que vuelve cada uno.
  List<Widget> _ejercicios(BuildContext context, Entreno e) {
    final hoy = e.paraRepasar;
    final despues = repasos(e.intentos).entries.where((x) => x.value.isAfter(e.hoy) && e.porId.containsKey(x.key)).toList()..sort((a, b) => a.value.compareTo(b.value));
    return [
      Titulo(tr('De los ejercicios')),
      if (hoy.isEmpty && despues.isEmpty) Text(tr('Cuando falle un ejercicio, quedará anotado aquí.')),
      if (hoy.isNotEmpty) ...[
        FilledButton(onPressed: () => abrirSerie(context, hoy.take(5).toList(), titulo: tr('Repaso')), child: Text(hoy.length == 1 ? tr('Repetir 1 ejercicio') : trf(hoy.length > 5 ? 'Repetir 5 de {0} ejercicios' : 'Repetir {0} ejercicios', [hoy.length]))),
        for (final x in hoy.take(20)) Fila(x.nombre, sub: x.lugar, valor: tr('Hoy'), alPulsar: () => abrirEjercicio(context, x)),
      ],
      for (final x in despues.take(10)) Fila(e.porId[x.key]!.nombre, sub: '${e.porId[x.key]!.lugar} ${trf('Vuelve el {0} de {1}.', [x.value.day, tr(meses[x.value.month - 1])])}', alPulsar: () => abrirEjercicio(context, e.porId[x.key]!)),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Cuaderno de errores'))),
    body: ConEntreno(
      construir: (context, e) => StreamBuilder(
        stream: _partidas,
        builder: (context, s) {
          if (!s.hasData) return const SizedBox();
          final t = Theme.of(context), d = e.derrotas;
          final hoy = d.para(e.hoy), faltan = d.sinRevisar(s.data!), perdidas = s.data!.where(esDerrota).length;
          final corregidos = d.fallos.where((f) => f.corregido).length;
          return Pagina(
            hijos: [
              Text(tr('Aquí vuelven sus errores, de las partidas y de los ejercicios, cada vez más espaciados hasta que ya no los repita.'), style: t.textTheme.bodyLarge),
              const SizedBox(height: 14),
              ..._ejercicios(context, e),
              Titulo(tr('De sus partidas perdidas')),
              Text(tr('Nieve busca en las partidas que perdió los momentos que más le costaron. Usted vuelve a esa posición y encuentra algo mejor.'), style: t.textTheme.bodyMedium),
              const SizedBox(height: 14),
              if (hoy.isNotEmpty) ...[
                FilledButton(onPressed: () => practicarDerrotas(context, hoy), child: Text(hoy.length == 1 ? tr('Practicar 1 error') : trf(hoy.length > 5 ? 'Practicar 5 de {0} errores' : 'Practicar {0} errores', [hoy.length]))),
                const SizedBox(height: 14),
              ],
              if (perdidas == 0) ...[
                Text(tr('Todavía no hay partidas perdidas. Juegue con Nieve o traiga sus partidas de Chess.com.')),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () => Puertas.partidas(context), child: Text(tr('Ir a mis partidas')))),
              ] else if (_avance != null || faltan.isNotEmpty || _aviso != null)
                Tarjeta(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_avance case final a?) ...[
                        Text(_progreso ?? '', style: t.textTheme.titleMedium),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(value: a, minHeight: 8, semanticsLabel: tr('Buscando errores')),
                        const SizedBox(height: 10),
                        Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () => setState(_detener), child: Text(tr('Detener')))),
                      ] else ...[
                        if (_aviso case final a?) Semantics(liveRegion: true, child: Text(a)),
                        if (faltan.isNotEmpty) ...[
                          Text(faltan.length == 1 ? tr('Queda 1 derrota por revisar.') : trf('Quedan {0} derrotas por revisar.', [faltan.length])),
                          const SizedBox(height: 10),
                          OutlinedButton(onPressed: () => _buscar(faltan.take(_tanda).toList()), child: Text(faltan.length == 1 ? tr('Buscar mis errores') : faltan.length > _tanda ? trf('Buscar en las {0} más recientes', [_tanda]) : trf('Buscar en las {0}', [faltan.length]))),
                        ],
                      ],
                    ],
                  ),
                ),
              if (d.fallos.isNotEmpty) ...[
                Titulo(trf('Sus errores: {0}', [d.fallos.length])),
                if (corregidos > 0) Text(trf(corregidos == 1 ? '{0} ya corregido: cuatro aciertos seguidos sin ayuda.' : '{0} ya corregidos: cuatro aciertos seguidos sin ayuda.', [corregidos]), style: t.textTheme.bodySmall),
                for (final f in [...d.fallos]..sort((a, b) => b.fecha.compareTo(a.fecha)))
                  Fila(
                    '${f.momento.texto}  ${f.tipo.texto}',
                    sub: '${trf('Contra {0}, {1}.', [nombreVisible(f.rival), fecha(f.fecha)])}${!f.corregido && f.toca.isAfter(e.hoy) ? ' ${trf('Vuelve el {0} de {1}.', [f.toca.day, tr(meses[f.toca.month - 1])])}' : ''}',
                    valor: f.corregido
                        ? tr('Corregido')
                        : f.toca.isAfter(e.hoy)
                        ? null
                        : tr('Hoy'),
                    alPulsar: () => practicarDerrotas(context, [f]),
                  ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
