import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ajedrez/explicacion.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../entreno/defensa.dart';
import '../entreno/derrotas.dart' show ladoDe;
import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tablero.dart';

/// Posiciones para quien aún no tiene partidas: italiana cerrada, peón aislado y estructura Carlsbad.
const _deInicio = [
  'r1bq1rk1/ppp2ppp/2np1n2/2b1p3/2B1P3/2PP1N2/PP1N1PPP/R1BQ1RK1 w - - 0 8',
  'r1bq1rk1/pp2bppp/2n1pn2/8/3P4/P1N2N2/1P2BPPP/R1BQ1RK1 w - - 0 11',
  'r1bq1rk1/pp1nbppp/2p2n2/3p2B1/3P4/2NBPN2/PPQ2PPP/R3K2R w KQ - 0 10',
];

/// «Defienda su plan»: escribe su plan y Nieve lo pone a prueba.
class PantallaDefensa extends StatefulWidget {
  const PantallaDefensa({super.key, this.posicion});

  /// Nula: una de sus partidas.
  final Position? posicion;
  @override
  State<PantallaDefensa> createState() => _PantallaDefensaState();
}

class _PantallaDefensaState extends State<PantallaDefensa> {
  late final _motor = Ambito.motor(context);
  late final _repo = Ambito.de(context);
  final _c = TextEditingController(), _foco = FocusNode();
  Defensa? _d;
  Side _lado = Side.white;
  String? _origen;
  final _charla = <(bool, String)>[];
  var _pensando = false, _vuelta = 0;

  @override
  void initState() {
    super.initState();
    _nueva(widget.posicion);
  }

  @override
  void dispose() {
    _c.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _nueva([Position? p]) async {
    final yo = ++_vuelta;
    String? origen;
    if (p == null) {
      final suyas = <(Position, String)>[];
      for (final g in (await _repo.partidas().first).take(30)) {
        final lado = ladoDe(g);
        if (lado == null || g.moves.trim().isEmpty) continue;
        final x = Partida.desdeUci(g.startFen, g.moves).posiciones;
        // Entre la jugada 10 y la 20, cuando ya hay que tener un plan.
        for (var i = 20; i < 40 && i < x.length - 2; i += 6) {
          if (x[i].turn == lado) {
            suyas.add((x[i], trf('De su partida del {0}, jugada {1}.', [fecha(g.playedAt), x[i].fullmoves])));
          } else if (x[i + 1].turn == lado) {
            suyas.add((x[i + 1], trf('De su partida del {0}, jugada {1}.', [fecha(g.playedAt), x[i + 1].fullmoves])));
          }
        }
      }
      suyas.shuffle();
      if (suyas.isEmpty) {
        p = posicionDesdeFen((_deInicio.toList()..shuffle()).first);
        origen = tr('Una posición típica. Cuando tenga partidas guardadas, saldrán de ellas.');
      } else {
        (p, origen) = suyas.first;
      }
    }
    final libro = await Estudio.cargar();
    if (!mounted || yo != _vuelta) return;
    setState(() {
      _d = Defensa(p!, (q) => _motor.consultar(q, tiempo: const Duration(seconds: 2)), libro);
      _lado = p.turn;
      _origen = origen;
      _charla.clear();
      _pensando = false;
    });
  }

  Future<void> _enviar() async {
    final t = _c.text.trim(), d = _d!, yo = _vuelta;
    if (t.isEmpty || _pensando) return;
    _c.clear();
    setState(() {
      _charla.add((false, t));
      _pensando = true;
    });
    List<String> r;
    try {
      r = await d.decir(t);
    } on MotorNoDisponible catch (e) {
      r = [trf('No he podido consultar a Stockfish. {0}', [tr(e.motivo)])];
    }
    if (!mounted || yo != _vuelta) return;
    setState(() {
      _pensando = false;
      _charla.addAll([for (final x in r) (true, x)]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _d, t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Defienda su plan'))),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : Pagina(
              ancho: 620,
              hijos: [
                Text(trf('Juegan {0}. ¿Cuál es su plan?', [bando(d.posicion.turn)]), style: t.titleLarge),
                Text('${_origen == null ? '' : '$_origen '}${tr('Escríbalo con sus palabras. Yo lo pongo a prueba y le contesto como lo haría un buen rival.')}'),
                const SizedBox(height: 10),
                Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: AspectRatio(aspectRatio: 1, child: Tablero(posicion: d.ahora, girado: _lado == Side.black)))),
                const SizedBox(height: 10),
                for (final (nieve, x) in _charla)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: nieve
                        ? Text(x, style: t.bodyLarge)
                        : Align(
                            alignment: Alignment.centerRight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
                              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Text(x)),
                            ),
                          ),
                  ),
                if (_pensando) Row(children: [const ExcludeSemantics(child: Pixel('nieve/sprite', tamano: 40)), const SizedBox(width: 10), Text(tr('Buscando la mejor respuesta…'))]),
                if (d.turno != Turno.fin)
                  TextField(
                    controller: _c,
                    focusNode: _foco,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _enviar(),
                    decoration: InputDecoration(
                      labelText: d.turno == Turno.plan ? tr('Mi plan es…') : tr('Su jugada'),
                      suffixIcon: IconButton(tooltip: tr('Enviar'), onPressed: _pensando ? null : _enviar, icon: const Icon(Icons.arrow_upward)),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: _pensando ? null : _nueva, child: Text(tr('Otra posición'))),
              ],
            ),
    );
  }
}
