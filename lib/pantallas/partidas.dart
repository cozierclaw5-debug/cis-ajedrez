import 'dart:async';
import 'dart:convert';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/juego.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../datos/base.dart';
import '../datos/chesscom.dart' as chesscom;
import '../entreno/derrotas.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import 'reto.dart';
import '../ui/pixel.dart';
import 'analizar.dart';
import 'cuenta.dart' show QuedanTraidas;
import 'jugar.dart';

/// Los nombres que pone la app se guardan en español; se traducen al mostrarlos.
String nombreVisible(String n) {
  if (n == 'Usted') return tr(n);
  final m = RegExp(r'^Nieve \(nivel (\d+)\)$').firstMatch(n);
  return m == null ? n : trf('Nieve (nivel {0})', [m[1]]);
}

/// Abre una partida guardada en el analizador, vista desde el lado de la persona.
Future<void> abrirPartida(BuildContext context, PartidaGuardada g, {bool repasar = false}) => abrirAnalisis(
  context,
  Partida.desdeUci(g.startFen, g.moves, titulo: trf('{0} contra {1}', [nombreVisible(g.white), nombreVisible(g.black)]), indice: 0)..tiempos.addAll(tiemposDe(_detalle(g)['tiempos'])),
  girado: ladoDe(g) == Side.black,
  repasar: repasar,
);

/// Abre la última partida en el analizador y empieza su repaso. Con [origen], solo de «nieve» o de «chesscom».
/// Devuelve falso si todavía no hay ninguna. No espera a que se cierre la pantalla.
Future<bool> abrirUltimaPartida(BuildContext context, {String? origen, bool repasar = true}) async {
  final g = (await Ambito.de(context).partidas(origen: origen).first).firstOrNull;
  if (g == null || !context.mounted) return false;
  unawaited(abrirPartida(context, g, repasar: repasar));
  return true;
}

Map<String, dynamic> _detalle(PartidaGuardada g) {
  try {
    return jsonDecode(g.detail) as Map<String, dynamic>;
  } catch (_) {
    return const {};
  }
}

class PantallaPartidas extends StatefulWidget {
  const PantallaPartidas({super.key});
  @override
  State<PantallaPartidas> createState() => _PantallaPartidasState();
}

class _PantallaPartidasState extends State<PantallaPartidas> {
  late final _repo = Ambito.de(context);
  late final _prefs = Ambito.prefs(context);
  late final _partidas = _repo.partidas();
  late final _cupo = Ambito.cupo(context);
  String? _origen, _aviso;
  var _cargando = false;

