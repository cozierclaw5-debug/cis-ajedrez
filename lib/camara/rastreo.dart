import 'dart:ffi';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';

import 'lector.dart';

/// Un momento en que el tablero dejó de coincidir con toda jugada legal.
typedef Desajuste = ({Duration momento, int jugadas, List<String> casillas});

/// Sigue una partida cuadro a cuadro con la biblioteca de `native/lector`, desde la posición inicial.
class Rastreador {
  /// Con [lado] 0 (blancas) o 1 (negras) solo lee las jugadas de ese lado; las del otro se ponen con [poner].
  Rastreador(this._modelo, {int lado = -1, String biblioteca = 'libcis_lector.so'}) : _d = DynamicLibrary.open(biblioteca) {
    _l = using((a) => _d.lookupFunction<Pointer<Void> Function(Pointer<Utf8>, Int32), Pointer<Void> Function(Pointer<Utf8>, int)>('lector_nuevo')(''.toNativeUtf8(allocator: a), lado));
  }

  /// Fija las jugadas anotadas («1. e4 e5 2. Nf3», en inglés). [deNieve] dice que la última es la de Nieve.
  void poner(String jugadas, {bool deNieve = false}) => using((a) {
    final r = _d.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Utf8>, Int32), int Function(Pointer<Void>, Pointer<Utf8>, int)>('lector_poner')(_l, jugadas.toNativeUtf8(allocator: a), deNieve ? 1 : 0);
    if (r < 0) throw StateError(jugadas);
    desajuste = null;
    _ultimaRara = '';
    _repetida = 0;
  });

  /// Esquinas a1, h1, h8, a8 del último cuadro en que se vio bien, de 0 a 1.
  List<ui.Offset>? esquinas;

  /// Si el último cuadro legible muestra la posición anotada. Nulo si no se pudo leer.
  bool? coincide;

  final ModeloTablero _modelo;
  final DynamicLibrary _d;
  late Pointer<Void> _l;

  /// Cuadros iguales y sin jugada legal que hacen falta para avisar: una mano no se queda tan quieta.
  static const _paciencia = 8;

  /// Cuadros en que se vio el tablero.
  var vistos = 0;
  Desajuste? desajuste;
  String _ultimaRara = '';
  var _repetida = 0;

  /// «FEN|jugadas».
  List<String> get _partida => _d.lookupFunction<Pointer<Utf8> Function(Pointer<Void>), Pointer<Utf8> Function(Pointer<Void>)>('lector_partida')(_l).toDartString().split('|');
  String get fen => _partida.first;
  String get jugadas => _partida.length > 1 ? _partida[1] : '';

  /// Cuántas medias jugadas lleva anotadas.
  int get cuantas {
    final p = fen.split(' ');
    return 2 * (int.parse(p[5]) - 1) + (p[1] == 'b' ? 1 : 0);
  }

  Future<void> paso(ui.Image cuadro, Duration momento) async {
    final ancho = cuadro.width.toDouble(), alto = cuadro.height.toDouble();
    final a = Arena();
    try {
      _d.lookupFunction<Void Function(Pointer<Void>, Double), void Function(Pointer<Void>, double)>('lector_reloj')(_l, momento.inMicroseconds / 1000);
      final pedido = a<Double>(4);
      final hay = _d.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Double>), int Function(Pointer<Void>, Pointer<Double>)>('lector_recorte')(_l, pedido);
      var recorte = hay == 1 ? Rectangle(pedido[0], pedido[1], pedido[2], pedido[3]) : Rectangle<double>(0, 0, ancho, alto);
      final leer = _d.lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Float>, Pointer<Float>, Pointer<Float>, Pointer<Double>, Double, Double, Int32, Pointer<Double>),
        int Function(Pointer<Void>, Pointer<Float>, Pointer<Float>, Pointer<Float>, Pointer<Double>, double, double, int, Pointer<Double>)
      >('lector_leer');
      Pointer<Float> copia(Float32List v) => a<Float>(v.length)..asTypedList(v.length).setAll(0, v);
      final salida = a<Double>(13);
      var codigo = 0;
      late Salidas s;
      for (var repetido = 0; repetido < 2; repetido++) {
        s = _modelo.leer(await recortar(cuadro, recorte));
        final r = a<Double>(4)..asTypedList(4).setAll(0, [recorte.left, recorte.top, recorte.width, recorte.height]);
        codigo = leer(_l, copia(s.piezas), copia(s.centros), copia(s.lugares), r, ancho, alto, repetido, salida);
        if (codigo != 2) break;
        recorte = Rectangle(salida[9], salida[10], salida[11], salida[12]);
      }
      final visto = salida[8] == 1;
      if (visto) {
        vistos++;
        // La biblioteca las da en el orden a8, h8, h1, a1.
        esquinas = [for (final i in const [3, 2, 1, 0]) ui.Offset(salida[2 * i] / ancho, salida[2 * i + 1] / alto)];
      }
      _comparar(codigo == 1, visto, s, momento);
    } finally {
      a.releaseAll();
    }
  }

  void _comparar(bool recienAnotada, bool visto, Salidas s, Duration momento) {
    final lectura = casillasDe(s.piezas);
    coincide = null;
    if (!visto || lectura.dudosas.length > 2) {
      _repetida = 0;
      return;
    }
    final anotada = casillasDeFen(fen);
    // El lector sabe hacia dónde queda el tablero; aquí se prueban los cuatro giros y se toma el más parecido.
    var giro = lectura, menos = <int>[for (var i = 0; i < 64; i++) i];
    for (var g = 0; g < 4; g++) {
      final distintas = [for (var i = 0; i < 64; i++) if (giro.casillas[i] != anotada[i]) i];
      if (distintas.length < menos.length) menos = distintas;
      giro = girar(giro);
    }
    // Una sola casilla suele ser una pieza mal reconocida.
    final rara = menos.length < 2 ? '' : menos.join(',');
    coincide = rara.isEmpty;
    // Justo al anotar una jugada no se cuenta como rareza.
    if (recienAnotada) {
      _repetida = 0;
      return;
    }
    _repetida = rara.isNotEmpty && rara == _ultimaRara ? _repetida + 1 : 1;
    _ultimaRara = rara;
    if (rara.isEmpty) {
      // La jugada se acabó anotando: el lector solo tardó en estar seguro. Si se deshizo, el aviso se queda.
      if (desajuste case final d? when cuantas > d.jugadas) desajuste = null;
    } else if (_repetida == _paciencia) {
      desajuste ??= (momento: momento, jugadas: cuantas, casillas: [for (final i in menos) '${'abcdefgh'[i % 8]}${8 - i ~/ 8}']);
    }
  }

  void cerrar() {
    if (_l == nullptr) return;
    _d.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('lector_cerrar')(_l);
    _l = nullptr;
  }
}

/// Las 64 casillas de un FEN, de a8 a h1.
List<String?> casillasDeFen(String fen) => [
  for (final c in fen.split(' ').first.replaceAll('/', '').split(''))
    if (int.tryParse(c) case final n?) ...List<String?>.filled(n, null) else c,
];
