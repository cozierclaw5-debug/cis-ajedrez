import '../idioma/idioma.dart';
import 'dart:math';

import 'package:dartchess/dartchess.dart';

bool esClara(Square q) => (q.file + q.rank).isOdd;

/// Jugadas de rey entre dos casillas: la mayor de las dos distancias.
int distanciaRey(Square a, Square b) => max((a.file - b.file).abs(), (a.rank - b.rank).abs());

/// Saltos mínimos de un caballo en un tablero vacío, por recorrido completo.
int distanciaCaballo(Square a, Square b) {
  var n = 0, borde = {a};
  final vistas = {a};
  while (!vistas.contains(b)) {
    n++;
    borde = {for (final q in borde) ...knightAttacks(q).squares}.difference(vistas);
    vistas.addAll(borde);
  }
  return n;
}

/// Regla del cuadrado: ¿alcanza el rey negro a un peón blanco que corre solo a coronar?
/// Desde la segunda fila el peón cuenta como si estuviera en la tercera, porque puede avanzar dos.
bool alcanzaAlPeon(Square peon, Square rey, {required bool mueveRey}) {
  final lado = 7 - max<int>(peon.rank, 2);
  final distancia = distanciaRey(rey, Square.fromCoords(peon.file, Rank.eighth));
  return distancia <= lado + (mueveRey ? 1 : 0) || mueveRey && distanciaRey(rey, peon) == 1;
}

/// Reyes en la misma línea, con un número impar de casillas entre ellos: la oposición es de quien no mueve.
bool hayOposicion(Square a, Square b) {
  final x = (a.file - b.file).abs(), y = (a.rank - b.rank).abs();
  return (x == 0 || y == 0 || x == y) && max(x, y).isEven;
}

enum Teorema {
  cuadrado('La regla del cuadrado', 'Imagine un cuadrado cuyo lado va del peón a la casilla de coronación. Si el rey está dentro, o puede entrar con su jugada, alcanza al peón.'),
  caballo('Los saltos del caballo', 'En cada salto el caballo cambia de color. Entre casillas del mismo color necesita un número par de saltos; entre casillas de distinto color, uno impar.'),
  rey('La distancia del rey', 'El rey avanza en diagonal tanto como en línea recta. Su distancia es la mayor de las dos: columnas o filas.'),
  oposicion('La oposición', 'Los reyes están en oposición si comparten fila, columna o diagonal y los separa un número impar de casillas. La tiene quien no debe mover.');

  const Teorema(this._texto, this._idea);
  final String _texto, _idea;
  String get texto => tr(_texto);
  String get idea => tr(_idea);
}

class PreguntaTeorema {
  const PreguntaTeorema(this.teorema, this.enunciado, this.opciones, this.buena, this.explicacion, {this.piezas = const {}});
  final Teorema teorema;
  final String enunciado, explicacion;
  final List<String> opciones;
  final int buena;
  final Map<Square, Piece> piezas;

  /// Solo para dibujarla: puede faltar un rey.
  Position get diagrama => Chess(board: piezas.entries.fold(Board.empty, (b, x) => b.setPieceAt(x.key, x.value)), turn: Side.white, castles: Castles.empty, halfmoves: 0, fullmoves: 1);
}

Square _casilla(Random r) => Square(r.nextInt(64));
Square _otra(Random r, bool Function(Square) vale) {
  while (true) {
    final q = _casilla(r);
    if (vale(q)) return q;
  }
}

String _veces(int n, String uno, String varios) => n == 1 ? '1 ${tr(uno)}' : '$n ${tr(varios)}';

String _bando(Side s) => ingles ? (s == Side.white ? 'White' : 'Black') : (s == Side.white ? 'blancas' : 'negras');
String _color(Square q) => tr(esClara(q) ? 'clara' : 'oscura');

/// Número correcto entre otros tres cercanos, en orden.
(List<String>, int) _numeros(Random r, int n, {int minimo = 1}) {
  final desde = max(minimo, n - r.nextInt(4));
  return ([for (var i = 0; i < 4; i++) '${desde + i}'], n - desde);
}

