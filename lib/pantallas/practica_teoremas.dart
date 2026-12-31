import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/teoremas.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';
import '../idioma/idioma.dart';

/// Diez preguntas calculadas por las reglas, con su explicación.
class PantallaTeoremas extends StatefulWidget {
  const PantallaTeoremas({super.key, this.tema, this.azar});

  /// Empieza directamente por este tema.
  final Teorema? tema;

  /// Las pruebas fijan las preguntas.
  final Random? azar;
  @override
  State<PantallaTeoremas> createState() => _PantallaTeoremasState();
}

class _PantallaTeoremasState extends State<PantallaTeoremas> {
  static const _rondas = 10;
  late final _repo = Ambito.de(context);
  late final _azar = widget.azar ?? Random();
  final _reloj = Stopwatch();
  late DateTime _inicio;
  Teorema? _tema;
  PreguntaTeorema? _p;
  int? _dada;
  var _hechas = 0, _bien = 0, _pista = false;

  @override
  void initState() {
    super.initState();
    if (widget.tema != null) _empezar(widget.tema);
  }

  void _empezar(Teorema? tema) {
    _tema = tema;
    _hechas = _bien = 0;
    _inicio = _repo.ahora();
    _reloj
      ..reset()
      ..start();
    _siguiente();
  }

  void _siguiente() => setState(() {
    _dada = null;
    _pista = false;
    _p = _hechas == _rondas ? null : generar(_tema ?? Teorema.values[_azar.nextInt(Teorema.values.length)], _azar);
    if (_p == null) _guardar();
  });

  void _responder(int i) => setState(() {
    _dada = i;
    _hechas++;
    if (i == _p!.buena) _bien++;
  });

  void _guardar() {
    _reloj.stop();
    if (_hechas > 0) unawaited(_repo.guardarPractica('teoremas', inicio: _inicio, tiempo: _reloj.elapsed, detalle: '$_bien de $_hechas'));
  }

  @override
  void dispose() {
    // Si se sale a medias, lo hecho también cuenta.
    if (_p != null) _guardar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), p = _p;
    return Scaffold(
      appBar: AppBar(title: Text(tr(p?.teorema.texto ?? 'Teoremas matemáticos'))),
      body: Pagina(
        ancho: 560,
        centrada: true,
        hijos: p == null
            ? [
                if (_hechas > 0) ...[
                  Text(trf('{0} de {1}', [_bien, _hechas]), textAlign: TextAlign.center, style: t.textTheme.displaySmall),
                  Text(trf('en {0}', [duracion(_reloj.elapsed)]), textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                ] else
                  Text(tr('El tablero tiene geometría. Estas reglas ahorran mucho cálculo.'), style: t.textTheme.bodyLarge),
                const SizedBox(height: 12),
                FilledButton(onPressed: () => _empezar(null), child: Text(tr('Mezclar los cuatro temas'))),
                const SizedBox(height: 8),
                for (final x in Teorema.values) Fila(tr(x.texto), sub: tr(x.idea), alPulsar: () => _empezar(x)),
              ]
            : [
                Text(trf('Pregunta {0} de {1}', [_dada == null ? _hechas + 1 : _hechas, _rondas]), style: t.textTheme.bodySmall),
                const SizedBox(height: 6),
                Text(p.enunciado, style: t.textTheme.titleLarge),
                const SizedBox(height: 12),
                Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 340), child: Tablero(posicion: p.diagrama))),
                const SizedBox(height: 14),
                if (_dada == null) ...[
                  Wrap(spacing: 10, runSpacing: 10, children: [for (final (i, o) in p.opciones.indexed) OutlinedButton(onPressed: () => _responder(i), child: Text(o))]),
                  const SizedBox(height: 8),
                  if (_pista)
                    Text(tr(p.teorema.idea), style: t.textTheme.bodyLarge)
                  else
                    TextButton(onPressed: () => setState(() => _pista = true), child: Text(tr('Pista'))),
                ] else ...[
                  Semantics(liveRegion: true, child: Text(_dada == p.buena ? tr('Correcto') : trf('No: la respuesta es {0}', [p.opciones[p.buena]]), style: t.textTheme.titleMedium)),
                  const SizedBox(height: 4),
                  Text(p.explicacion, style: t.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Text(tr(p.teorema.idea), style: t.textTheme.bodySmall),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: _siguiente, child: Text(_hechas == _rondas ? tr('Ver el resultado') : tr('Siguiente'))),
                ],
              ],
      ),
    );
  }
}
