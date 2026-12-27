import 'dart:math';
import 'dart:ui' as ui;

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/notacion.dart';
import '../app.dart';
import '../datos/preferencias.dart';
import 'comunes.dart';
import 'pixel.dart';
import 'sonido.dart';
import 'tablero.dart';
import 'tema.dart';
import '../idioma/idioma.dart';

/// Colores de los efectos, visibles sobre todos los tableros.
const colorOro = Color(0xfff0be3c), colorPeligro = Color(0xffd9503c);

/// Verdadero si [e] está encendido y el sistema no pide reducir el movimiento.
bool seMueve(BuildContext c, Efecto e) => !MediaQuery.disableAnimationsOf(c) && Ambito.prefs(c).anima(e);

/// Una jugada y la posición en la que se hizo.
typedef Tramo = ({Position antes, NormalMove jugada});

bool _iguales(Position a, Position b) => a.turn == b.turn && a.board == b.board;

/// Jugadas que llevan de [a] a [b]: una, o dos si [ultima] es la respuesta. Vacía si no es una continuación.
List<Tramo> transicion(Position a, Position b, [NormalMove? ultima]) {
  if (ultima != null && a.isLegal(ultima) && _iguales(a.play(ultima), b)) return [(antes: a, jugada: ultima)];
  final legales = jugadasLegales(a);
  if (a.turn != b.turn) return [for (final m in legales) if (_iguales(a.play(m), b)) (antes: a, jugada: m)].take(1).toList();
  if (ultima == null) return const [];
  for (final m in legales) {
    final medio = a.play(m);
    if (medio.isLegal(ultima) && _iguales(medio.play(ultima), b)) return [(antes: a, jugada: m), (antes: medio, jugada: ultima)];
  }
  return const [];
}

/// Casilla de la pieza que se captura. Al paso no es la de destino.
Square? casillaCapturada(Position p, NormalMove m) => esEnroque(p, m)
    ? null
    : p.board.pieceAt(m.to) != null
    ? m.to
    : p.board.roleAt(m.from) == Role.pawn && m.from.file != m.to.file
    ? Square.fromCoords(m.to.file, m.from.rank)
    : null;

/// Lo que ocurre con una jugada, de lo más importante a lo menos: así se elige el sonido.
List<Efecto> efectosDe(Position antes, NormalMove m) {
  final d = antes.play(m);
  return [
    if (d.isCheckmate) Efecto.mate else if (d.isGameOver) Efecto.tablas,
    if (m.promotion != null) Efecto.coronacion,
    if (d.isCheck && !d.isCheckmate) Efecto.jaque,
    if (esEnroque(antes, m)) Efecto.enroque,
    if (casillaCapturada(antes, m) != null) Efecto.captura,
    Efecto.movimiento,
  ];
}

/// Guion de la animación de una jugada. Los tiempos van en milisegundos.
class Escena {
  Escena._(this.despues);

  factory Escena(Tramo t, bool Function(Efecto) activo) {
    final (:antes, :jugada) = t;
    final e = Escena._(antes.play(jugada));
    final hay = efectosDe(antes, jugada).where(activo).toSet();
    final rey = e.despues.board.kingOf(e.despues.turn);
    final corto = esEnroque(antes, jugada);
    if (hay.contains(corto ? Efecto.enroque : Efecto.movimiento)) {
      e.viajes.addAll(_viajes(antes, jugada));
      e.llegada = corto ? 280 : 200;
    }
    e.duracion = e.llegada;
    void hasta(int ms) => e.duracion = max(e.duracion, ms);
    if (hay.contains(Efecto.captura)) {
      final q = casillaCapturada(antes, jugada)!;
      e.captura = (antes.board.pieceAt(q)!, q);
      hasta(e.golpe + 260);
    }
    if (hay.contains(Efecto.coronacion)) {
      e.corona = jugada.to;
      hasta(e.llegada + 350);
    }
    if (hay.contains(Efecto.jaque)) {
      e.jaque = rey;
      hasta(e.llegada + 700);
    }
    if (hay.contains(Efecto.mate)) {
      e.mate = rey;
      hasta(e.llegada + 1200);
    }
    if (hay.contains(Efecto.tablas)) {
      e.tablas = [for (final s in Side.values) ?e.despues.board.kingOf(s)];
      hasta(e.llegada + 700);
    }
    return e;
  }

