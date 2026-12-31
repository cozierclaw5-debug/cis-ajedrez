import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/juego.dart';
import 'jugar.dart';
import '../entreno/camino.dart';
import '../entreno/puertas.dart';
import 'camino.dart';
import '../ajedrez/explicacion.dart' show mayuscula;
import '../ajedrez/huellas.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/repaso.dart';
import '../app.dart';
import '../datos/preferencias.dart';
import '../entreno/libro.dart';
import '../ui/comunes.dart';
import '../ui/dibujo.dart';
import '../ui/huella.dart';
import '../ui/tablero.dart';
import '../ui/tema.dart';
import 'ejercicio.dart' show abrirSerie;

/// Los dos bandos, iguales de día y de noche: representan el color de las piezas.
const colorBlancas = Color(0xfff4efe4), colorNegras = Color(0xff2b2420);
// Comprobados sobre los dos fondos: contraste de 3:1 o más y distinguibles con daltonismo.
const _colorActual = Color(0xff3f78b5), _colorGrave = Color(0xffd1432f);

/// Barra vertical junto al tablero. La parte clara crece con la probabilidad de ganar de las blancas.
class BarraVentaja extends StatelessWidget {
  const BarraVentaja({super.key, required this.puntos, this.breve, this.descripcion, this.girado = false});

  /// De 0 a 100, desde las blancas.
  final double puntos;

  /// Cifra corta. Nula si la posición aún no tiene evaluación: la barra se ve atenuada.
  final String? breve;
  final String? descripcion;
  final bool girado;
  static const ancho = 30.0;