  /// Trae las partidas de [usuario]. La cuenta se guarda solo si chess.com la reconoce.
  Future<void> _actualizar(String usuario) async {
    setState(() {
      _cargando = true;
      _aviso = null;
    });
    String aviso;
    try {
      final n = await chesscom.actualizar(_repo, usuario, tope: _cupo.topeTraidas);
      await _cupo.anotarTraidas(n);
      await _prefs.poner('chesscom', usuario.trim());
      // El material de su pieza sale de la rápida o, si no juega rápidas, de la mejor de las otras.
      final v = await chesscom.valoraciones(usuario);
      if (v['rapida'] ?? v.values.fold<int?>(null, (a, b) => a == null || b > a ? b : a) case final r?) await _prefs.poner('valoracion', '$r');
      aviso = switch (n) {
        0 => tr('No hay partidas nuevas.'),
        1 => tr('Se añadió 1 partida.'),
        _ => trf('Se añadieron {0} partidas.', [n]),
      };
    } on chesscom.ErrorChesscom catch (e) {
      aviso = e.motivo;
    }
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _aviso = aviso;
    });
  }

  Future<void> _conectar() async {
    final u = await showDialog<String>(context: context, builder: (_) => const _Usuario());
    if (u != null && u.trim().isNotEmpty) await _actualizar(u);
  }

  Future<void> _desconectar() async {
    final borrar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('¿Desconectar la cuenta?')),
        content: Text(tr('Puede conservar en CIS las partidas ya traídas o quitarlas. En Chess.com no cambia nada.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Cancelar'))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Desconectar y quitarlas'))),
          FilledButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Conservar partidas'))),
        ],
      ),
    );
    if (borrar == null) return;
    await _prefs.poner('chesscom', null);
    await chesscom.desconectar(_repo, borrar: borrar);
    if (mounted) setState(() => _aviso = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Mis partidas'))),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _prefs,
        builder: (context, _) => StreamBuilder(
          stream: _partidas,
          builder: (context, s) {
            final l = [
              for (final g in s.data ?? const <PartidaGuardada>[])
                if (_origen == null || g.source == _origen) g,
            ];
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                // La lista puede tener cientos de partidas: solo se dibujan las que se ven.
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  itemCount: l.length + 1,
                  itemBuilder: (context, i) => i == 0 ? _cabecera(vacia: s.hasData && l.isEmpty) : _fila(l[i - 1]),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _cabecera({required bool vacia}) {
    final t = Theme.of(context);
    final usuario = _prefs.chesscom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaJugar())),
          icon: const Icon(Icons.pets_outlined),
          label: Text(tr('Jugar con Nieve')),
        ),
        const SizedBox(height: 14),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(usuario.isEmpty ? tr('Partidas de Chess.com') : 'Chess.com: $usuario', style: t.textTheme.titleMedium),
              const SizedBox(height: 6),
              if (usuario.isNotEmpty) Text(tr('Lo público puede tardar entre 12 y 24 horas en aparecer.'), style: t.textTheme.bodySmall),
              if (_aviso case final a?) Semantics(liveRegion: true, child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(a))),
              const QuedanTraidas(),
              const SizedBox(height: 10),
              if (_cargando)
                LinearProgressIndicator(semanticsLabel: tr('Trayendo partidas'))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: usuario.isEmpty
                      ? [OutlinedButton(onPressed: _conectar, child: Text(tr('Conectar')))]
                      : [
                          OutlinedButton.icon(onPressed: _cupo.topeTraidas == 0 ? null : () => _actualizar(usuario), icon: const Icon(Icons.refresh), label: Text(tr('Actualizar'))),
                          TextButton(onPressed: _desconectar, child: Text(tr('Desconectar'))),
                        ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Fila(tr('Cuaderno de errores'), sub: tr('Sus errores de partidas y ejercicios'), icono: Icons.healing_outlined, alPulsar: () => Puertas.derrotas(context)),
        Fila(tr('¿La ves tú?'), sub: tr('Rete a alguien con un momento de una partida'), icono: Icons.share_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaReto()))),
        const SizedBox(height: 18),
        Wrap(
          runSpacing: 4,
          spacing: 8,
          children: [
            for (final (v, s) in const [(null, 'Todas'), ('nieve', 'Con Nieve'), ('chesscom', 'Chess.com')]) ChoiceChip(label: Text(tr(s)), selected: _origen == v, onSelected: (_) => setState(() => _origen = v)),
          ],
        ),
        if (vacia) Padding(padding: EdgeInsets.only(top: 20), child: Text(tr('Aquí aparecerán sus partidas.'), textAlign: TextAlign.center)),
      ],
    );
  }

  Widget _fila(PartidaGuardada g) {
    final d = _detalle(g);
    final ritmo = g.source == 'nieve'
        ? Ritmo.values.where((r) => r.name == d['ritmo'] && r != Ritmo.libre).firstOrNull?.texto
        : {'rapid': tr('rápida'), 'blitz': 'blitz', 'bullet': tr('bala'), 'daily': tr('diaria')}[d['clase']];
    return Fila(trf('{0} contra {1}', [nombreVisible(g.white), nombreVisible(g.black)]), sub: [fecha(g.playedAt), ?ritmo].join(', '), valor: g.result == '1/2-1/2' ? '½-½' : g.result, alPulsar: () => abrirPartida(context, g));
  }
}

class _Usuario extends StatefulWidget {
  const _Usuario();
  @override
  State<_Usuario> createState() => _UsuarioState();
}

class _UsuarioState extends State<_Usuario> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(tr('Conectar con Chess.com')),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(controller: _c, autofocus: true, autocorrect: false, onSubmitted: (s) => Navigator.pop(context, s), decoration: InputDecoration(labelText: tr('Su usuario'), helperText: tr('Sin contraseña'))),
        const SizedBox(height: 12),
        Text(chesscom.avisoChesscom, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancelar'))),
      FilledButton(onPressed: () => Navigator.pop(context, _c.text), child: Text(tr('Conectar'))),
    ],
  );
}
