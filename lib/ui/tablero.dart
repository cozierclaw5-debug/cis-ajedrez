import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/notacion.dart';
import '../app.dart';
import '../datos/preferencias.dart';
import 'dibujo.dart';
import 'efectos.dart';
import 'pixel.dart';
import 'sonido.dart';
import '../idioma/idioma.dart';

/// Acierto, error y espera de un [Tablero]. Sin tablero a la vista, no hace nada.
class ControlTablero {
  _TableroState? _estado;

  /// Ola de casillas desde [desde]; si es nula, desde el destino de la última jugada.
  void acierto([Square? desde]) => _estado?._acertar(desde);

  /// La pieza de [m] vuelve a su sitio con un temblor breve. La posición no cambia.
  void error(NormalMove m) => _estado?._errar(m);

  /// Espera a que termine, o se salte, la animación de la jugada que se acaba de hacer.
  Future<void> reposo() async {
    if (_estado == null) return;
    await WidgetsBinding.instance.endOfFrame;
    await _estado?._fin?.future;
  }
}

/// Tablero con piezas propias. Si [alMover] no es nulo, admite jugadas legales tocando origen y destino.
/// Al cambiar [posicion] por una jugada, la anima y suena; ninguna animación impide jugar y un toque las salta.
class Tablero extends StatefulWidget {
  const Tablero({super.key, required this.posicion, this.alMover, this.ultima, this.girado = false, this.estilo, this.coordenadas = true, this.control, this.mudo = false, this.marcas = const {}, this.pizarra, this.flechas = const []});
  final Position posicion;
  final void Function(List<NormalMove> opciones)? alMover;
  final NormalMove? ultima;

  /// Muestra el tablero desde el lado de las negras.
  final bool girado;

  /// Nulo: el que eligió la persona.
  final EstiloTablero? estilo;
  final bool coordenadas;
  final ControlTablero? control;

  /// Sin sonidos, por ejemplo en las muestras.
  final bool mudo;

  /// Casillas teñidas de un color, debajo de las piezas.
  final Map<Square, Color> marcas;

  /// Flechas y marcas de la persona. Sin ella no se puede dibujar.
  final Pizarra? pizarra;

  /// Las del motor, debajo de las de la persona.
  final List<FlechaMotor> flechas;
  @override
  State<Tablero> createState() => _TableroState();
}

class _TableroState extends State<Tablero> with TickerProviderStateMixin {
  Square? _origen;

  /// Casilla de la pieza que se está arrastrando.
  Square? _arrastrada;

