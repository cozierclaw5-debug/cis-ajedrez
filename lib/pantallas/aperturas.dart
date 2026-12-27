import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ajedrez/explorador.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ui/comunes.dart';
import '../ui/tema.dart';
import '../idioma/idioma.dart';

/// Explorador de aperturas de la posición que se ve: su nombre, lo que más se juega y cómo acaban esas partidas.
class TablaAperturas extends StatefulWidget {
  const TablaAperturas(this.partida, {super.key, required this.alJugar});
  final Partida partida;
  final void Function(NormalMove m) alJugar;
  @override
  State<TablaAperturas> createState() => _TablaAperturasState();
}

class _TablaAperturasState extends State<TablaAperturas> {
  final _e = Explorador.cargar();
  var _todas = false;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _e,
    initialData: Explorador.listo,
    builder: (context, s) {
      final e = s.data;
      if (e == null) return const SizedBox();
      final p = widget.partida, js = e.jugadas(p.posicion), n = e.aperturaDe(p);
      // Una posición suelta, que no viene del comienzo, no tiene nada que ver aquí.
      if (js.isEmpty && n == null) return const SizedBox();
      final t = Theme.of(context), total = js.fold(0, (s, j) => s + j.total);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Titulo(tr('Aperturas')),
          if (n != null) Text(n.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (js.isEmpty)
            Text(tr('Esta posición ya casi no aparece en las partidas del explorador.'), style: t.textTheme.bodySmall)
          else ...[
            Text(trf('{0} partidas. Quién ganó con cada jugada:', [ingles ? enMiles(total).replaceAll('.', ',') : enMiles(total)]), style: t.textTheme.bodySmall),
            for (final j in js.take(_todas ? 12 : 5)) _fila(j, total, p.posicion, t),
            Row(
              children: [
                Expanded(child: Text(trf('Fuente: {0}, con jugadores de 1600 o más.', [Explorador.fuente]), style: t.textTheme.bodySmall)),
                if (js.length > 5) TextButton(onPressed: () => setState(() => _todas = !_todas), child: Text(_todas ? tr('Ver menos') : tr('Ver más'))),
              ],
            ),
          ],
        ],
      );
    },
  );

  Widget _fila(JugadaJugada j, int total, Position p, ThemeData t) {
    final san = sanEspanol(p, j.jugada), c = Paleta.de(context);
    int pct(int x) => (100 * x / j.total).round();
    final parte = 100 * j.total / total;
    return Semantics(
      button: true,
      label: trf('{0}, {1} % de las partidas. Ganan blancas {2} %, tablas {3} %, ganan negras {4} %', [san, parte.round(), pct(j.blancas), pct(j.tablas), pct(j.negras)]),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => widget.alJugar(j.jugada),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 52),
                child: Text(san, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 46),
                child: Text(
                  parte < 1 ? '<1 %' : '${parte.round()} %',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: c.tinta, width: 1.5)),
                  child: Padding(
                    padding: const EdgeInsets.all(1.5),
                    child: Row(
                      children: [
                        for (final (x, fondo, tinta) in [
                          (j.blancas, const Color(0xfffbf6ec), const Color(0xff3b2a22)),
                          (j.tablas, const Color(0xffb9a893), const Color(0xff3b2a22)),
                          (j.negras, const Color(0xff3b2a22), const Color(0xfffbf6ec)),
                        ])
                          if (x > 0)
                            Expanded(
                              flex: x,
                              child: ColoredBox(
                                color: fondo,
                                child: SizedBox(
                                  height: 22,
                                  child: pct(x) < 18
                                      ? null
                                      : Center(
                                          child: Text(
                                            '${pct(x)} %',
                                            maxLines: 1,
                                            textScaler: TextScaler.noScaling,
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: tinta),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
