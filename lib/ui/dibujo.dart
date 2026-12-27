import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/preferencias.dart';
import 'pixel.dart';
import 'tablero.dart';
import 'tema.dart';
import '../idioma/idioma.dart';

/// Flecha de [a] a [b]. Si son la misma casilla, un círculo o, con [llena], la casilla entera.
typedef Trazo = ({Square a, Square b, Color color, bool llena});

/// Lo dibujado en cada posición: al volver a una, sus flechas siguen ahí. No se guarda al salir.
class Pizarra extends ChangeNotifier {
  final _trazos = <String, List<Trazo>>{};
  (String, Trazo)? _curso;

  /// Lápiz de [ModoDibujo.boton].
  var _encendida = false;
  bool get encendida => _encendida;
  set encendida(bool v) {
    _encendida = v;
    notifyListeners();
  }

  /// Lugar del color elegido entre los cuatro.
  var _color = 0;
  int get color => _color;
  set color(int v) {
    _color = v;
    notifyListeners();
  }

  /// Los trazos de [p], con el que se está haciendo al final.
  List<Trazo> en(Position p) => [...?_trazos[p.fen], if (_curso case (final f, final t) when f == p.fen) t];
  bool vacia(Position p) => _trazos[p.fen]?.isEmpty ?? true;

  void borrar(Position p) {
    _trazos.remove(p.fen);
    notifyListeners();
  }

  void _empezar(Position p, Square q, Color c, bool llena) {
    _curso = (p.fen, (a: q, b: q, color: c, llena: llena));
    notifyListeners();
  }

  void _llevar(Square q, bool llena) {
    if (_curso case (final f, final t) when t.b != q) {
      _curso = (f, (a: t.a, b: q, color: t.color, llena: llena && t.a == q));
      notifyListeners();
    }
  }

  /// Repetir un trazo con su color lo quita; con otro, lo cambia.
  void _soltar(bool vale) {
    if (_curso case (final f, final t) when vale) {
      final l = _trazos[f] ??= [];
      final repetido = l.contains(t);
      l.removeWhere((x) => x.a == t.a && x.b == t.b);
      if (!repetido) l.add(t);
    }
    _curso = null;
    notifyListeners();
  }
}

/// Reconoce el gesto elegido y entrega al tablero los trazos de su posición.
class ConPizarra extends StatelessWidget {
  const ConPizarra(this.pizarra, {super.key, required this.posicion, required this.girado, required this.tablero});
  final Pizarra pizarra;
  final Position posicion;
  final bool girado;
  final Widget Function(List<Trazo>) tablero;

  @override
  Widget build(BuildContext context) {
    final prefs = Ambito.prefs(context);
    return ListenableBuilder(
      listenable: Listenable.merge([pizarra, prefs]),
      builder: (context, _) {
        final modo = prefs.modoDibujo, llena = prefs.marcaDibujo == MarcaDibujo.casilla;
        Square? en(Offset o) {
          final lado = context.size!.width / 8, x = (o.dx / lado).floor(), y = (o.dy / lado).floor();
          return x < 0 || y < 0 || x > 7 || y > 7 ? null : Square((girado ? y : 7 - y) * 8 + (girado ? 7 - x : x));
        }

        return RawGestureDetector(
          gestures: {
            Trazador: GestureRecognizerFactoryWithHandlers<Trazador>(
              Trazador.new,
              (t) => t
                ..modo = modo
                ..encendido = pizarra.encendida
                ..alEmpezar = (o) {
                  final q = en(o);
                  if (q == null) return;
                  if (modo != ModoDibujo.boton) unawaited(HapticFeedback.selectionClick());
                  pizarra._empezar(posicion, q, Color(modo == ModoDibujo.unColor ? prefs.colorDibujo : prefs.coloresDibujo.colores[pizarra.color].$2), llena);
                }
                ..alMover = (o) {
                  if (en(o) case final q?) pizarra._llevar(q, llena);
                }
                ..alSoltar = pizarra._soltar,
            ),
          },
          child: tablero(pizarra.en(posicion)),
        );
      },
    );
  }
}