  /// Jugadas que faltan por animar. La primera está en marcha.
  final _escenas = <Escena>[];
  Completer<void>? _fin;
  late final _jugada = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve)..addStatusListener(_alCompletar);

  /// Acierto o error, que pueden coincidir con una jugada.
  late final _aviso = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(_quitarAviso);
    });
  Square? _acierto;
  NormalMove? _error;

  Escena? get _escena => _escenas.firstOrNull;
  double get _ms => _jugada.value * (_escena?.duracion ?? 0);
  double get _msAviso => _aviso.value * _aviso.duration!.inMilliseconds;

  @override
  void initState() {
    super.initState();
    widget.control?._estado = this;
    if (!widget.mudo) Sonido.preparar(Ambito.prefs(context));
  }

  @override
  void didUpdateWidget(Tablero v) {
    super.didUpdateWidget(v);
    if (v.control != widget.control) {
      if (v.control?._estado == this) v.control!._estado = null;
      widget.control?._estado = this;
    }
    final cambia = v.posicion != widget.posicion;
    if (cambia || widget.alMover == null) _origen = null;
    if (cambia) _animar(v);
  }

  @override
  void dispose() {
    if (widget.control?._estado == this) widget.control!._estado = null;
    _fin?.complete();
    _jugada.dispose();
    _aviso.dispose();
    super.dispose();
  }

  void _animar(Tablero v) {
    _terminar();
    final tramos = transicion(v.posicion, widget.posicion, widget.ultima);
    final atras = tramos.isEmpty && v.posicion.turn != widget.posicion.turn ? transicion(widget.posicion, v.posicion, v.ultima) : const <Tramo>[];
    if (tramos.isEmpty && atras.isEmpty) return;
    _escenas.addAll([
      for (final t in tramos) Escena(t, (e) => seMueve(context, e)),
      if (atras.isNotEmpty && seMueve(context, Efecto.movimiento)) Escena.atras(atras.single),
    ]);
    // La respuesta no espera a que acaben los adornos de la primera jugada.
    if (_escenas.length == 2) _escenas.first.duracion = min(_escenas.first.duracion, 380);
    _sonidos = [for (final t in tramos) efectosDe(t.antes, t.jugada), if (atras.isNotEmpty) const [Efecto.movimiento]];
    if (_escenas.every((e) => e.duracion == 0)) {
      _escenas.clear();
      _sonar(_sonidos.last);
      return;
    }
    _fin = Completer();
    _empezar();
  }

  var _sonidos = const <List<Efecto>>[];

  void _sonar(List<Efecto> efectos) {
    if (!widget.mudo) Sonido.tocar(Ambito.prefs(context), efectos);
  }

  void _empezar() {
    _sonar(_sonidos[_sonidos.length - _escenas.length]);
    _jugada
      ..duration = Duration(milliseconds: max(1, _escena!.duracion))
      ..forward(from: 0);
  }

  void _alCompletar(AnimationStatus s) {
    if (s != AnimationStatus.completed || _escenas.isEmpty) return;
    setState(() {
      if (_escenas.length == 1) return _terminar();
      _escenas.removeAt(0);
      _empezar();
    });
  }

  void _terminar() {
    _jugada.stop();
    _escenas.clear();
    _fin?.complete();
    _fin = null;
  }

  void _quitarAviso() {
    _aviso.stop();
    _acierto = null;
    _error = null;
  }

  void _saltar() {
    if (_escenas.isEmpty && _acierto == null && _error == null) return;
    setState(() {
      _terminar();
      _quitarAviso();
    });
  }

  void _avisar(Efecto e, int ms, VoidCallback poner) {
    _sonar([e]);
    if (!seMueve(context, e)) return;
    setState(() {
      _quitarAviso();
      poner();
      _aviso
        ..duration = Duration(milliseconds: ms)
        ..forward(from: 0);
    });
  }

  void _acertar(Square? desde) => _avisar(Efecto.acierto, 800, () => _acierto = desde ?? widget.ultima?.to ?? widget.posicion.board.kingOf(widget.posicion.turn));
  void _errar(NormalMove m) => _avisar(Efecto.error, 400, () => _error = m);

  void _tocar(Square q) {
    final p = widget.posicion;
    final o = _origen;
    if (o != null) {
      final m = jugadasLegales(p).where((m) => m.from == o && destinoReal(p, m) == q).toList();
      if (m.isNotEmpty) {
        setState(() => _origen = null);
        widget.alMover!(m);
        return;
      }
    }
    setState(() => _origen = q != o && p.board.pieceAt(q)?.color == p.turn ? q : null);
  }

  EstiloTablero get _estilo => widget.estilo ?? Ambito.prefs(context).tablero;

  /// Color añadido a una casilla en este instante.
  Color? _luz(Square q) => switch ((_acierto, _escena)) {
    (final Square a, _) when ola(a, q, _msAviso, colorOro) != null => ola(a, q, _msAviso, colorOro),
    (_, final Escena e) => e.luz(q, _ms),
    _ => null,
  };

  @override
  Widget build(BuildContext context) => widget.pizarra == null
      ? _cuerpo(const [])
      : ConPizarra(widget.pizarra!, posicion: widget.posicion, girado: widget.girado, tablero: _cuerpo);

  Widget _cuerpo(List<Trazo> trazos) {
    final p = widget.posicion;
    const marca = Color(0xffb07d12);
    final destinos = _origen == null ? const <Square>{} : {for (final m in jugadasLegales(p)) if (m.from == _origen) destinoReal(p, m)};
    return Listener(
      onPointerDown: (_) => _saltar(),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            CustomPaint(painter: _Casillas(coloresTablero(_estilo), widget.girado, {...widget.marcas, for (final t in trazos) if (t.llena) t.a: t.color.withValues(alpha: .7)}, _luz, Listenable.merge([_jugada, _aviso]))),
            Column(
              children: [
                for (final fila in widget.girado ? const [0, 1, 2, 3, 4, 5, 6, 7] : const [7, 6, 5, 4, 3, 2, 1, 0])
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final col in widget.girado ? const [7, 6, 5, 4, 3, 2, 1, 0] : const [0, 1, 2, 3, 4, 5, 6, 7]) Expanded(child: _casilla(p, Square(fila * 8 + col), marca, destinos)),
                      ],
                    ),
                  ),
              ],
            ),
            if (widget.flechas.isNotEmpty && _escena == null) IgnorePointer(child: CustomPaint(painter: PintorMotor(widget.flechas, widget.girado))),
            if (trazos.any((t) => !t.llena)) IgnorePointer(child: CustomPaint(painter: PintorTrazos(trazos, widget.girado))),
            if (_escena != null || _error != null)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: LayoutBuilder(builder: (context, c) => AnimatedBuilder(animation: Listenable.merge([_jugada, _aviso]), builder: (context, _) => _enMarcha(c.maxWidth / 8))),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Piezas que están fuera de su casilla: la que viaja, la que se deshace y la que vuelve por un error.
  Widget _enMarcha(double lado) {
    Rect en(Square q) => rectDe(q, lado, widget.girado);
    final e = _escena, ms = _ms, x = _error;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (e?.captura case (final pieza, final q))
          Positioned.fromRect(
            rect: en(q),
            child: ms < e!.golpe ? DibujoPieza(pieza, estilo: _estilo) : PiezaDeshecha(pieza, avance: ((ms - e.golpe) / 260).clamp(0, 1)),
          ),
        if (e != null && ms < e.llegada)
          for (final (pieza, de, a) in e.viajes) Positioned.fromRect(rect: Rect.lerp(en(de), en(a), Curves.easeInOutCubic.transform(ms / e.llegada))!, child: DibujoPieza(pieza, estilo: _estilo)),
        if (x != null && widget.posicion.board.pieceAt(x.from) != null)
          Positioned.fromRect(
            rect: Rect.lerp(en(destinoReal(widget.posicion, x)), en(x.from), Curves.easeOut.transform((_msAviso / 180).clamp(0, 1)))!.translate(_msAviso < 180 ? 0 : sin((_msAviso - 180) / 220 * 6 * pi) * lado * .09 * (400 - _msAviso) / 220, 0),
            child: DibujoPieza(widget.posicion.board.pieceAt(x.from)!, estilo: _estilo),
          ),
      ],
    );
  }

  /// La pieza en su casilla, con lo que le toque de la animación.
  Widget _pieza(Square q, Piece pieza) {
    final dibujo = DibujoPieza(pieza, estilo: _estilo), e = _escena;
    if (_error?.from == q) return const SizedBox();
    if (e == null) {
      // El rey con mate se queda caído.
      final p = widget.posicion;
      return pieza.role == Role.king && pieza.color == p.turn && p.isCheckmate && seMueve(context, Efecto.mate) ? Transform.rotate(angle: pi / 2, child: dibujo) : dibujo;
    }
    if (!e.viajes.any((v) => v.$3 == q) && q != e.corona && q != e.mate && !e.tablas.contains(q)) return dibujo;
    return AnimatedBuilder(
      animation: _jugada,
      child: dibujo,
      builder: (_, hijo) => e.viaja(q, _ms) ? const SizedBox() : Transform.rotate(angle: e.giro(q, _ms), child: Transform.scale(scale: e.escala(q, _ms), child: hijo)),
    );
  }

  Widget _casilla(Position p, Square q, Color marca, Set<Square> destinos) {
    final pieza = p.board.pieceAt(q);
    // Lo que se ve puede ir una jugada por detrás; lo que se dice y se toca, nunca.
    final vista = (_escena?.despues ?? p).board.pieceAt(q);
    final u = widget.ultima;
    final bordes = q == _origen || u != null && (q == u.from || q == u.to);
    final nombre = pieza == null
        ? tr('vacía')
        : ingles
        ? '${pieza.color == Side.white ? 'white' : 'black'} ${pieza.role.name}'
        : '${nombresPieza[pieza.role]} ${pieza.color == Side.white ? 'blanco' : 'negro'}'.replaceAllMapped(RegExp(r'(dama|torre) (blanc|negr)o'), (m) => '${m[1]} ${m[2]}a');
    final casilla = Semantics(
      label: '${q.name}, $nombre${destinos.contains(q) ? ', ${tr('jugada posible')}' : ''}',
      button: widget.alMover != null,
      selected: q == _origen,
      excludeSemantics: true,
      onTap: widget.alMover == null ? null : () => _tocar(q),
      child: GestureDetector(
        key: ValueKey('casilla-${q.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.alMover == null ? null : () => _tocar(q),
        child: DecoratedBox(
          decoration: BoxDecoration(border: bordes ? Border.all(color: marca, width: 3) : null),
          child: LayoutBuilder(
            builder: (_, c) => Stack(
              fit: StackFit.expand,
              children: [
                if (vista != null && q != _arrastrada) _pieza(q, vista),
                if (destinos.contains(q))
                  Center(
                    child: Container(
                      width: c.maxWidth * .32,
                      height: c.maxWidth * .32,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: marca, border: Border.all(color: Colors.white, width: 1.5)),
                    ),
                  ),
                if (widget.coordenadas && q.file == (widget.girado ? 7 : 0)) Positioned(left: 2, top: 0, child: _coord('${q.rank + 1}', c.maxWidth)),
                if (widget.coordenadas && q.rank == (widget.girado ? 7 : 0)) Positioned(right: 2, bottom: 0, child: _coord('abcdefgh'[q.file], c.maxWidth)),
              ],
            ),
          ),
        ),
      ),
    );
    return _arrastrable(p, q, casilla);
  }

  /// La casilla admite además arrastrar: recibe una pieza y, si la suya puede mover, deja llevársela.
  Widget _arrastrable(Position p, Square q, Widget casilla) {
    if (widget.alMover == null) return casilla;
    final pieza = p.board.pieceAt(q);
    // Con el lápiz encendido, el dedo dibuja.
    final mueve = pieza?.color == p.turn && !(widget.pizarra?.encendida ?? false);
    return DragTarget<Square>(
      onAcceptWithDetails: (d) {
        if (d.data == q) return;
        _origen = d.data;
        _tocar(q);
      },
      builder: (_, _, _) => !mueve
          ? casilla
          : LayoutBuilder(
              builder: (_, c) => Draggable<Square>(
                data: q,
                maxSimultaneousDrags: 1,
                dragAnchorStrategy: pointerDragAnchorStrategy,
                // La pieza va un poco por encima del dedo, para verla.
                feedback: FractionalTranslation(
                  translation: const Offset(-.5, -.8),
                  child: SizedBox.square(dimension: c.maxWidth * 1.3, child: DibujoPieza(pieza!, estilo: _estilo)),
                ),
                onDragStarted: () => setState(() => _origen = _arrastrada = q),
                onDragEnd: (_) => mounted ? setState(() => _arrastrada = null) : null,
                child: casilla,
              ),
            ),
    );
  }

  /// Con un fondo claro propio: encima de una pieza oscura la letra no se leía.
  Widget _coord(String t, double lado) => ColoredBox(
    color: const Color(0xd9f4ead8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: Text(t, textScaler: TextScaler.noScaling, style: TextStyle(height: 1.1, fontSize: (lado * .22).clamp(8, 14), fontWeight: FontWeight.w700, color: const Color(0xff1d1d1b))),
    ),
  );
}