  /// La pieza vuelve al retroceder una jugada.
  factory Escena.atras(Tramo t) => Escena._(t.antes)
    ..viajes.addAll([for (final (p, de, a) in _viajes(t.antes, t.jugada)) (p, a, de)])
    ..llegada = 200
    ..duracion = 200;

  static List<(Piece, Square, Square)> _viajes(Position p, NormalMove m) => [
    (p.board.pieceAt(m.from)!, m.from, destinoReal(p, m)),
    if (esEnroque(p, m)) (p.board.pieceAt(m.to)!, m.to, Square.fromCoords(m.to.file > m.from.file ? File.f : File.d, m.from.rank)),
  ];

  final Position despues;
  final viajes = <(Piece, Square, Square)>[];
  (Piece, Square)? captura;
  Square? corona, jaque, mate;
  List<Square> tablas = const [];

  /// Cuándo llega la pieza y cuánto dura todo.
  int llegada = 0, duracion = 0;

  /// La capturada empieza a deshacerse poco antes de que la toquen.
  int get golpe => (llegada * .6).round();

  bool viaja(Square q, double ms) => ms < llegada && viajes.any((v) => v.$3 == q);

  /// Giro del rey, en radianes.
  double giro(Square q, double ms) {
    final t = ms - llegada;
    if (q == mate) return Curves.bounceOut.transform((t / 500).clamp(0, 1)) * pi / 2;
    if (tablas.contains(q)) return sin((t / 700).clamp(0, 1) * pi) * .38;
    return 0;
  }

  double escala(Square q, double ms) => q == corona ? Curves.easeOutBack.transform(((ms - llegada) / 300).clamp(0, 1)) * .6 + .4 : 1;

  /// Color que tiñe la casilla, o nulo.
  Color? luz(Square q, double ms) {
    final t = ms - llegada;
    if (t < 0) return null;
    if (q == corona) return colorOro.withValues(alpha: 1 - (t / 350).clamp(0, 1));
    if (q == jaque) return colorPeligro.withValues(alpha: .9 * pow(sin(t / 700 * 2 * pi), 2));
    if (mate case final m?) return q == m ? colorPeligro.withValues(alpha: .85 * (1 - (t / 1200).clamp(0, 1))) : ola(m, q, t, colorPeligro);
    return null;
  }
}

/// Onda de casillas que se aleja de [centro].
Color? ola(Square centro, Square q, double ms, Color color) {
  final d = max((centro.file - q.file).abs(), (centro.rank - q.rank).abs());
  final t = (ms - d * 70) / 320;
  return t <= 0 || t >= 1 ? null : color.withValues(alpha: sin(t * pi) * (.8 - d * .06));
}

/// Número fijo entre 0 y 1 para [i]: parece al azar y siempre es igual.
double _azar(int i) {
  final x = sin(i * 12.9898 + 4.1) * 43758.5453;
  return x - x.floorToDouble();
}

/// Una pieza que se deshace en píxeles. [avance] va de 0 a 1.
class PiezaDeshecha extends StatefulWidget {
  const PiezaDeshecha(this.pieza, {super.key, required this.avance});
  final Piece pieza;
  final double avance;
  @override
  State<PiezaDeshecha> createState() => _PiezaDeshechaState();
}

class _PiezaDeshechaState extends State<PiezaDeshecha> {
  ImageStream? _flujo;
  ImageInfo? _imagen;
  late final _oyente = ImageStreamListener((i, _) {
    _imagen?.dispose();
    _imagen = i;
    if (mounted) setState(() {});
  }, onError: (_, _) {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_flujo != null) return;
    _flujo = AssetImage(rutaPieza(widget.pieza)).resolve(createLocalImageConfiguration(context))..addListener(_oyente);
  }