  @override
  Widget build(BuildContext context) {
    final quieta = MediaQuery.disableAnimationsOf(context) || !Ambito.prefs(context).anima(Efecto.movimiento);
    final ganan = puntos >= 50;
    return Semantics(
      label: trf('Ventaja: {0}', [descripcion ?? tr('Sin evaluar')]),
      excludeSemantics: true,
      child: Container(
        width: ancho,
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Paleta.de(context).tinta, width: 2),
        ),
        decoration: BoxDecoration(color: colorNegras, borderRadius: BorderRadius.circular(8)),
        child: AnimatedOpacity(
          opacity: breve == null ? .55 : 1,
          duration: quieta ? Duration.zero : const Duration(milliseconds: 200),
          child: TweenAnimationBuilder(
            tween: Tween(end: puntos),
            duration: quieta ? Duration.zero : const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, v, cifra) => Stack(
              fit: StackFit.expand,
              children: [
                FractionallySizedBox(alignment: girado ? Alignment.topCenter : Alignment.bottomCenter, heightFactor: v / 100, child: const ColoredBox(color: colorBlancas)),
                cifra!,
              ],
            ),
            child: Align(
              alignment: ganan == girado ? Alignment.topCenter : Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  breve ?? '',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: 11, height: 1, fontWeight: FontWeight.w700, color: ganan ? colorNegras : colorBlancas),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La partida entera: jugadas de izquierda a derecha y probabilidad de ganar de abajo (negras) arriba (blancas).
/// Es la misma escala y los mismos colores que [BarraVentaja]. Se toca o se arrastra para ir a una jugada.
class GraficoPartida extends StatefulWidget {
  const GraficoPartida({super.key, required this.puntos, required this.total, required this.indice, required this.alIr, required this.alto, this.repaso, this.amplio = false});

  /// Puede tener menos elementos que [total] mientras el repaso avanza.
  final List<double> puntos;
  final int total, indice;
  final void Function(int) alIr;
  final double alto;
  final Repaso? repaso;

  /// Con números de jugada y leyenda.
  final bool amplio;
  @override
  State<GraficoPartida> createState() => _GraficoPartidaState();
}

class _GraficoPartidaState extends State<GraficoPartida> {
  /// Jugada bajo el puntero del ratón.
  int? _sobre;

  int _en(double x, double ancho) => (x / ancho * (widget.total - 1)).round().clamp(0, widget.total - 1);

  String _describir(int i) {
    final r = widget.repaso;
    if (r == null) return trf('Jugada {0} de {1}', [i, widget.total - 1]);
    final valor = r.valores[i]?.cifra ?? tr('final de la partida');
    if (i == 0) return trf('Posición inicial, {0}', [valor]);
    final j = r.jugadas[i - 1];
    return '${j.texto}, $valor, ${j.titular.toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final w = widget;
    final i = (_sobre ?? w.indice).clamp(0, w.total - 1);
    void mover(int a) => w.alIr(a.clamp(0, w.total - 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hace de rótulo flotante: siempre en el mismo sitio, también sin ratón.
        if (w.repaso != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(_describir(i), style: t.textTheme.bodySmall!.copyWith(color: t.colorScheme.onSurface, fontWeight: FontWeight.w600))),
        Semantics(
          slider: true,
          label: tr('Gráfico de la partida, blancas arriba'),
          value: _describir(w.indice),
          increasedValue: _describir(min(w.indice + 1, w.total - 1)),
          decreasedValue: _describir(max(w.indice - 1, 0)),
          onIncrease: () => mover(w.indice + 1),
          onDecrease: () => mover(w.indice - 1),
          child: LayoutBuilder(
            builder: (context, c) => MouseRegion(
              cursor: SystemMouseCursors.click,
              onHover: (e) => setState(() => _sobre = _en(e.localPosition.dx, c.maxWidth)),
              onExit: (_) => setState(() => _sobre = null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => mover(_en(e.localPosition.dx, c.maxWidth)),
                onHorizontalDragUpdate: (e) => mover(_en(e.localPosition.dx, c.maxWidth)),
                child: CustomPaint(
                  size: Size(c.maxWidth, w.alto),
                  painter: _Dibujo(
                    puntos: w.puntos,
                    total: w.total,
                    indice: w.indice,
                    sobre: _sobre,
                    graves: [
                      for (final j in w.repaso?.jugadas ?? const <JugadaRepasada>[])
                        if (j.huella == Huella.vuelco) j.indice + 1,
                    ],
                    vacio: t.colorScheme.surfaceContainer,
                    tinta: Paleta.de(context).tinta,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (w.amplio && w.repaso != null) ...[_numeros(t), const SizedBox(height: 8), _leyenda(t)],
      ],
    );
  }

  Widget _numeros(ThemeData t) {
    final p = widget.repaso!.partida;
    // De 5 en 5 movimientos, o más en partidas largas.
    final paso = [5, 10, 20, 50, 100].firstWhere((n) => widget.total / 2 / n <= 8, orElse: () => 200);
    final escala = MediaQuery.textScalerOf(context).scale(13);
    return SizedBox(
      height: escala * 1.5,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 1; i < widget.total; i++)
              if (p.posiciones[i - 1] case final q when q.turn == Side.white && q.fullmoves % paso == 0 && c.maxWidth * (1 - i / (widget.total - 1)) > escala)
                Positioned(
                  left: c.maxWidth * i / (widget.total - 1) - 24,
                  width: 48,
                  child: Text('${q.fullmoves}', textAlign: TextAlign.center, style: t.textTheme.bodySmall!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                ),
          ],
        ),
      ),
    );
  }

  Widget _leyenda(ThemeData t) {
    Widget x(Color c, String s, {bool punto = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: punto ? BoxShape.circle : BoxShape.rectangle, border: punto ? null : Border.all(color: Paleta.de(context).tinta))),
        const SizedBox(width: 6),
        Text(s, style: t.textTheme.bodySmall),
      ],
    );
    return Wrap(spacing: 16, runSpacing: 4, children: [x(colorBlancas, tr('Blancas')), x(colorNegras, tr('Negras')), x(_colorGrave, tr('Vuelco'), punto: true)]);
  }
}

class _Dibujo extends CustomPainter {
  _Dibujo({required this.puntos, required this.total, required this.indice, required this.sobre, required this.graves, required this.vacio, required this.tinta});
  final List<double> puntos;
  final int total, indice;
  final int? sobre;
  final List<int> graves;
  final Color vacio, tinta;

  @override
  void paint(Canvas canvas, Size s) {
    final marco = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(10)).deflate(1);
    double x(int i) => total < 2 ? 0 : s.width * i / (total - 1);
    double y(int i) => s.height * (1 - puntos[i] / 100);
    canvas
      ..save()
      ..clipRRect(marco)
      ..drawPaint(Paint()..color = vacio);
    if (puntos.length > 1) {
      final fin = x(puntos.length - 1);
      final claro = Path()..moveTo(0, s.height);
      for (var i = 0; i < puntos.length; i++) {
        claro.lineTo(x(i), y(i));
      }
      claro
        ..lineTo(fin, s.height)
        ..close();
      canvas
        ..drawRect(Rect.fromLTRB(0, 0, fin, s.height), Paint()..color = colorNegras)
        ..drawPath(claro, Paint()..color = colorBlancas);
    }
    canvas.drawLine(Offset(0, s.height / 2), Offset(s.width, s.height / 2), Paint()..color = const Color(0xff8c8279));
    void vertical(int i, double ancho) => canvas.drawLine(
      Offset(x(i).clamp(2, s.width - 2), 0),
      Offset(x(i).clamp(2, s.width - 2), s.height),
      Paint()
        ..color = _colorActual
        ..strokeWidth = ancho,
    );
    if (sobre case final i?) vertical(i, 1);
    vertical(indice.clamp(0, max(total - 1, 0)), 3);
    for (final i in graves) {
      final c = Offset(x(i).clamp(8, s.width - 8), y(i).clamp(8, s.height - 8));
      canvas
        ..drawCircle(c, 6.5, Paint()..color = colorBlancas)
        ..drawCircle(c, 4.5, Paint()..color = _colorGrave);
    }
    canvas
      ..restore()
      ..drawRRect(
        marco,
        Paint()
          ..color = tinta
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_Dibujo a) => a.puntos != puntos || a.total != total || a.indice != indice || a.sobre != sobre || a.graves.length != graves.length || a.vacio != vacio || a.tinta != tinta;
}

/// Las tres mayores pérdidas, cada una para verla o practicarla. Sin [de], las de los dos bandos.
class MomentosClave extends StatelessWidget {
  const MomentosClave(this.repaso, {super.key, this.de, required this.alVer});
  final Repaso repaso;
  final Side? de;

  /// Recibe cuántas jugadas hay hechas tras ese momento.
  final void Function(int indice) alVer;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = repaso.momentos(de: de);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Titulo(tr(l.length == 3 ? 'Tres momentos clave' : 'Momentos clave')),
        if (l.isEmpty) Text(tr(repaso.valores.length <= 10 ? 'La partida fue muy corta para sacar conclusiones. Juegue unas jugadas más y la repasamos.' : 'No hubo grietas ni vuelcos. Buen trabajo.')),
        for (final j in l)
          DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.dividerTheme.color!))),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.only(right: 8), child: IconoHuella(j.huella, tamano: 20))),
                        TextSpan(text: '${j.texto}  ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: j.titular),
                        TextSpan(text: '\n${j.detalle}', style: t.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      TextButton(onPressed: () => alVer(j.indice + 1), child: Text(tr('Ver'), semanticsLabel: trf('Ver {0}', [j.texto]))),
                      // La tenía ganada y la dejó escapar: se puede volver a jugar desde ahí.
                      if (_ganada(j))
                        OutlinedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaJugar(desde: repaso.partida.posiciones[j.indice].fen, nivel: Nivel.cazadora.numero))),
                          child: Text(tr('Rematar'), semanticsLabel: trf('Rematar {0}', [j.texto])),
                        ),
                      OutlinedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaPracticar(repaso.momento(j)))),
                        child: Text(tr('Practicar'), semanticsLabel: trf('Practicar {0}', [j.texto])),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        for (final s in de == null ? Side.values : [de!])
          if (repaso.causaDe(s) case final c?) _patron(context, s, c),
      ],
    );
  }

  bool _ganada(JugadaRepasada j) {
    final p = repaso.puntos[j.indice];
    return (j.bando == Side.white ? p : 100 - p) >= 75;
  }

  /// Qué se repite y con qué practicarlo.
  Widget _patron(BuildContext context, Side s, (Causa, int, int) c) {
    final (causa, n, total) = c;
    final area = switch (causa) {
      Causa.rey || Causa.material || Causa.tactica => Area.tactica,
      Causa.apertura => Area.teoria,
      Causa.finales => Area.finales,
      Causa.posicion => Area.estrategia,
    };
    final quien = de != null ? '' : trf('Con {0}: ', [tr(s == Side.white ? 'blancas' : 'negras')]);
    final frase = total == 1 ? trf('una sola grieta, por {0}.', [causa.texto]) : trf('{0} de {1} grietas y vuelcos fueron por {2}.', [n, total, causa.texto]);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(quien.isEmpty ? '${frase[0].toUpperCase()}${frase.substring(1)}' : '$quien$frase', style: const TextStyle(fontWeight: FontWeight.w600)),
          // Si el fallo se repite, primero la lección que lo explica.
          if (n >= 2 && causa != Causa.posicion) OutlinedButton(onPressed: () => _leccion(context, causa), child: Text(tr('Leer la lección'))),
          FilledButton.tonal(onPressed: () => practicarArea(context, area), child: Text(trf('Practicar {0}', [area.texto.toLowerCase()]))),
        ],
      ),
    );
  }
}

