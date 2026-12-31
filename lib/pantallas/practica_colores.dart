import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart' show Square;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/teoremas.dart';
import '../ui/comunes.dart';
import '../idioma/idioma.dart';

/// ¿Clara u oscura? Con calma o contrarreloj.
class PantallaColores extends StatefulWidget {
  const PantallaColores({super.key});
  @override
  State<PantallaColores> createState() => _PantallaColoresState();
}

class _PantallaColoresState extends State<PantallaColores> {
  static const _rondas = 20, _limite = Duration(seconds: 60);
  late final _repo = Ambito.de(context);
  final _azar = Random(), _reloj = Stopwatch();
  late DateTime _inicio;
  Timer? _tic;
  bool? _contrarreloj; // Nulo hasta elegir.
  var _casilla = Square.a1, _hechas = 0, _bien = 0, _fin = false;
  String? _nota;
  var _pista = false;

  void _empezar(bool contra) => setState(() {
    _contrarreloj = contra;
    _hechas = _bien = 0;
    _fin = false;
    _nota = null;
    _pista = false;
    _inicio = _repo.ahora();
    _reloj
      ..reset()
      ..start();
    _otra();
    if (contra) _tic = Timer.periodic(const Duration(seconds: 1), (_) => _reloj.elapsed >= _limite ? _terminar() : setState(() {}));
  });

  void _otra() {
    final antes = _casilla;
    while (_casilla == antes) {
      _casilla = Square(_azar.nextInt(64));
    }
  }

  void _responder(bool clara) {
    final bien = esClara(_casilla) == clara, suma = _casilla.file + _casilla.rank + 2;
    setState(() {
      _hechas++;
      if (bien) _bien++;
      _nota = trf('{0}: {1} es {2}. {3} + {4} = {5}, {6}.', [bien ? tr('Sí') : tr('No'), _casilla.name, esClara(_casilla) ? tr('clara') : tr('oscura'), _casilla.file + 1, _casilla.rank + 1, suma, suma.isEven ? tr('par') : tr('impar')]);
      _pista = false;
      _otra();
    });
    if (_contrarreloj == false && _hechas == _rondas) _terminar();
  }

  void _terminar() {
    _guardar();
    setState(() => _fin = true);
  }

  void _guardar() {
    _tic?.cancel();
    _reloj.stop();
    if (_hechas > 0) unawaited(_repo.guardarPractica('colores', inicio: _inicio, tiempo: _reloj.elapsed, detalle: '$_bien de $_hechas'));
  }

  @override
  void dispose() {
    // Si se sale a medias, lo hecho también cuenta.
    if (_contrarreloj != null && !_fin) _guardar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Colores de casillas'))),
      body: Pagina(
        ancho: 520,
        centrada: true,
        hijos: switch ((_contrarreloj, _fin)) {
          (null, _) => [
            const Center(child: Nieve('disponible', tamano: 120)),
            const SizedBox(height: 12),
            Text(tr('Le digo una casilla y usted, su color. Sin mirar el tablero.'), style: t.textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(tr('Un truco: sume el número de la columna (a es 1) y el de la fila. Si da par, es oscura; si da impar, clara.')),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => _empezar(false), child: Text(tr('Con calma: 20 casillas'))),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => _empezar(true), child: Text(tr('Contrarreloj: 60 segundos'))),
          ],
          (_, true) => [
            const Center(child: Nieve('hablando', tamano: 120)),
            const SizedBox(height: 12),
            Text(trf('{0} de {1}', [_bien, _hechas]), textAlign: TextAlign.center, style: t.textTheme.displaySmall),
            Text(trf('en {0}', [duracion(_reloj.elapsed)]), textAlign: TextAlign.center),
            if (_nota != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_nota!, textAlign: TextAlign.center)),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => _empezar(_contrarreloj!), child: Text(tr('Otra vez'))),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(tr('Terminar'))),
          ],
          (final contra?, _) => [
            Text(contra ? trf('Quedan {0} s. Aciertos: {1}', [max(0, _limite.inSeconds - _reloj.elapsed.inSeconds), _bien]) : trf('Casilla {0} de {1}', [_hechas + 1, _rondas]), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Semantics(liveRegion: true, child: Text(_casilla.name, textAlign: TextAlign.center, style: t.textTheme.displaySmall!.copyWith(fontSize: 72))),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => _responder(true), child: Text(tr('Clara')))),
                const SizedBox(width: 12),
                Expanded(child: FilledButton(onPressed: () => _responder(false), child: Text(tr('Oscura')))),
              ],
            ),
            const SizedBox(height: 16),
            // Debajo ya está la casilla siguiente: se dice que la explicación es de la anterior.
            if (_nota != null) Text(trf('La anterior. {0}', [_nota!]), textAlign: TextAlign.center, style: t.textTheme.bodyLarge),
            if (!contra)
              _pista
                  ? Text(tr('Un truco: sume el número de la columna (a es 1) y el de la fila. Si da par, es oscura; si da impar, clara.'), textAlign: TextAlign.center)
                  : TextButton(onPressed: () => setState(() => _pista = true), child: Text(tr('Pista'))),
          ],
        },
      ),
    );
  }
}