  @override
  void dispose() {
    _flujo?.removeListener(_oyente);
    _imagen?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.infinite, painter: _imagen == null ? null : _Pixeles(_imagen!.image, widget.avance));
}

class _Pixeles extends CustomPainter {
  const _Pixeles(this.imagen, this.t);
  final ui.Image imagen;
  final double t;
  static const _n = 8;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..color = Colors.black.withValues(alpha: (1.4 * (1 - t)).clamp(0, 1));
    final trozo = imagen.width / _n, lado = s.width / _n;
    for (var i = 0; i < _n * _n; i++) {
      final x = i % _n, y = i ~/ _n;
      final dx = (x - 3.5 + (_azar(i) - .5) * 5) * lado * .32 * t, dy = ((y - 5) * .3 + (_azar(i + 64) - .5) * 1.6 + 2.6 * t) * lado * t;
      final centro = Offset((x + .5) * lado + dx, (y + .5) * lado + dy);
      c.drawImageRect(imagen, Rect.fromLTWH(x * trozo, y * trozo, trozo, trozo), Rect.fromCenter(center: centro, width: lado * (1 - .55 * t), height: lado * (1 - .55 * t)), p);
    }
  }

  @override
  bool shouldRepaint(_Pixeles v) => v.t != t || v.imagen != imagen;
}

/// Arma el tablero al abrir una partida o un ejercicio: llueven las casillas y luego caen las piezas.
/// Dura unos 2 s, se salta con un toque y solo ocurre una vez por cada objeto [partida].
class ArmarTablero extends StatefulWidget {
  const ArmarTablero({super.key, required this.partida, required this.child});

  /// La partida, la sesión o cualquier objeto propio (no un texto ni un número).
  final Object partida;
  final Tablero child;
  static const duracion = Duration(milliseconds: 2000);
  @override
  State<ArmarTablero> createState() => _ArmarTableroState();
}

class _ArmarTableroState extends State<ArmarTablero> with SingleTickerProviderStateMixin {
  static final _armadas = Expando<bool>();
  late final _anim = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve, duration: ArmarTablero.duracion)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() {});
    });

  void _mirar() {
    if (_armadas[widget.partida] ?? false) return;
    if (!seMueve(context, Efecto.lluvia)) return;
    _armadas[widget.partida] = true;
    if (!widget.child.mudo) Sonido.tocar(Ambito.prefs(context), const [Efecto.lluvia]);
    _anim.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mirar();
  }

  @override
  void didUpdateWidget(ArmarTablero v) {
    super.didUpdateWidget(v);
    if (!identical(v.partida, widget.partida)) {
      _anim.stop();
      _mirar();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Opacity(opacity: _anim.isAnimating ? 0 : 1, alwaysIncludeSemantics: true, child: widget.child),
      if (_anim.isAnimating)
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('lluvia'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => setState(_anim.stop),
            child: ExcludeSemantics(child: ClipRect(child: LayoutBuilder(builder: (context, c) => AnimatedBuilder(animation: _anim, builder: (context, _) => _lluvia(context, c.maxWidth / 8))))),
          ),
        ),
    ],
  );

  Widget _lluvia(BuildContext context, double lado) {
    final t = widget.child, ms = _anim.value * ArmarTablero.duracion.inMilliseconds;
    final estilo = t.estilo ?? Ambito.prefs(context).tablero;
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _Lluvia(ms, coloresTablero(estilo), t.girado))),
        for (final (q, pieza) in t.posicion.board.pieces)
          if (_caida(ms, 1350 + _azar(q + 99) * 300, 330) case final y when y > 0)
            Positioned.fromRect(rect: rectDe(q, lado, t.girado).translate(0, (y - 1) * lado * 4), child: Opacity(opacity: y.clamp(0, 1), child: DibujoPieza(pieza, estilo: estilo))),
      ],
    );
  }
}

/// De 0 (arriba) a 1 (en su sitio), con un rebote pequeño.
double _caida(double ms, double desde, double dura) => Curves.bounceOut.transform(((ms - desde) / dura).clamp(0, 1));