/// La parada del Camino que explica [c]; los finales, con los teoremas del tablero.
Future<void> _leccion(BuildContext context, Causa c) {
  final id = switch (c) {
    Causa.rey => 'camino/V2-C17-8',
    Causa.material => 'camino/V1-C04-3',
    Causa.tactica => 'camino/V1-C04-2',
    Causa.apertura => 'camino/V1-C04-1',
    Causa.finales || Causa.posicion => null,
  };
  return id == null ? Puertas.teoremas(context) : Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaParada(camino.firstWhere((p) => p.id == id))));
}

/// Cinco ejercicios del libro de esa área, primero los que no se han intentado.
Future<void> practicarArea(BuildContext context, Area area) async {
  final repo = Ambito.de(context), hechos = {for (final i in await repo.intentos().first) i.exerciseId};
  final l = [for (final e in await repo.ejercicios().first) if (e.area == area && e.positionFen.isNotEmpty) e];
  final nuevos = [for (final e in l) if (!hechos.contains(e.exerciseId)) e];
  final elegidos = (nuevos.length < 5 ? l : nuevos).take(5).toList();
  if (context.mounted && elegidos.isNotEmpty) await abrirSerie(context, elegidos, titulo: area.texto);
}

/// Vuelve a la posición de un momento clave para buscar una jugada mejor. No cambia la partida.
/// Al terminar devuelve si se resolvió a la primera y sin ayuda; nulo si se deja a medias.
class PantallaPracticar extends StatefulWidget {
  const PantallaPracticar(this.momento, {super.key, this.titulo, this.nota});
  final Momento momento;
  final String? titulo;

