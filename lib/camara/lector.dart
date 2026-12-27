import 'dart:ffi';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dartchess/dartchess.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../idioma/idioma.dart';

/// Lo que responde el modelo para un recorte: 64×13 piezas, 64×2 centros y 64×3 lugares, de a8 a h1.
typedef Salidas = ({Float32List piezas, Float32List centros, Float32List lugares});

abstract class ModeloTablero {
  /// [rgba] es el recorte estirado a 320×320.
  Salidas leer(Uint8List rgba);
  void cerrar();
}

/// Modelo de ChessCamRecorder (MIT), sin Internet.
class ModeloTflite implements ModeloTablero {
  ModeloTflite._(this._i);
  final Interpreter _i;

  static Future<ModeloTflite> abrir() async {
    final b = await rootBundle.load('assets/lector/modelo.tflite');
    return ModeloTflite._(Interpreter.fromBuffer(b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes), options: InterpreterOptions()..threads = 4));
  }

  @override
  Salidas leer(Uint8List rgba) {
    _i.getInputTensor(0).data = rgba;
    _i.invoke();
    Float32List salida(int ultimo) {
      final t = _i.getOutputTensors().firstWhere((t) => t.shape.last == ultimo);
      return Uint8List.fromList(t.data).buffer.asFloat32List();
    }
    return (piezas: salida(13), centros: salida(2), lugares: salida(3));
  }

  @override
  void cerrar() => _i.close();
}

/// Busca las cuatro esquinas del tablero en la foto. Nulo si no lo ve con seguridad.
typedef Localizador = List<Point<double>>? Function(Salidas s, Rectangle<double> recorte, double ancho, double alto);

typedef _NuevoC = Pointer<Void> Function(Pointer<Utf8>, Int32);
typedef _Nuevo = Pointer<Void> Function(Pointer<Utf8>, int);
typedef _LeerC = Int32 Function(Pointer<Void>, Pointer<Float>, Pointer<Float>, Pointer<Float>, Pointer<Double>, Double, Double, Int32, Pointer<Double>);
typedef _Leer = int Function(Pointer<Void>, Pointer<Float>, Pointer<Float>, Pointer<Float>, Pointer<Double>, double, double, int, Pointer<Double>);

/// El ajuste del tablero lo hace la biblioteca nativa de `native/lector`.
List<Point<double>>? localizarNativo(Salidas s, Rectangle<double> recorte, double ancho, double alto, {String biblioteca = 'libcis_lector.so'}) {
  final d = DynamicLibrary.open(biblioteca);
  final nuevo = d.lookupFunction<_NuevoC, _Nuevo>('lector_nuevo');
  final leer = d.lookupFunction<_LeerC, _Leer>('lector_leer');
  final cerrar = d.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('lector_cerrar');
  return using((a) {
    final l = nuevo(''.toNativeUtf8(allocator: a), -1);
    if (l == nullptr) return null;
    try {
      Pointer<Float> copia(Float32List v) => a<Float>(v.length)..asTypedList(v.length).setAll(0, v);
      final r = a<Double>(4)..asTypedList(4).setAll(0, [recorte.left, recorte.top, recorte.width, recorte.height]);
      final salida = a<Double>(13);
      leer(l, copia(s.piezas), copia(s.centros), copia(s.lugares), r, ancho, alto, 1, salida);
      final v = salida.asTypedList(13);
      return v[8] == 1 ? [for (var i = 0; i < 4; i++) Point(v[2 * i], v[2 * i + 1])] : null;
    } finally {
      cerrar(l);
    }
  });
}

/// El recorte que rodea el tablero, con margen arriba para la altura de las piezas.
Rectangle<double> recorteDe(List<Point<double>> esquinas) {
  final xs = esquinas.map((p) => p.x), ys = esquinas.map((p) => p.y);
  final x0 = xs.reduce(min), x1 = xs.reduce(max), y0 = ys.reduce(min), y1 = ys.reduce(max);
  final w = x1 - x0, h = y1 - y0;
  return Rectangle(x0 - .15 * w, y0 - .4 * h, 1.3 * w, 1.5 * h);
}

/// Las 64 casillas en el orden de un FEN (a8…h8, …, h1): letra de la pieza o nulo. [dudosas] son las poco seguras.
typedef LecturaFoto = ({List<String?> casillas, Set<int> dudosas});