class _Lluvia extends CustomPainter {
  const _Lluvia(this.ms, this.colores, this.girado);
  final double ms;
  final (Color, Color) colores;
  final bool girado;
  @override
  void paint(Canvas c, Size s) {
    final lado = s.width / 8;
    for (final q in Square.values) {
      // Las filas de abajo caen primero.
      final r = rectDe(q, lado, girado), fila = 7 - (r.top / lado).round();
      final y = _caida(ms, fila * 95 + _azar(q) * 330, 380);
      if (y > 0) c.drawRect(r.translate(0, (y - 1) * s.height), Paint()..isAntiAlias = false..color = (q.file + q.rank).isOdd ? colores.$1 : colores.$2);
    }
  }

  @override
  bool shouldRepaint(_Lluvia v) => v.ms != ms || v.colores != colores;
}

/// Nieve camina hasta la casilla de hoy y la pinta de azul. Se salta con un toque.
class PintarDia extends StatefulWidget {
  const PintarDia({super.key, required this.hoy, this.hechos = const [], this.alTerminar, this.mudo = false});
  final DateTime hoy;

  /// Otros días entrenados; solo se muestran los de esta semana.
  final Iterable<DateTime> hechos;
  final VoidCallback? alTerminar;
  final bool mudo;
  @override
  State<PintarDia> createState() => _PintarDiaState();
}

