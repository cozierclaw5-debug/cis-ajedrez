import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ajedrez/notacion.dart';
import '../ui/tablero.dart';
import '../idioma/idioma.dart';

/// Una jugada del primer ejercicio: la posición, lo que se pide y la única jugada que vale.
typedef _Paso = ({String fen, String pide, String uci, String pista});

const _sinSaber = <_Paso>[
  (fen: '4k3/8/8/8/R5b1/8/8/4K3 w - - 0 1', pide: 'La torre se mueve en línea recta. Toque su torre blanca y después el alfil negro.', uci: 'a4g4', pista: 'Capture el alfil con la torre, por la misma fila.'),
  (fen: '4k3/8/8/6n1/8/8/3B4/4K3 w - - 0 1', pide: 'El alfil se mueve en diagonal. Capture el caballo negro con su alfil.', uci: 'd2g5', pista: 'El alfil está en d2 y el caballo en la misma diagonal.'),
  (fen: '4k3/8/8/8/3r4/8/4N3/6K1 w - - 0 1', pide: 'El caballo salta en forma de L. Capture la torre negra con su caballo.', uci: 'e2d4', pista: 'Dos casillas hacia arriba y una hacia el lado.'),
];
const _sabiendo = <_Paso>[(fen: '6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1', pide: 'Juegan las blancas. Dé mate en una jugada.', uci: 'a1a8', pista: 'El rey negro no puede salir de la octava fila.')];

/// El primer ejercicio, con tablero e instrucción, antes de cualquier pregunta larga.
class PrimerPaso extends StatefulWidget {
  const PrimerPaso({super.key, required this.sabe, required this.alSeguir, required this.alTerminar});
  final bool sabe;

  /// Preparar la semana, o ir al inicio.
  final VoidCallback alSeguir, alTerminar;
  @override
  State<PrimerPaso> createState() => _PrimerPasoState();
}

class _PrimerPasoState extends State<PrimerPaso> {
  late final _pasos = widget.sabe ? _sabiendo : _sinSaber;
  var _i = 0;
  String? _aviso;
  Position? _hecha;

  void _mover(List<NormalMove> opciones) {
    final paso = _pasos[_i], m = opciones.first, p = posicionDesdeFen(paso.fen);
    setState(() {
      if (m.uci == paso.uci) {
        _hecha = p.play(m);
        _aviso = null;
      } else {
        _aviso = trf('Todavía no. {0}', [tr(paso.pista)]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), paso = _pasos[_i], ultimo = _i == _pasos.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_pasos.length > 1) Text(trf('Ejercicio {0} de {1}', [_i + 1, _pasos.length]), style: t.textTheme.bodySmall),
        Text(tr(paso.pide), style: t.textTheme.titleMedium),
        const SizedBox(height: 12),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Tablero(key: ValueKey(_i), posicion: _hecha ?? posicionDesdeFen(paso.fen), alMover: _hecha == null ? _mover : null),
          ),
        ),
        const SizedBox(height: 12),
        if (_aviso != null) Semantics(liveRegion: true, child: Text(_aviso!, textAlign: TextAlign.center, style: t.textTheme.bodyLarge)),
        if (_hecha == null)
          TextButton(onPressed: widget.alSeguir, child: Text(tr('Saltar ejercicio')))
        else ...[
          Semantics(liveRegion: true, child: Text(ultimo ? tr('¡Muy bien! Ya hizo su primer entrenamiento.') : tr('¡Bien hecho!'), textAlign: TextAlign.center, style: t.textTheme.titleLarge)),
          const SizedBox(height: 12),
          if (!ultimo)
            FilledButton(
              onPressed: () => setState(() {
                _i++;
                _hecha = null;
              }),
              child: Text(tr('Siguiente')),
            )
          else ...[
            FilledButton(onPressed: widget.alSeguir, child: Text(tr('Preparar mi semana'))),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: widget.alTerminar, child: Text(tr('Ir al inicio'))),
          ],
        ],
      ],
    );
  }
}
