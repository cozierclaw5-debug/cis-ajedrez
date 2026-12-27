import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/notacion.dart';
import 'efectos.dart';
import 'tablero.dart';
import 'tema.dart';
import '../idioma/idioma.dart';

/// Un paso de la explicación: primero se hacen las [jugadas] (UCI) y luego se ven las flechas y las marcas.
class Paso {
  const Paso(this.texto, {this.jugadas = '', this.flechas = const [], this.marcas = const [], this.ataques = const []});
  final String texto, jugadas;

  /// Origen y destino juntos: «a1e1».
  final List<String> flechas;

  /// Casillas doradas y casillas en peligro.
  final List<String> marcas, ataques;
}

/// Una idea explicada con jugadas legales, en tres pasos.
class Secuencia {
  const Secuencia(this.titulo, this.fen, this.pasos);
  final String titulo, fen;
  final List<Paso> pasos;

  /// Posiciones de cada paso: la de partida y una por jugada. Falla si alguna jugada no es legal.
  List<List<({Position posicion, NormalMove? ultima})>> desarrollar() {
    var p = posicionDesdeFen(fen);
    NormalMove? ultima;
    return [
      for (final x in pasos)
        [
          (posicion: p, ultima: ultima),
          for (final u in x.jugadas.split(' ').where((u) => u.isNotEmpty))
            () {
              final m = ultima = leerUci(p, u)!;
              return (posicion: p = p.play(m), ultima: m);
            }(),
        ],
    ];
  }
}

/// Conceptos con su minitablero. Las pruebas comprueban con las reglas cada posición y cada idea.
enum Concepto {
  clavada(
    Secuencia('Clavada', '4k3/8/3p4/4n3/8/8/3P4/R5K1 w - - 0 1', [
      Paso('La torre busca la columna del rey', flechas: ['a1e1'], marcas: ['e1']),
      Paso('El caballo queda clavado: detrás está su rey', jugadas: 'a1e1', flechas: ['e1e5', 'e5e8'], marcas: ['e1'], ataques: ['e5']),
      Paso('Un peón lo ataca y el caballo no puede huir', jugadas: 'e8e7 d2d4', flechas: ['d4e5'], marcas: ['d4'], ataques: ['e5']),
    ]),
  ),
  horquilla(
    Secuencia('Horquilla', 'r3k3/8/8/1N6/8/8/5PPP/6K1 w - - 0 1', [
      Paso('El caballo mira c7', flechas: ['b5c7'], marcas: ['c7']),
      Paso('Salta: ataca al rey y a la torre a la vez', jugadas: 'b5c7', flechas: ['c7e8', 'c7a8'], marcas: ['c7'], ataques: ['e8', 'a8']),
      Paso('El rey se va y cae la torre', jugadas: 'e8e7 c7a8', marcas: ['a8']),
    ]),
  ),
  descubierto(
    Secuencia('Ataque descubierto', '2r1k3/8/8/8/4B3/8/8/4R1K1 w - - 0 1', [
      Paso('El alfil tapa el camino de su torre', flechas: ['e1e4'], marcas: ['e4']),
      Paso('Se aparta: la torre da jaque y el alfil ataca otra pieza', jugadas: 'e4f5', flechas: ['e1e8', 'f5c8'], marcas: ['f5'], ataques: ['e8', 'c8']),
      Paso('El rey se va y cae la torre', jugadas: 'e8f7 f5c8', marcas: ['c8']),
    ]),
  ),
  enfilada(
    Secuencia('Enfilada', '4q3/8/8/4k3/8/8/8/R5K1 w - - 0 1', [
      Paso('El rey y la dama están en la misma columna', flechas: ['a1e1'], ataques: ['e5', 'e8']),
      Paso('Jaque: el rey tiene que apartarse', jugadas: 'a1e1', flechas: ['e1e5'], marcas: ['e1'], ataques: ['e5']),
      Paso('Detrás estaba la dama, y cae', jugadas: 'e5d5 e1e8', marcas: ['e8']),
    ]),
  ),
  oposicion(
    Secuencia('Oposición', '4k3/8/8/4K3/4P3/8/8/8 w - - 0 1', [
      Paso('El rey blanco se acerca al otro rey', flechas: ['e5e6'], marcas: ['e6']),
      Paso('Frente a frente, con una casilla en medio, y les toca a las negras', jugadas: 'e5e6', marcas: ['e6', 'e8'], ataques: ['d7', 'e7', 'f7']),
      Paso('El rey negro cede el paso y el blanco avanza', jugadas: 'e8d8 e6f7', marcas: ['f7']),
    ]),
  ),
  cuadrado(
    Secuencia('Regla del cuadrado', '8/8/8/5k2/P7/8/8/7K w - - 0 1', [
      Paso('El cuadrado va del peón a la última fila. El rey está fuera', marcas: _cuadradoA4),
      Paso('Avanza el peón y el rey sigue sin poder entrar', jugadas: 'a4a5', marcas: _cuadradoA5),
      Paso('El rey llega tarde y el peón corona', jugadas: 'f5e6 a5a6 e6d7 a6a7 d7c7 a7a8q', marcas: ['a8']),
    ]),
  ),
  enroque(
    Secuencia('Enroque', '4k3/8/8/8/8/8/5PPP/R3K2R w K - 0 1', [
      Paso('Rey y torre no se han movido, y no hay nada entre ellos', flechas: ['e1g1'], marcas: ['f1', 'g1']),
      Paso('El rey va dos casillas y la torre pasa a su lado', jugadas: 'e1g1', marcas: ['g1', 'f1']),
      Paso('El rey queda guardado y la torre entra en juego', jugadas: 'e8d7 f1d1', flechas: ['d1d7'], marcas: ['d1']),
    ]),
  ),
  alPaso(
    Secuencia('Captura al paso', '4k3/3p4/8/4P3/8/8/8/4K3 b - - 0 1', [
      Paso('El peón negro aún no se ha movido', flechas: ['d7d5'], marcas: ['d5']),
      Paso('Avanza dos casillas y queda al lado del blanco', jugadas: 'd7d5', flechas: ['e5d6'], ataques: ['d5']),
      Paso('Se captura como si hubiera avanzado una. Solo vale en la jugada siguiente', jugadas: 'e5d6', marcas: ['d6']),
    ]),
  );