class _PintarDiaState extends State<PintarDia> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve, duration: const Duration(milliseconds: 1700));
  var _empezado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_empezado) return;
    _empezado = true;
    if (!widget.mudo) Sonido.tocar(Ambito.prefs(context), const [Efecto.dia]);
    _anim.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.alTerminar?.call();
    });
    if (seMueve(context, Efecto.dia)) {
      _anim.forward();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _anim.value = 1;
      });
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context), h = widget.hoy;
    final lunes = DateTime(h.year, h.month, h.day - (h.weekday - 1));
    final hechos = {for (final d in widget.hechos) DateTime(d.year, d.month, d.day)};
    return Semantics(
      container: true,
      liveRegion: true,
      excludeSemantics: true,
      label: trf('Nieve pinta de azul el día de hoy, {0}.', [diaMes(h)]),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          if (_anim.isAnimating) _anim.value = 1;
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AspectRatio(
            aspectRatio: 7 / 2.6,
            child: LayoutBuilder(
              builder: (context, c) {
                final lado = c.maxWidth / 7;
                return AnimatedBuilder(
                  animation: _anim,
                  builder: (context, _) {
                    final v = _anim.value, camino = (v / .5).clamp(0.0, 1.0), pintura = ((v - .5) / .4).clamp(0.0, 1.0);
                    final salto = camino < 1 ? sin(camino * pi * 6).abs() * .1 : sin((pintura * 2).clamp(0, 1) * pi) * .28;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (var i = 0; i < 7; i++) ...[
                          Positioned(left: i * lado, top: 0, width: lado, height: lado * .5, child: _texto(tr('LMXJVSD')[i], p.tinta, .3, lado)),
                          _dia(p, i, DateTime(lunes.year, lunes.month, lunes.day + i), hechos, pintura, lado),
                        ],
                        Positioned(left: (camino * h.weekday - 1.05) * lado, top: (1.32 - salto) * lado, width: lado * 1.1, height: lado * 1.28, child: const Pixel('nieve/sprite', tamano: double.infinity)),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _texto(String t, Color color, double alto, double lado) => Center(child: Text(t, textScaler: TextScaler.noScaling, style: TextStyle(fontSize: lado * alto, height: 1, fontWeight: FontWeight.w700, color: color)));

  Widget _dia(Paleta p, int i, DateTime d, Set<DateTime> hechos, double pintura, double lado) {
    final hoy = i == widget.hoy.weekday - 1;
    final azul = i.isEven ? p.hecho : Color.lerp(p.hecho, Colors.black, .14)!;
    final libre = i.isEven ? p.crema : Color.lerp(p.crema, p.tinta, .1)!;
    final pintado = hoy ? pintura : hechos.contains(d) ? 1.0 : 0.0;
    return Positioned(
      left: i * lado,
      top: lado * .5,
      width: lado,
      height: lado,
      child: CustomPaint(
        painter: _Pintura(pintado, azul, libre),
        foregroundPainter: _Marco(hoy ? colorOro : p.tinta, hoy ? 3 : 1),
        child: _texto('${d.day}', pintado > .5 ? Colors.white : p.tinta, .36, lado),
      ),
    );
  }
}

/// Casilla que se llena de azul por píxeles, como con una brocha.
class _Pintura extends CustomPainter {
  const _Pintura(this.t, this.azul, this.libre);
  final double t;
  final Color azul, libre;
  static const _n = 10;
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = t >= 1 ? azul : libre);
    if (t <= 0 || t >= 1) return;
    final a = s.width / _n, p = Paint()..isAntiAlias = false..color = azul;
    for (var i = 0; i < _n * _n; i++) {
      if ((i ~/ _n) / _n * .7 + _azar(i) * .3 < t) c.drawRect(Rect.fromLTWH(i % _n * a, (_n - 1 - i ~/ _n) * a, a, a), p);
    }
  }

  @override
  bool shouldRepaint(_Pintura v) => v.t != t || v.azul != azul || v.libre != libre;
}

class _Marco extends CustomPainter {
  const _Marco(this.color, this.ancho);
  final Color color;
  final double ancho;
  @override
  void paint(Canvas c, Size s) => c.drawRect((Offset.zero & s).deflate(ancho / 2), Paint()..style = PaintingStyle.stroke..strokeWidth = ancho..color = color);
  @override
  bool shouldRepaint(_Marco v) => v.color != color || v.ancho != ancho;
}

/// Posición y jugada con las que se enseña cada efecto.
const muestras = {
  Efecto.movimiento: ('4k3/8/8/8/8/8/4P3/4K3 w - - 0 1', 'e2e4'),
  Efecto.captura: ('4k3/8/8/3p4/8/4N3/5PPP/4K3 w - - 0 1', 'e3d5'),
  Efecto.jaque: ('4k3/8/8/8/8/8/8/R3K3 w - - 0 1', 'a1a8'),
  Efecto.mate: ('6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', 'a1a8'),
  Efecto.enroque: ('4k3/8/8/8/8/8/5PPP/4K2R w K - 0 1', 'e1g1'),
  Efecto.coronacion: ('8/P7/8/4k3/8/8/8/4K3 w - - 0 1', 'a7a8q'),
  Efecto.tablas: ('7k/8/6K1/8/8/8/5Q2/8 w - - 0 1', 'f2f7'),
  Efecto.acierto: ('4k3/8/8/8/8/8/4P3/4K3 w - - 0 1', 'e2e4'),
  Efecto.error: ('4k3/8/8/8/8/8/4P3/4K3 w - - 0 1', 'e2e4'),
};

/// Enseña [efecto] una vez en un tablero pequeño y en silencio. Con otra clave, se repite.
class MuestraEfecto extends StatefulWidget {
  const MuestraEfecto(this.efecto, {super.key});
  final Efecto efecto;
  @override
  State<MuestraEfecto> createState() => _MuestraEfectoState();
}

class _MuestraEfectoState extends State<MuestraEfecto> {
  final _control = ControlTablero();
  late var _posicion = switch (muestras[widget.efecto]) {
    (final fen, _) => posicionDesdeFen(fen),
    null => Chess.initial as Position,
  };

  @override
  void initState() {
    super.initState();
    final m = switch (muestras[widget.efecto]) {
      (_, final uci) => leerUci(_posicion, uci)!,
      null => null,
    };
    if (m == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.efecto == Efecto.error) return _control.error(m);
      setState(() => _posicion = _posicion.play(m));
      if (widget.efecto == Efecto.acierto) _control.acierto(m.to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Tablero(posicion: _posicion, control: _control, mudo: true, coordenadas: false);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: switch (widget.efecto) {
          Efecto.dia => PintarDia(hoy: Ambito.de(context).ahora(), mudo: true),
          Efecto.lluvia => ArmarTablero(partida: _control, child: t),
          _ => t,
        },
      ),
    );
  }
}