LecturaFoto casillasDe(Float32List piezas) {
  const letras = '.PNBRQKpnbrqk';
  final casillas = <String?>[], dudosas = <int>{};
  for (var i = 0; i < 64; i++) {
    var mejor = 0;
    for (var j = 1; j < 13; j++) {
      if (piezas[13 * i + j] > piezas[13 * i + mejor]) mejor = j;
    }
    casillas.add(mejor == 0 ? null : letras[mejor]);
    if (piezas[13 * i + mejor] < .6) dudosas.add(i);
  }
  return (casillas: casillas, dudosas: dudosas);
}

Future<Uint8List> recortar(ui.Image foto, Rectangle<double> r) async {
  final g = ui.PictureRecorder();
  final c = ui.Canvas(g)..drawColor(const ui.Color(0xFF000000), ui.BlendMode.src);
  c.scale(320 / r.width, 320 / r.height);
  c.translate(-r.left, -r.top);
  c.drawImage(foto, ui.Offset.zero, ui.Paint()..filterQuality = ui.FilterQuality.medium);
  final dibujo = g.endRecording();
  final chica = await dibujo.toImage(320, 320);
  final bytes = await chica.toByteData(format: ui.ImageByteFormat.rawRgba);
  chica.dispose();
  dibujo.dispose();
  return bytes!.buffer.asUint8List();
}

/// Lee el tablero de una foto: primero lo busca en la foto entera y luego lo relee de cerca. Nulo si no lo encuentra.
Future<LecturaFoto?> leerFoto(ui.Image foto, ModeloTablero modelo, {Localizador localizar = localizarNativo}) async {
  final ancho = foto.width.toDouble(), alto = foto.height.toDouble();
  var recorte = Rectangle<double>(0, 0, ancho, alto);
  var salidas = modelo.leer(await recortar(foto, recorte));
  final esquinas = localizar(salidas, recorte, ancho, alto);
  if (esquinas == null) return null;
  recorte = recorteDe(esquinas);
  salidas = modelo.leer(await recortar(foto, recorte));
  return casillasDe(salidas.piezas);
}

/// Gira la lectura un cuarto de vuelta a la derecha.
LecturaFoto girar(LecturaFoto l) {
  int destino(int i) => (i % 8) * 8 + 7 - i ~/ 8;
  final casillas = List<String?>.filled(64, null);
  for (var i = 0; i < 64; i++) {
    casillas[destino(i)] = l.casillas[i];
  }
  return (casillas: casillas, dudosas: {for (final i in l.dudosas) destino(i)});
}

/// El FEN de las casillas. El enroque se supone posible si el rey y la torre siguen en su sitio.
String fenDe(List<String?> casillas, {required bool blancas}) {
  final filas = <String>[];
  for (var f = 0; f < 8; f++) {
    var texto = '', vacias = 0;
    for (var c = 0; c < 8; c++) {
      final p = casillas[8 * f + c];
      if (p == null) {
        vacias++;
        continue;
      }
      if (vacias > 0) texto += '$vacias';
      texto += p;
      vacias = 0;
    }
    filas.add(vacias > 0 ? '$texto$vacias' : texto);
  }
  var enroque = '';
  if (casillas[60] == 'K') enroque += '${casillas[63] == 'R' ? 'K' : ''}${casillas[56] == 'R' ? 'Q' : ''}';
  if (casillas[4] == 'k') enroque += '${casillas[7] == 'r' ? 'k' : ''}${casillas[0] == 'r' ? 'q' : ''}';
  return '${filas.join('/')} ${blancas ? 'w' : 'b'} ${enroque.isEmpty ? '-' : enroque} - 0 1';
}

/// La posición de las casillas, o por qué no puede darse en una partida.
({Position? posicion, String? falla}) posicionDe(List<String?> casillas, {required bool blancas}) {
  String? falla;
  for (final (rey, color) in [('K', tr('blanco')), ('k', tr('negro'))]) {
    final n = casillas.where((p) => p == rey).length;
    if (n == 0) falla ??= trf('Falta el rey {0}.', [color]);
    if (n > 1) falla ??= trf('Hay más de un rey {0}.', [color]);
  }
  for (var i = 0; i < 8; i++) {
    for (final j in [i, 56 + i]) {
      if (casillas[j]?.toLowerCase() == 'p') falla ??= tr('Hay un peón en la primera o la última fila.');
    }
  }
  if (falla != null) return (posicion: null, falla: falla);
  try {
    return (posicion: Chess.fromSetup(Setup.parseFen(fenDe(casillas, blancas: blancas))), falla: null);
  } on PositionSetupException {
    return (posicion: null, falla: tr('Esa posición no puede darse. Revise los reyes, los jaques y quién juega.'));
  } on FenException {
    return (posicion: null, falla: tr('Esa posición no puede darse. Revise los reyes, los jaques y quién juega.'));
  }
}