/// Convierte los dedos en un trazo. Hasta que empieza, deja pasar los toques y el desplazamiento de la página.
class Trazador extends OneSequenceGestureRecognizer {
  var modo = ModoDibujo.boton;
  var encendido = false;
  late void Function(Offset) alEmpezar, alMover;

  /// Falso si el sistema interrumpió el gesto.
  late void Function(bool vale) alSoltar;

  final _dedos = <int, Offset>{};
  int? _lapiz;
  Timer? _espera;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _dedos[event.pointer] = event.localPosition;
    _espera?.cancel();
    if (_lapiz != null) return resolve(GestureDisposition.accepted);
    if (event.buttons == kSecondaryButton || modo == ModoDibujo.boton && encendido || modo.dosDedosALaVez && _dedos.length == 2) {
      _empezar(event.pointer);
    } else if (modo == ModoDibujo.mantener && _dedos.length == 1) {
      _espera = Timer(const Duration(milliseconds: 400), () => _empezar(event.pointer));
    }
  }

  void _empezar(int dedo) {
    _lapiz = dedo;
    resolve(GestureDisposition.accepted);
    alEmpezar(_dedos[dedo]!);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      if (event.pointer == _lapiz) {
        alMover(event.localPosition);
      } else if (_lapiz == null && (event.localPosition - _dedos[event.pointer]!).distance > kTouchSlop) {
        _espera?.cancel();
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _quitar(event.pointer, event is PointerUpEvent);
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  void _quitar(int dedo, bool vale) {
    _dedos.remove(dedo);
    _espera?.cancel();
    if (_lapiz != dedo) return;
    _lapiz = null;
    alSoltar(vale);
  }

  @override
  void rejectGesture(int pointer) {
    _quitar(pointer, false);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) => resolve(GestureDisposition.rejected);

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  String get debugDescription => 'trazo';
}

/// Flechas y círculos hechos de píxeles, con contorno oscuro y una huella de Nieve donde nace la flecha.
class PintorTrazos extends CustomPainter {
  const PintorTrazos(this.trazos, this.girado);
  final List<Trazo> trazos;
  final bool girado;

  /// Píxeles de dibujo por casilla.
  static const _n = 16;
  static const _huella = ['.o.o.o.', 'oxoxoxo', '.oxxxo.', 'oxxxxxo', 'oxxxxxo', '.ooooo.'];

  @override
  void paint(Canvas c, Size s) {
    final pixel = s.width / (8 * _n);
    for (final t in trazos) {
      if (t.llena) continue;
      final dentro = Path(), borde = Path();
      void punto(int x, int y, bool b) => (b ? borde : dentro).addRect(Rect.fromLTWH(x * pixel, y * pixel, pixel, pixel));
      final a = rectDe(t.a, _n.toDouble(), girado).center, b = rectDe(t.b, _n.toDouble(), girado).center;
      a == b ? _circulo(a, punto) : _flecha(a, b, punto);
      c
        ..drawPath(borde, Paint()..isAntiAlias = false..color = const Color(0xff2b1b14).withValues(alpha: .85))
        ..drawPath(dentro, Paint()..isAntiAlias = false..color = t.color.withValues(alpha: .85));
    }
  }

  static void _circulo(Offset o, void Function(int, int, bool) punto) {
    for (var x = -8; x < 8; x++) {
      for (var y = -8; y < 8; y++) {
        final r = Offset(x + .5, y + .5).distance;
        if (r <= 8 && r > 4.9) punto(o.dx.toInt() + x, o.dy.toInt() + y, r > 7.1 || r <= 5.7);
      }
    }
  }

  static void _flecha(Offset a, Offset b, void Function(int, int, bool) punto, {double grosor = 1.6, bool huella = true}) {
    final largo = (b - a).distance, u = (b - a) / largo;
    // La punta normal mide 7 píxeles y acaba cerca del centro; el asta nace junto a la huella.
    final fin = largo + 1, cuello = fin - 3.8 - grosor * 2;
    bool forma(double l, double p, double m) => l >= 5 - m && l <= cuello && p <= grosor + m || l >= cuello - m && l <= fin + m * 1.4 && p <= (fin + m * 1.4 - l) * .75;
    final zona = Rect.fromPoints(a, b).inflate(8);
    for (var x = zona.left.floor(); x < zona.right; x++) {
      for (var y = zona.top.floor(); y < zona.bottom; y++) {
        final d = Offset(x + .5, y + .5) - a, l = d.dx * u.dx + d.dy * u.dy, p = (d.dx * u.dy - d.dy * u.dx).abs();
        if (forma(l, p, 0)) {
          punto(x, y, false);
        } else if (forma(l, p, 1)) {
          punto(x, y, true);
        }
      }
    }
    if (!huella) return;
    for (final (y, fila) in _huella.indexed) {
      for (var x = 0; x < fila.length; x++) {
        if (fila[x] != '.') punto(a.dx.toInt() - 4 + x, a.dy.toInt() - 3 + y, fila[x] == 'o');
      }
    }
  }

  @override
  bool shouldRepaint(PintorTrazos v) => v.girado != girado || !listEquals(v.trazos, trazos);
}

/// Flecha que pone la app. Con [numero], es una jugada de una línea en orden.
typedef FlechaMotor = ({Square a, Square b, Color color, double grosor, int? numero});

/// Flechas del motor, sin huella para distinguirlas de las de la persona. La primera queda encima.
class PintorMotor extends CustomPainter {
  const PintorMotor(this.flechas, this.girado);
  final List<FlechaMotor> flechas;
  final bool girado;

  @override
  void paint(Canvas c, Size s) {
    final lado = s.width / 8, pixel = lado / PintorTrazos._n;
    for (final f in flechas.reversed) {
      final dentro = Path(), borde = Path();
      final a = rectDe(f.a, PintorTrazos._n.toDouble(), girado).center, b = rectDe(f.b, PintorTrazos._n.toDouble(), girado).center;
      PintorTrazos._flecha(a, b, (x, y, e) => (e ? borde : dentro).addRect(Rect.fromLTWH(x * pixel, y * pixel, pixel, pixel)), grosor: f.grosor, huella: false);
      c
        ..drawPath(borde, Paint()..isAntiAlias = false..color = const Color(0xff2b1b14).withValues(alpha: .8))
        ..drawPath(dentro, Paint()..isAntiAlias = false..color = f.color.withValues(alpha: .85));
    }
    // Los números van encima de todas, cerca de donde sale la pieza.
    for (final f in flechas) {
      if (f.numero == null) continue;
      final a = rectDe(f.a, lado, girado).center, b = rectDe(f.b, lado, girado).center, o = a + (b - a) / (b - a).distance * lado * .42;
      c
        ..drawCircle(o, lado * .2, Paint()..color = const Color(0xff2b1b14))
        ..drawCircle(o, lado * .165, Paint()..color = f.color);
      final t = TextPainter(
        text: TextSpan(text: '${f.numero}', style: TextStyle(fontFamily: 'Inter', fontSize: lado * .24, height: 1, fontWeight: FontWeight.w700, color: f.color.computeLuminance() > .4 ? const Color(0xff2b1b14) : const Color(0xfffbf6ec))),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, o - Offset(t.width / 2, t.height / 2));
    }
  }

  @override
  bool shouldRepaint(PintorMotor v) => v.girado != girado || !listEquals(v.flechas, flechas);
}

/// Lápiz, colores, marca y goma, según el gesto elegido en Ajustes. Mide siempre lo mismo.
class BarraDibujo extends StatelessWidget {
  const BarraDibujo(this.pizarra, {super.key, required this.posicion});
  final Pizarra pizarra;
  final Position posicion;
  static const alto = 48.0;

  @override
  Widget build(BuildContext context) {
    final prefs = Ambito.prefs(context), p = Paleta.de(context);
    return ListenableBuilder(
      listenable: Listenable.merge([pizarra, prefs]),
      builder: (context, _) {
        final modo = prefs.modoDibujo, marca = prefs.marcaDibujo, lapiz = modo == ModoDibujo.boton;
        Widget boton(String texto, Widget dibujo, VoidCallback? f, {bool? puesto}) => Semantics(
          selected: puesto,
          child: IconButton(
            tooltip: texto,
            constraints: const BoxConstraints.tightFor(width: alto, height: alto),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              minimumSize: const Size(alto, alto),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: puesto ?? false ? p.azul : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: f,
            icon: Opacity(opacity: f == null ? .4 : 1, child: dibujo),
          ),
        );
        return SizedBox(
          height: alto,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                if (lapiz) boton(pizarra.encendida ? tr('Dejar de dibujar') : tr('Dibujar en el tablero'), const Pixel('iconos/nota'), () => pizarra.encendida = !pizarra.encendida, puesto: pizarra.encendida),
                if (lapiz && !pizarra.encendida) ExcludeSemantics(child: GestureDetector(onTap: () => pizarra.encendida = true, child: Padding(padding: EdgeInsets.only(right: 12), child: Text(tr('Dibujar'), textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))))),
                if (modo == ModoDibujo.unColor) Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text(tr('Dibuje con dos dedos'), textScaler: TextScaler.noScaling)),
                if (modo != ModoDibujo.unColor && (!lapiz || pizarra.encendida)) ...[
                  for (final (i, (nombre, c)) in prefs.coloresDibujo.colores.indexed) boton(tr(nombre), Muestra(Color(c)), () => pizarra.color = i, puesto: i == pizarra.color),
                  boton(
                    marca == MarcaDibujo.circulo ? tr('Marcar con un círculo. Cambiar a la casilla entera') : tr('Marcar con la casilla entera. Cambiar a un círculo'),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: marca == MarcaDibujo.circulo ? BoxShape.circle : BoxShape.rectangle,
                        color: marca == MarcaDibujo.circulo ? null : p.tinta.withValues(alpha: .45),
                        border: Border.all(color: p.tinta, width: marca == MarcaDibujo.circulo ? 4 : 2),
                      ),
                    ),
                    () => prefs.poner('dibujo.marca', MarcaDibujo.values[1 - marca.index].name),
                  ),
                ],
                if (!lapiz || pizarra.encendida || !pizarra.vacia(posicion)) boton(tr('Borrar lo dibujado'), const Pixel('iconos/borrar'), pizarra.vacia(posicion) ? null : () => pizarra.borrar(posicion)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Cuadro de un color para dibujar.
class Muestra extends StatelessWidget {
  const Muestra(this.color, {super.key});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6), border: Border.all(color: Paleta.de(context).tinta, width: 2)),
  );
}