/// Lugar de una casilla en un tablero de casillas de [lado].
Rect rectDe(Square q, double lado, bool girado) => Rect.fromLTWH((girado ? 7 - q.file : q.file) * lado, (girado ? q.rank : 7 - q.rank) * lado, lado, lado);

/// Fondo del tablero, con las marcas y la luz de los efectos.
class _Casillas extends CustomPainter {
  _Casillas(this.colores, this.girado, this.marcas, this.luz, Listenable reloj) : super(repaint: reloj);
  final (Color, Color) colores;
  final bool girado;
  final Map<Square, Color> marcas;
  final Color? Function(Square) luz;
  @override
  void paint(Canvas c, Size s) {
    for (final q in Square.values) {
      var color = (q.file + q.rank).isOdd ? colores.$1 : colores.$2;
      for (final x in [marcas[q], luz(q)]) {
        if (x != null) color = Color.alphaBlend(x, color);
      }
      c.drawRect(rectDe(q, s.width / 8, girado), Paint()..isAntiAlias = false..color = color);
    }
  }

  @override
  bool shouldRepaint(_Casillas v) => true;
}

/// Casilla clara y oscura de cada estilo.
(Color, Color) coloresTablero(EstiloTablero e) => switch (e) {
  EstiloTablero.siames => (const Color(0xfff3eadb), const Color(0xff7d95ad)),
  EstiloTablero.atardecer => (const Color(0xfff6e3c5), const Color(0xffc8714b)),
  EstiloTablero.bosque => (const Color(0xfff0e4c3), const Color(0xff8a9a5b)),
  EstiloTablero.libro => (const Color(0xffffffff), const Color(0xffc9c9c9)),
};

/// Dibujo pixelado de una pieza.
String rutaPieza(Piece p) => 'assets/pixel/piezas/${_nombre(p)}.png';
String _nombre(Piece p) => '${p.color == Side.white ? 'w' : 'b'}${p.role.letter}';

/// Una pieza: pixelada, o con el dibujo de los diagramas impresos.
class DibujoPieza extends StatelessWidget {
  const DibujoPieza(this.pieza, {super.key, required this.estilo});
  final Piece pieza;
  final EstiloTablero estilo;
  @override
  Widget build(BuildContext context) {
    final n = _nombre(pieza);
    return estilo == EstiloTablero.libro
        ? SvgPicture.asset('assets/piezas/libro/$n.svg')
        : Padding(padding: const EdgeInsets.all(1), child: Pixel('piezas/$n', tamano: double.infinity));
  }
}
