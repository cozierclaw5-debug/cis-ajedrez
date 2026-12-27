import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../app.dart';
import '../datos/base.dart';
import '../entreno/reloj.dart';
import '../entreno/derrotas.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';

/// Entrenador de reloj: dónde se movió deprisa o se pensó de más, y práctica de «¿pensar o mover?».
class PantallaReloj extends StatefulWidget {
  const PantallaReloj({super.key});
  @override
  State<PantallaReloj> createState() => _PantallaRelojState();
}

class _PantallaRelojState extends State<PantallaReloj> {
  late final _repo = Ambito.de(context);
  late final _partidas = _repo.partidas().first.then((l) => l.where((g) => ladoDe(g) != null && relojDe(g).isNotEmpty).take(3).toList());
  List<Momentos>? _momentos;
  double? _avance;
  String? _error;
  var _i = -1, _aciertos = 0;
  Pide? _respuesta;

  Future<void> _revisar(List<PartidaGuardada> l) async {
    setState(() {
      _avance = 0;
      _error = null;
    });
    try {
      final r = await revisarReloj(Ambito.motor(context), l, sigue: () => mounted, alAvanzar: (x) => mounted ? setState(() => _avance = x) : null);
      if (mounted) setState(() => _momentos = r);
    } catch (e) {
      if (mounted) setState(() => _error = trf('No se pudo revisar con el motor. ({0})', [e]));
    } finally {
      if (mounted) setState(() => _avance = null);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Entrenador de reloj'))),
    body: FutureBuilder(
      future: _partidas,
      builder: (context, c) {
        if (!c.hasData) return const Center(child: CircularProgressIndicator());
        return Pagina(ancho: 620, hijos: _i >= 0 ? _practica(context) : _informe(context, c.data!));
      },
    ),
  );

  List<Widget> _informe(BuildContext context, List<PartidaGuardada> l) {
    final t = Theme.of(context);
    if (l.isEmpty) return [Text(tr('Todavía no hay partidas con reloj. Juegue con Nieve con un ritmo, o traiga sus partidas de Chess.com.'), style: t.textTheme.titleMedium)];
    final m = _momentos;
    return [
      Text(trf('Mira sus {0}, ya terminadas.', [l.length == 1 ? tr('última partida con reloj') : trf('{0} últimas partidas con reloj', [l.length])]), style: t.textTheme.bodyLarge),
      const SizedBox(height: 12),
      if (_avance case final a?) ...[LinearProgressIndicator(value: a), const SizedBox(height: 8), Text(tr('Revisando con el motor…'))],
      if (_error != null) Text(_error!),
      if (m == null && _avance == null) FilledButton(onPressed: () => _revisar(l), child: Text(tr('Revisar mi reloj'))),
      if (m != null) ...[
        Fila(tr('Solo había una buena y movió deprisa'), valor: trf('{0} de {1}', [m.where((x) => x.deprisa).length, m.where((x) => x.pide == Pide.pensar).length])),
        Fila(tr('Daba casi igual y pensó de más'), valor: trf('{0} de {1}', [m.where((x) => x.demasiado).length, m.where((x) => x.pide == Pide.mover).length])),
        const SizedBox(height: 16),
        if (m.isEmpty) Text(tr('No hay bastantes jugadas para practicar. Juegue una partida más larga.')) else FilledButton(onPressed: () => setState(() => _i = 0), child: Text(tr('Practicar: ¿pensar o mover?'))),
      ],
    ];
  }

  /// Primero las jugadas en las que falló el reloj.
  late final List<Momentos> _lista = ([..._momentos!]..sort((a, b) => ((b.deprisa || b.demasiado) ? 1 : 0) - ((a.deprisa || a.demasiado) ? 1 : 0))).take(10).toList()..shuffle();

  List<Widget> _practica(BuildContext context) {
    final t = Theme.of(context);
    if (_i >= _lista.length) {
      return [
        Text(trf('Acertó {0} de {1}.', [_aciertos, _lista.length]), style: t.textTheme.headlineMedium),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Terminar'))),
      ];
    }
    final m = _lista[_i], r = _respuesta;
    String s(int ms) => '${(ms / 1000).round()} s';
    return [
      Text(trf('{0} de {1}. Juegan {2}. ¿Hay que pensar, o se puede mover ya?', [_i + 1, _lista.length, tr(m.posicion.turn.name == 'white' ? 'blancas' : 'negras')]), style: t.textTheme.titleMedium),
      const SizedBox(height: 12),
      Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Tablero(posicion: m.posicion, ultima: m.previa))),
      const SizedBox(height: 12),
      if (r == null)
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (p, texto) in [(Pide.pensar, tr('Pensar')), (Pide.mover, tr('Mover'))])
              FilledButton(
                onPressed: () => setState(() {
                  _respuesta = p;
                  if (p == m.pide) _aciertos++;
                }),
                child: Text(texto),
              ),
          ],
        )
      else ...[
        Semantics(liveRegion: true, child: Text('${tr(r == m.pide ? 'Bien.' : 'No.')} ${tr(m.pide == Pide.pensar ? 'Aquí solo había una jugada buena.' : 'Aquí había poco que decidir.')} ${trf('En la partida tardó {0}; lo habitual suyo era {1}.', [s(m.gastado), s(m.normal)])}', style: t.textTheme.bodyLarge)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => setState(() {
            _i++;
            _respuesta = null;
          }),
          child: Text(tr('Siguiente')),
        ),
      ],
    ];
  }
}