  const Concepto(this.secuencia);
  final Secuencia secuencia;

  /// El que explica ese término del glosario, si lo hay.
  static Concepto? de(String? termino) => values.where((c) => c.secuencia.titulo == termino).firstOrNull;
}

const _cuadradoA4 = ['a4', 'b4', 'c4', 'd4', 'e4', 'a5', 'b5', 'c5', 'd5', 'e5', 'a6', 'b6', 'c6', 'd6', 'e6', 'a7', 'b7', 'c7', 'd7', 'e7', 'a8', 'b8', 'c8', 'd8', 'e8'];
const _cuadradoA5 = ['a5', 'b5', 'c5', 'd5', 'a6', 'b6', 'c6', 'd6', 'a7', 'b7', 'c7', 'd7', 'a8', 'b8', 'c8', 'd8'];

/// Tablero pequeño que explica una [secuencia] y la repite. Se puede parar, y tocar un paso lo muestra.
/// Si el sistema pide reducir el movimiento, no avanza solo.
class MiniTablero extends StatefulWidget {
  const MiniTablero(this.secuencia, {super.key, this.lado = 240});
  MiniTablero.de(Concepto c, {super.key, this.lado = 240}) : secuencia = c.secuencia;
  final Secuencia secuencia;
  final double lado;
  static const espera = Duration(milliseconds: 2800), entreJugadas = Duration(milliseconds: 900);
  @override
  State<MiniTablero> createState() => _MiniTableroState();
}

class _MiniTableroState extends State<MiniTablero> {
  late var _todo = widget.secuencia.desarrollar();
  var _paso = 0, _jugada = 0, _anda = true, _empezado = false;
  Timer? _reloj;