/// Elige cualquier tono para [ModoDibujo.unColor], o uno de los ya preparados.
class ElegirColor extends StatelessWidget {
  const ElegirColor(this.prefs, {super.key});
  final Preferencias prefs;
  @override
  Widget build(BuildContext context) {
    final actual = Color(prefs.colorDibujo);
    void poner(Color c) => prefs.poner('dibujo.color', '${c.toARGB32()}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          children: [
            for (final (nombre, c) in {for (final l in ColoresDibujo.values) for (final (n, c) in l.colores) c: tr(n).split(',').first}.entries.map((e) => (e.value, e.key)))
              Semantics(
                selected: c == actual.toARGB32(),
                child: IconButton(
                  tooltip: nombre,
                  style: IconButton.styleFrom(backgroundColor: c == actual.toARGB32() ? Paleta.de(context).azul : null, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => poner(Color(c)),
                  icon: Muestra(Color(c)),
                ),
              ),
          ],
        ),
        Row(
          children: [
            Muestra(actual),
            Expanded(
              child: Slider(
                max: 359,
                activeColor: actual,
                value: min(359, HSVColor.fromColor(actual).hue),
                semanticFormatterCallback: (v) => trf('Tono {0}', [v.round()]),
                onChanged: (v) => poner(HSVColor.fromAHSV(1, v, .75, .8).toColor()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
