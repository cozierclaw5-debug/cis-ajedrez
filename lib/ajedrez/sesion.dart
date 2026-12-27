import 'package:dartchess/dartchess.dart';

import 'explicacion.dart' show conArticulo;
import 'mate.dart';
import 'notacion.dart';

import '../idioma/idioma.dart';

/// Estados de un ejercicio, según PHYSICAL_AND_DIGITAL_TRAINING.md.
enum Estado {
  pendiente('Pendiente'),
  intentado('Intentado'),
  aprobado('Aprobado'),
  conAyuda('Resuelto con ayuda'),
  incorrecto('Incorrecto'),
  repetir('Repetir');

  const Estado(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

enum Modo {
  fisico('Tablero físico'),
  digital('Pantalla');

  const Modo(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

enum Veredicto { correcta, incorrecta, mate }

/// Resolución de un ejercicio de mate. No conoce la interfaz ni la base de datos.
class Sesion {
  Sesion({required String fen, required this.mateEn, required this.lineaPrincipal})
    : inicial = posicionDesdeFen(fen) {
    _posiciones.add(inicial);
  }

  final Position inicial;
  final int mateEn;
  final List<String> lineaPrincipal;
  final _posiciones = <Position>[];
  final jugadas = <NormalMove>[];
  int errores = 0;
  int ayudas = 0;
  bool solucionVista = false;

  Position get posicion => _posiciones.last;
  bool get resuelto => posicion.isCheckmate;
  int get restantes => mateEn - jugadas.length ~/ 2;

  /// Comprueba la jugada. Si es correcta, la aplica junto con la respuesta del rival.
  Veredicto jugar(NormalMove m) {
    if (resuelto) throw StateError('El ejercicio ya está resuelto');
    if (!posicion.isLegal(m)) throw ArgumentError.value(m.uci, 'm', 'Jugada ilegal');
    if (!fuerzaMate(posicion, m, restantes)) {
      errores++;
      return Veredicto.incorrecta;
    }
    _aplicar(m);
    if (resuelto) return Veredicto.mate;
    _aplicar(_defensa());
    return Veredicto.correcta;
  }

  /// Retira la última jugada propia y la respuesta. Los errores ya contados se conservan.
  bool deshacer() {
    if (jugadas.isEmpty || resuelto) return false;
    for (var i = 0; i < 2; i++) {
      jugadas.removeLast();
      _posiciones.removeLast();
    }
    return true;
  }

  /// Pista: qué pieza mueve. No revela la casilla de destino.
  String pedirAyuda() {
    ayudas++;
    final m = jugadasLegales(posicion).firstWhere((m) => fuerzaMate(posicion, m, restantes));
    return trf('Fíjese en {0}.', [conArticulo(posicion.board.roleAt(m.from)!, m.from)]);
  }

  Estado get estado {
    if (solucionVista) return Estado.incorrecto;
    if (!resuelto) return Estado.intentado;
    if (errores > 0) return Estado.repetir;
    return ayudas > 0 ? Estado.conAyuda : Estado.aprobado;
  }

  /// Jugadas numeradas en la notación que se muestra.
  String get texto {
    final b = StringBuffer();
    final negras = inicial.turn == Side.black ? 1 : 0;
    for (var i = 0; i < jugadas.length; i++) {
      final n = i + negras;
      if (n.isEven || i == 0) b.write('${n ~/ 2 + 1}${n.isEven ? '.' : '…'}');
      b.write('${sanEspanol(_posiciones[i], jugadas[i])} ');
    }
    return b.toString().trim();
  }

  void _aplicar(NormalMove m) {
    _posiciones.add(posicion.play(m));
    jugadas.add(m);
  }

  /// Respuesta del libro si seguimos en la línea principal. Si no, la defensa que más resiste.
  NormalMove _defensa() {
    final i = jugadas.length;
    final enLinea = i < lineaPrincipal.length && Iterable.generate(i).every((k) => jugadas[k].uci == lineaPrincipal[k]);
    if (enLinea) return NormalMove.fromUci(lineaPrincipal[i]);
    final legales = jugadasLegales(posicion);
    for (var n = 1; n < restantes; n++) {
      final resisten = legales.where((r) => !hayMateEn(posicion.play(r), n));
      if (resisten.isEmpty) return legales.first;
      if (n == restantes - 1) return resisten.first;
      legales.retainWhere(resisten.toSet().contains);
    }
    return legales.first;
  }
}
