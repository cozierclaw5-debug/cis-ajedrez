import 'dart:async';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ajedrez/juego.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../entreno/equipo.dart';
import '../idioma/idioma.dart';
import '../nieve/ingles.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tablero.dart';

/// Nieve en su equipo: usted y ella juegan las blancas por turnos contra un rival muy flojo.
class PantallaEquipo extends StatefulWidget {
  const PantallaEquipo({super.key});

  @override
  State<PantallaEquipo> createState() => _PantallaEquipoState();
}

class _PantallaEquipoState extends State<PantallaEquipo> {
  late final _motor = Ambito.motor(context);
  var _p = Partida();
  var _tocaNieve = false, _pensando = false, _ronda = 0;
  String? _aviso, _error;

  bool get _fin => _p.posicion.isGameOver;

  /// El rival contesta y, si tocaba, juega Nieve y el rival otra vez.
  Future<void> _seguir() async {
    final ronda = _ronda;
    bool vale() => mounted && ronda == _ronda;
    setState(() {
      _pensando = true;
      _error = null;
    });
    try {
      while (vale() && !_fin && (_p.posicion.turn == Side.black || _tocaNieve)) {
        final rival = _p.posicion.turn == Side.black;
        final antes = _p.posicion;
        final m = await _motor.responder(_p, rival ? Nivel.gatito : Nivel.siesta);
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (!vale()) return;
        setState(() {
          _p.jugar(m);
          if (!rival) {
            _tocaNieve = false;
            _aviso = trf('Jugué {0}.', [sanIdioma(antes, m)]);
          }
        });
      }
    } catch (e) {
      if (vale()) setState(() => _error = trf('El motor no contestó. ({0})', [e]));
    } finally {
      if (vale()) setState(() => _pensando = false);
    }
  }

  void _mover(List<NormalMove> op) {
    if (_pensando || _tocaNieve || _fin) return;
    setState(() {
      // Al coronar, se toma la dama.
      _p.jugar(op.firstWhere((m) => m.promotion == null || m.promotion == Role.queen));
      _tocaNieve = true;
      _aviso = null;
    });
    unawaited(_seguir());
  }

  void _nueva() => setState(() {
    _ronda++;
    _p = Partida();
    _tocaNieve = _pensando = false;
    _aviso = _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), p = _p.posicion;
    final texto = _fin
        ? p.isCheckmate
              ? p.turn == Side.black ? tr('¡Jaque mate! Ganamos entre los dos.') : tr('Nos dieron mate. La próxima sale mejor.')
              : tr('Tablas.')
        : _pensando
        ? tr('Un momento…')
        : [
            ?_aviso,
            tr('Le toca.'),
            if (p.isCheck) tr('Estamos en jaque.'),
            if (hayPiezaSinDefensa(p)) tr('Hay una pieza sin defensa: búsquela.'),
          ].join(' ');
    return Scaffold(
      appBar: AppBar(title: Text(tr('Nieve en su equipo'))),
      body: Pagina(
        ancho: 620,
        hijos: [
          Text(tr('Llevan las blancas los dos, una jugada cada uno. El rival juega muy flojo.'), style: t.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              const ExcludeSemantics(child: Pixel('nieve/sprite', tamano: 44)),
              const SizedBox(width: 8),
              Expanded(child: Semantics(liveRegion: true, child: Text(_error ?? texto, style: t.textTheme.bodyLarge))),
            ],
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Tablero(posicion: p, ultima: _p.ultima, alMover: _pensando || _fin ? null : _mover))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (_error != null) OutlinedButton(onPressed: _seguir, child: Text(tr('Volver a intentar'))),
              OutlinedButton(onPressed: _nueva, child: Text(tr('Partida nueva'))),
            ],
          ),
        ],
      ),
    );
  }
}