/// Genera una pregunta con su respuesta calculada por las reglas.
PreguntaTeorema generar(Teorema t, Random r) {
  switch (t) {
    case Teorema.cuadrado:
      final mueveRey = r.nextBool(), quiere = r.nextBool();
      late Square peon, rey;
      do {
        peon = Square.fromCoords(File(r.nextInt(8)), Rank(1 + r.nextInt(5)));
        rey = _casilla(r);
        // El rey no puede estar en jaque si le toca a las blancas, ni la pregunta ser evidente.
      } while (distanciaRey(rey, peon) < 2 || alcanzaAlPeon(peon, rey, mueveRey: mueveRey) != quiere || _lejos(peon, rey, mueveRey) > 2);
      final lado = 7 - max<int>(peon.rank, 2), meta = Square.fromCoords(peon.file, Rank.eighth), d = distanciaRey(rey, meta);
      return PreguntaTeorema(
        t,
        trf('El peón de {0} corre a coronar y el rey blanco está lejos. {1} ¿Alcanza el rey negro al peón?', [peon.name, tr(mueveRey ? 'Juegan las negras.' : 'Juegan las blancas.')]),
        [tr('Sí'), tr('No')],
        quiere ? 0 : 1,
        [
          trf('Al peón le faltan {0} hasta {1}{2}.', [_veces(lado, 'jugada', 'jugadas'), meta.name, peon.rank == Rank.second ? tr(', porque empieza con un paso doble') : '']),
          trf('El rey está a {0}.', [d]),
          mueveRey ? trf('Como mueve él, puede tardar una más: hasta {0}.', [lado + 1]) : trf('Como mueve el peón, puede tardar hasta {0}.', [lado]),
          tr(quiere ? 'Llega.' : 'No llega.'),
        ].join(' '),
        piezas: {peon: Piece.whitePawn, rey: Piece.blackKing},
      );
    case Teorema.caballo:
      final a = _casilla(r);
      if (r.nextBool()) {
        final b = _otra(r, (q) => q != a), par = r.nextBool(), si = (esClara(a) == esClara(b)) == par;
        return PreguntaTeorema(
          t,
          trf(par ? '¿Puede un caballo ir de {0} a {1} en un número par de saltos?' : '¿Puede un caballo ir de {0} a {1} en un número impar de saltos?', [a.name, b.name]),
          [tr('Sí'), tr('No')],
          si ? 0 : 1,
          '${trf('{0} es {1} y {2}, {3}.', [a.name, _color(a), b.name, _color(b)])} ${tr(esClara(a) == esClara(b) ? 'Mismo color: número par.' : 'Distinto color: número impar.')}',
          piezas: {a: Piece.whiteKnight},
        );
      }
      final b = _otra(r, (q) => q != a && distanciaCaballo(a, q) > 1), n = distanciaCaballo(a, b);
      final (opciones, i) = _numeros(r, n);
      return PreguntaTeorema(
        t,
        trf('¿Cuántos saltos necesita como mínimo un caballo para ir de {0} a {1}?', [a.name, b.name]),
        opciones,
        i,
        trf(esClara(a) == esClara(b) ? '{0}. Las dos casillas son del mismo color, así que el número es par.' : '{0}. Las dos casillas son de distinto color, así que el número es impar.', [n]),
        piezas: {a: Piece.whiteKnight},
      );
    case Teorema.rey:
      final a = _casilla(r), b = _otra(r, (q) => distanciaRey(a, q) > 1), n = distanciaRey(a, b);
      final (opciones, i) = _numeros(r, n);
      final x = (a.file - b.file).abs(), y = (a.rank - b.rank).abs();
      return PreguntaTeorema(t, trf('¿Cuántas jugadas necesita un rey para ir de {0} a {1} en un tablero vacío?', [a.name, b.name]), opciones, i, trf('Hay {0} y {1} de diferencia. Cuenta la mayor: {2}.', [_veces(x, 'columna', 'columnas'), _veces(y, 'fila', 'filas'), n]), piezas: {a: Piece.whiteKing});
    case Teorema.oposicion:
      final quiere = r.nextBool(), mueven = r.nextBool() ? Side.white : Side.black;
      final a = _casilla(r);
      // Si no la hay, que al menos compartan línea: así se cuentan las casillas.
      final b = _otra(r, (q) => distanciaRey(a, q) > 1 && hayOposicion(a, q) == quiere && (quiere || r.nextInt(3) == 0 || a.file == q.file || a.rank == q.rank));
      final otro = _bando(mueven.opposite), turno = _bando(mueven);
      final x = (a.file - b.file).abs(), y = (a.rank - b.rank).abs();
      final enLinea = x == 0 || y == 0 || x == y, entre = max(x, y) - 1;
      return PreguntaTeorema(
        t,
        trf('Rey blanco en {0} y rey negro en {1}. Juegan las {2}. ¿Tienen las {3} la oposición?', [a.name, b.name, turno, otro]),
        [tr('Sí'), tr('No')],
        quiere ? 0 : 1,
        !enLinea
            ? tr('No comparten fila, columna ni diagonal.')
            : trf(entre == 1 ? 'Comparten línea y los separa {0} casilla: {1}' : 'Comparten línea y los separan {0} casillas: {1}', [entre, entre.isOdd ? trf('número impar. Como deben mover las {0}, la tienen las {1}.', [turno, otro]) : tr('número par. No hay oposición.')]),
        piezas: {a: Piece.whiteKing, b: Piece.blackKing},
      );
  }
}

int _lejos(Square peon, Square rey, bool mueveRey) => (distanciaRey(rey, Square.fromCoords(peon.file, Rank.eighth)) - (7 - max<int>(peon.rank, 2) + (mueveRey ? 1 : 0))).abs();