  /// De dónde sale la posición.
  final String? nota;
  @override
  State<PantallaPracticar> createState() => _PantallaPracticarState();
}

class _PantallaPracticarState extends State<PantallaPracticar> {
  late final Position _inicio = widget.momento.posicion;
  NormalMove? _probada;
  final _pizarra = Pizarra();

  @override
  void dispose() {
    _pizarra.dispose();
    super.dispose();
  }

  String? _texto;
  var _pensando = false, _hecho = false, _limpio = true;

  Future<void> _probar(List<NormalMove> opciones) async {
    final m = await elegirCoronacion(context, opciones);
    if (m == null || !mounted) return;
    final j = widget.momento;
    final san = sanEspanol(_inicio, m);
    final despues = _inicio.play(m);
    setState(() => _probada = m);
    if (m == j.mejor || despues.isCheckmate) return _decir(trf('{0} es la mejor jugada.', [san]), hecho: true);
    if (m == j.jugada) return _fallar(trf('{0} es la jugada de la partida. Busque otra.', [san]));
    setState(() {
      _pensando = true;
      _texto = null;
    });
    try {
      final puntos = puntosFinales(despues) ?? probabilidad((await Ambito.motor(context).consultar(despues, tiempo: const Duration(seconds: 1))).lineas.first.valor);
      if (!mounted) return;
      final perdida = (j.puntos - puntos) * (j.bando == Side.white ? 1 : -1);
      perdida < Huella.seria
          ? _decir(trf('{0} también es buena.', [san]), hecho: true)
          : perdida < j.perdida
          ? _fallar(trf('{0} mejora la partida, pero hay algo más fuerte.', [san]))
          : _fallar(trf('{0} no resuelve el problema. Pruebe otra.', [san]));
    } on MotorNoDisponible catch (e) {
      if (mounted) _decir(e.motivo);
    }
  }

