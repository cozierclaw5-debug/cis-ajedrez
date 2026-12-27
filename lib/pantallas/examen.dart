import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/base.dart';
import '../entreno/examen.dart';
import '../entreno/libro.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';

/// El examen del mes. No dice si cada respuesta está bien hasta el final, y no tiene pistas.
class PantallaExamen extends StatefulWidget {
  const PantallaExamen({super.key, required this.ejercicios, required this.intentos});
  final List<Ejercicio> ejercicios;
  final List<Intento> intentos;

  @override
  State<PantallaExamen> createState() => _PantallaExamenState();
}

class _PantallaExamenState extends State<PantallaExamen> {
  late final _prefs = Ambito.prefs(context);
  late final _porId = {for (final e in widget.ejercicios) e.exerciseId: e};
  late final _mes = Examen.mes(Ambito.de(context).ahora());
  Examen? _examen;
  final _reloj = Stopwatch();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _examen ??= Examen.leer(_prefs)[_mes];
    // Uno empezado sigue donde se dejó.
    if (_examen case final x? when !x.terminado) _reloj.start();
  }

  Future<void> _empezar() async {
    final ids = Examen.elegir(widget.ejercicios, widget.intentos, Examen.leer(_prefs), Random());
    if (ids.length < 20) return avisar(context, tr('No quedan bastantes posiciones nuevas para un examen.'));
    final x = Examen(ids);
    await x.guardar(_prefs, _mes);
    if (!mounted) return;
    setState(() => _examen = x);
    _reloj
      ..reset()
      ..start();
  }

  Future<void> _responder(NormalMove? m) async {
    final x = _examen!, e = _porId[x.ids[x.aciertos.length]];
    final sigue = x.responder(e != null && m != null && Examen.acierta(e, m), min(_reloj.elapsed.inSeconds, 600));
    setState(() => _examen = sigue);
    _reloj.reset();
    if (sigue.terminado) _reloj.stop();
    await sigue.guardar(_prefs, _mes);
  }

  /// Si la jugada corona, se pregunta la pieza.
  Future<void> _mover(List<NormalMove> op) async {
    if (op.length == 1) return _responder(op.single);
    const nombres = {Role.queen: 'Dama', Role.rook: 'Torre', Role.bishop: 'Alfil', Role.knight: 'Caballo'};
    final m = await showDialog<NormalMove>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(tr('¿En qué pieza corona?')),
        children: [for (final m in op) SimpleDialogOption(onPressed: () => Navigator.pop(c, m), child: Text(tr(nombres[m.promotion] ?? 'Dama')))],
      ),
    );
    if (m != null && mounted) await _responder(m);
  }

  String _resultado(Examen x) => trf('{0} de {1} en {2} minutos', [x.bien, x.ids.length, (x.segundos / 60).ceil()]);

  List<Widget> _final(BuildContext context, Examen x) {
    final t = Theme.of(context);
    final antes = (Examen.leer(_prefs).entries.where((e) => e.key.compareTo(_mes) < 0 && e.value.terminado).toList()..sort((a, b) => a.key.compareTo(b.key))).lastOrNull?.value;
    return [
      Text(_resultado(x), style: t.textTheme.headlineMedium),
      const SizedBox(height: 12),
      Text(
        antes == null
            ? tr('Es su primer examen. El mes que viene verá la comparación.')
            : trf('El anterior fue {0}. {1}', [_resultado(antes), x.bien > antes.bien ? tr('Ha mejorado.') : x.bien < antes.bien ? tr('Esta vez salió peor: un mal día también cuenta.') : tr('Se mantiene.')]),
        style: t.textTheme.bodyLarge,
      ),
      const SizedBox(height: 16),
      for (final MapEntry(key: n, value: _) in mezclaExamen.entries)
        Fila(trf('Mate en {0}', [n]), valor: trf('{0} de {1}', [
          [for (final (i, id) in x.ids.indexed) if (_porId[id]?.mateIn == n && x.aciertos[i]) id].length,
          x.ids.where((id) => _porId[id]?.mateIn == n).length,
        ])),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final x = _examen;
    final e = x == null || x.terminado ? null : _porId[x.ids[x.aciertos.length]];
    final p = e?.diagrama;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Examen del mes'))),
      body: Pagina(
        key: ValueKey(x?.aciertos.length),
        ancho: 620,
        hijos: [
          if (x == null) ...[
            Text(tr('20 mates que no ha visto, sin pistas y sin saber si acierta hasta el final. Hay un examen al mes. Se anota el tiempo, sin límite.'), style: t.textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton(onPressed: _empezar, child: Text(tr('Empezar el examen'))),
          ] else if (x.terminado)
            ..._final(context, x)
          else ...[
            Text(trf('Posición {0} de {1}', [x.aciertos.length + 1, x.ids.length]), style: t.textTheme.titleMedium),
            if (p != null) ...[
              Text('${tr(p.turn == Side.white ? 'Juegan las blancas.' : 'Juegan las negras.')} ${trf('Mate en {0}. Mueva la primera jugada.', [e!.mateIn])}', style: t.textTheme.titleLarge),
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Tablero(posicion: p, alMover: (op) => unawaited(_mover(op))))),
            ],
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: () => _responder(null), child: Text(tr('No la sé')))),
          ],
        ],
      ),
    );
  }
}