  bool get _completo => _jugada == _todo[_paso].length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quieto = MediaQuery.disableAnimationsOf(context);
    if (!_empezado) _anda = !quieto;
    _empezado = true;
    if (quieto) _jugada = _todo[_paso].length - 1;
    _programar();
  }

  @override
  void didUpdateWidget(MiniTablero v) {
    super.didUpdateWidget(v);
    if (v.secuencia == widget.secuencia) return;
    _todo = widget.secuencia.desarrollar();
    _paso = _jugada = 0;
    _programar();
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  /// Con temporizador y no con animación: entre paso y paso la pantalla descansa.
  void _programar() {
    _reloj?.cancel();
    if (_completo && !_anda) return;
    _reloj = Timer(_completo ? MiniTablero.espera : MiniTablero.entreJugadas, () {
      if (!TickerMode.valuesOf(context).enabled) return _programar();
      setState(() {
        if (!_completo) {
          _jugada++;
        } else {
          _paso = (_paso + 1) % _todo.length;
          _jugada = min(1, _todo[_paso].length - 1);
        }
      });
      _programar();
    });
  }

  /// Muestra un paso y se queda en él.
  void _ver(int i) {
    setState(() {
      _anda = false;
      _paso = i;
      _jugada = MediaQuery.disableAnimationsOf(context) ? _todo[i].length - 1 : 0;
    });
    _programar();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.secuencia, p = Paleta.de(context), x = s.pasos[_paso];
    final v = _todo[_paso][_jugada];
    final tablero = Semantics(
      label: trf('Tablero de ejemplo: {0}, paso {1} de {2}', [tr(s.titulo).toLowerCase(), _paso + 1, s.pasos.length]),
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: p.tinta, width: 3)),
        child: Stack(
          children: [
            Tablero(
              posicion: v.posicion,
              ultima: v.ultima,
              mudo: true,
              coordenadas: false,
              marcas: _completo ? {for (final q in x.marcas) Square.fromName(q): colorOro.withValues(alpha: .55), for (final q in x.ataques) Square.fromName(q): colorPeligro.withValues(alpha: .5)} : const {},
            ),
            if (_completo) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Flechas(x.flechas)))),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(tr(s.titulo), style: Theme.of(context).textTheme.titleMedium)),
            IconButton(
              tooltip: _anda ? tr('Parar') : tr('Seguir'),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(_anda ? Icons.pause : Icons.play_arrow),
              onPressed: () {
                setState(() => _anda = !_anda);
                _programar();
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, c) {
            final pasos = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [for (final (i, y) in s.pasos.indexed) _fila(p, i, tr(y.texto))]);
            return c.maxWidth >= widget.lado + 260
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: widget.lado, child: tablero), const SizedBox(width: 16), Expanded(child: pasos)])
                : Column(children: [SizedBox(width: min(widget.lado, c.maxWidth), child: tablero), const SizedBox(height: 10), pasos]);
          },
        ),
      ],
    );
  }

  Widget _fila(Paleta p, int i, String texto) {
    final actual = i == _paso;
    return Semantics(
      button: true,
      selected: actual,
      child: InkWell(
        onTap: () => _ver(i),
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  alignment: Alignment.center,
                  width: 32 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
                  decoration: BoxDecoration(color: actual ? p.principal : p.crema, border: Border.all(color: p.tinta, width: 1.5)),
                  child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w700, color: actual ? Theme.of(context).colorScheme.onPrimary : p.tinta)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(texto, style: TextStyle(fontSize: 15, fontWeight: actual ? FontWeight.w700 : FontWeight.w500))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Flechas doradas con contorno.
class _Flechas extends CustomPainter {
  const _Flechas(this.flechas);
  final List<String> flechas;
  @override
  void paint(Canvas c, Size s) {
    final lado = s.width / 8;
    for (final f in flechas) {
      final a = rectDe(Square.fromName(f.substring(0, 2)), lado, false).center, b = rectDe(Square.fromName(f.substring(2, 4)), lado, false).center;
      final largo = (b - a).distance - lado * .62, g = lado * .07, punta = lado * .3;
      c
        ..save()
        ..translate(a.dx, a.dy)
        ..rotate((b - a).direction)
        ..translate(lado * .34, 0);
      final forma = Path()..addPolygon([Offset(0, -g), Offset(largo - punta, -g), Offset(largo - punta, -punta * .72), Offset(largo, 0), Offset(largo - punta, punta * .72), Offset(largo - punta, g), Offset(0, g)], true);
      c
        ..drawPath(forma, Paint()..color = const Color(0xff3b2a22)..style = PaintingStyle.stroke..strokeWidth = lado * .09..strokeJoin = StrokeJoin.round)
        ..drawPath(forma, Paint()..color = colorOro)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Flechas v) => v.flechas != flechas;
}