  void _fallar(String s) {
    _limpio = false;
    _decir(s);
  }

  void _decir(String s, {bool hecho = false}) => setState(() {
    _texto = s;
    _hecho = hecho;
    _pensando = false;
  });

  void _otra() => setState(() {
    _probada = null;
    _texto = null;
    _hecho = false;
  });

  @override
  Widget build(BuildContext context) {
    final j = widget.momento, m = _probada;
    final alto = MediaQuery.sizeOf(context).height;
    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo ?? tr('Practicar'))),
      body: Pagina(
        ancho: 560,
        centrada: true,
        hijos: [
          if (widget.nota case final n?) Text(n, style: Theme.of(context).textTheme.bodySmall),
          Text(trf('Juegan {0}. Busque algo mejor que {1}.', [tr(j.bando == Side.white ? 'blancas' : 'negras'), j.texto]), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: (alto * .6).clamp(280, 560)),
              child: Tablero(
                posicion: m == null ? _inicio : _inicio.play(m),
                ultima: m ?? j.previa,
                girado: j.bando == Side.black,
                alMover: m == null ? _probar : null,
                pizarra: _pizarra,
              ),
            ),
          ),
          BarraDibujo(_pizarra, posicion: m == null ? _inicio : _inicio.play(m)),
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(_pensando ? tr('Comprobando…') : _texto ?? tr('Mueva una pieza.'), style: Theme.of(context).textTheme.bodyLarge)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (m != null && !_pensando) OutlinedButton(onPressed: _otra, child: Text(tr(_hecho ? 'Repetir' : 'Probar otra'))),
              if (!_hecho && !_pensando && j.mejor != null)
                TextButton(
                  onPressed: () {
                    _limpio = false;
                    setState(() => _probada = j.mejor);
                    _decir(trf('El motor prefiere {0}. {1}.', [sanEspanol(_inicio, j.mejor!), describir(_inicio, j.mejor!)]), hecho: true);
                  },
                  child: Text(tr('Ver la mejor')),
                ),
              if (_hecho) FilledButton(onPressed: () => Navigator.pop(context, _limpio), child: Text(tr('Listo'))),
            ],
          ),
        ],
      ),
    );
  }
}

/// La única opción, o la que elija la persona si el peón puede coronar en varias piezas.
Future<NormalMove?> elegirCoronacion(BuildContext context, List<NormalMove> opciones) async => opciones.length == 1
    ? opciones.single
    : await showDialog<NormalMove>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text(tr('¿En qué pieza corona?')),
          children: [
            for (final m in opciones)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                onPressed: () => Navigator.pop(c, m),
                child: Text(mayuscula(tr(nombresPieza[m.promotion]!))),
              ),
          ],
        ),
      );
