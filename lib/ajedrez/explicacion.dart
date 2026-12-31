import 'package:dartchess/dartchess.dart';

import 'huellas.dart';
import 'motor.dart';
import 'notacion.dart';
import 'repaso.dart' show probabilidad;

import '../idioma/idioma.dart';

typedef Pieza = ({Square en, Role papel});

const _femeninas = {Role.queen, Role.rook};
const _puntos = {Role.pawn: 1, Role.knight: 3, Role.bishop: 3, Role.rook: 5, Role.queen: 9, Role.king: 100};

String bando(Side s) => tr(s == Side.white ? 'las blancas' : 'las negras');
String mayuscula(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
String enumerar(Iterable<String> x) {
  final l = x.toList();
  return l.length < 2 ? l.join() : '${l.take(l.length - 1).join(', ')} ${tr('y')} ${l.last}';
}

/// «la torre de a8», «el alfil de c4».
String conArticulo(Role r, Square q) => ingles ? 'the ${tr(nombresPieza[r]!)} on ${q.name}' : '${_femeninas.contains(r) ? 'la' : 'el'} ${nombresPieza[r]} de ${q.name}';
String _color(Role r, Side s) => ingles
    ? (s == Side.white ? 'white' : 'black')
    : '${s == Side.white ? 'blanc' : 'negr'}${_femeninas.contains(r) ? 'a' : 'o'}';

/// Diferencia de material a favor de las blancas, en puntos.
int material(Position p) => [
  for (final (_, x) in p.board.pieces)
    if (x.role != Role.king) x.color == Side.white ? _puntos[x.role]! : -_puntos[x.role]!,
].fold(0, (a, b) => a + b);

/// Por qué el rey no puede moverse a cada casilla vecina.
class Encierro {
  const Encierro({required this.rey, required this.atacantes, required this.propias, required this.vigiladas});
  final Square rey;

  /// Piezas que dan jaque.
  final List<Pieza> atacantes;

  /// Casillas que ocupa una pieza del mismo bando que el rey.
  final List<Pieza> propias;

  /// Pieza rival que vigila cada una de las demás casillas vecinas.
  final Map<Square, Pieza> vigiladas;
}

/// Lo que se puede afirmar de una jugada solo con las reglas, sin motor.
class Hechos {
  Hechos._(this.antes, this.jugada) : despues = antes.play(jugada);

  final Position antes, despues;
  final NormalMove jugada;

  late final Square destino = destinoReal(antes, jugada);
  late final Role papel = antes.board.roleAt(jugada.from)!;

  /// Papel que tiene la pieza después de mover: cambia al coronar.
  late final Role papelFinal = jugada.promotion ?? papel;
  late final bool enroque = esEnroque(antes, jugada);
  late final Square? _casillaCapturada = enroque
      ? null
      : antes.board.pieceAt(jugada.to) != null
      ? jugada.to
      : papel == Role.pawn && jugada.from.file != jugada.to.file
      ? Square.fromCoords(jugada.to.file, jugada.from.rank)
      : null;
  late final Role? capturada = _casillaCapturada == null ? null : antes.board.roleAt(_casillaCapturada);
  Side get mueve => antes.turn;
  Side get rival => antes.turn.opposite;

  late final List<Pieza> daJaque = [for (final q in despues.checkers.squares) (en: q, papel: despues.board.roleAt(q)!)];

  /// Da jaque una pieza distinta de la que se movió.
  late final bool descubierto = !enroque && daJaque.any((x) => x.en != destino);
  late final bool doble = daJaque.length > 1;
  late final List<NormalMove> respuestas = jugadasLegales(despues);

  /// Respuestas legales que capturan la pieza que acaba de moverse.
  late final List<NormalMove> capturasDeLaPieza = [
    for (final m in respuestas)
      if (m.to == destino && !esEnroque(despues, m)) m,
  ];

  /// Piezas rivales que ataca la pieza movida y que nadie defiende, o que valen más que ella.
  late final List<({Pieza pieza, bool defendida})> ataca = _ataca();
  List<({Pieza pieza, bool defendida})> _ataca() {
    if (enroque) return const [];
    final b = despues.board;
    final r = <({Pieza pieza, bool defendida})>[];
    for (final q in attacks(Piece(color: mueve, role: papelFinal), destino, b.occupied).squares) {
      final x = b.pieceAt(q);
      if (x == null || x.color == mueve || x.role == Role.king) continue;
      final defendida = b.attacksTo(q, rival).isNotEmpty;
      if (!defendida || _puntos[x.role]! > _puntos[papelFinal]!) r.add((pieza: (en: q, papel: x.role), defendida: defendida));
    }
    return r..sort((a, b) => _puntos[b.pieza.papel]!.compareTo(_puntos[a.pieza.papel]!));
  }

  /// Pieza rival que la pieza movida deja clavada contra su rey.
  late final Pieza? clava = _clava();
  Pieza? _clava() {
    if (enroque || !const {Role.queen, Role.rook, Role.bishop}.contains(papelFinal)) return null;
    final b = despues.board;
    final rey = b.kingOf(rival)!;
    if (!attacks(Piece(color: mueve, role: papelFinal), destino, SquareSet.empty).has(rey)) return null;
    final medio = between(destino, rey).intersect(b.occupied);
    final q = medio.singleSquare;
    if (q == null || b.sideAt(q) != rival) return null;
    return (en: q, papel: b.roleAt(q)!);
  }

  /// Mates en una que habría si el rival pasara el turno. Vacío si hay jaque.
  late final List<NormalMove> amenazasDeMate = matesSiPasa(despues);

  /// Detalle del encierro. Nulo si no es mate.
  late final Encierro? encierro = despues.isCheckmate ? _encierro(despues) : null;
}

Hechos hechosDe(Position p, NormalMove m) => Hechos._(p, m);

/// La misma posición con el turno del otro bando. Nula si hay jaque.
Position? pasar(Position p) {
  if (p.isCheck || p.isGameOver) return null;
  final c = p.fen.split(' ');
  c[1] = c[1] == 'w' ? 'b' : 'w';
  c[3] = '-';
  try {
    return posicionDesdeFen(c.join(' '));
  } catch (_) {
    return null;
  }
}

/// Mates en una del bando que no tiene el turno, si pudiera jugar ahora.
List<NormalMove> matesSiPasa(Position p) {
  final q = pasar(p);
  return q == null ? const [] : [for (final m in jugadasLegales(q)) if (q.play(m).isCheckmate) m];
}

Encierro _encierro(Position p) {
  final b = p.board;
  final yo = p.turn;
  final rey = b.kingOf(yo)!;
  final sinRey = b.occupied.diff(SquareSet.fromSquare(rey));
  final propias = <Pieza>[];
  final vigiladas = <Square, Pieza>{};
  for (final q in kingAttacks(rey).squares) {
    if (b.sideAt(q) == yo) {
      propias.add((en: q, papel: b.roleAt(q)!));
    } else {
      final a = b.attacksTo(q, yo.opposite, occupied: sinRey);
      final quien = a.first!;
      vigiladas[q] = (en: quien, papel: b.roleAt(quien)!);
    }
  }
  return Encierro(
    rey: rey,
    atacantes: [for (final q in p.checkers.squares) (en: q, papel: b.roleAt(q)!)],
    propias: propias,
    vigiladas: vigiladas,
  );
}

String _p(Pieza x) => conArticulo(x.papel, x.en);

String textoEncierro(Position p) {
  final e = _encierro(p);
  final yo = p.turn;
  final por = <Pieza, List<Square>>{};
  for (final MapEntry(:key, :value) in e.vigiladas.entries) {
    por.putIfAbsent(value, () => []).add(key);
  }
  final frases = [
    e.atacantes.length > 1
        ? trf('Es jaque doble: lo dan {0}. Solo valdría mover el rey, y no puede.', [enumerar(e.atacantes.map(_p))])
        : trf(
            _femeninas.contains(e.atacantes.single.papel) ? 'El jaque lo da {0}. {1} no pueden capturarla ni tapar el jaque con otra pieza.' : 'El jaque lo da {0}. {1} no pueden capturarlo ni tapar el jaque con otra pieza.',
            [_p(e.atacantes.single), mayuscula(bando(yo))],
          ),
    if (e.propias.isNotEmpty)
      trf(e.propias.length == 1 ? 'Al rey {0} de {1} le estorba su propia pieza en {2}.' : 'Al rey {0} de {1} le estorban sus propias piezas en {2}.', [_color(Role.king, yo), e.rey.name, enumerar(e.propias.map((x) => x.en.name))])
    else
      trf('El rey {0} está en {1}.', [_color(Role.king, yo), e.rey.name]),
    for (final MapEntry(key: x, value: c) in por.entries) trf('{0} le quita {1}.', [mayuscula(_p(x)), enumerar(c.map((q) => q.name))]),
  ];
  return frases.join(' ');
}

/// Explica una jugada en pocas frases. Todo sale de las reglas.
String explicarJugada(Position p, NormalMove m, {bool breve = false}) {
  final h = hechosDe(p, m);
  final san = sanEspanol(p, m);
  final yo = bando(h.mueve), el = bando(h.rival);
  String articulo(Role r) => '${_femeninas.contains(r) ? 'la' : 'el'} ${nombresPieza[r]}';
  final esa = ingles ? 'the ${tr(nombresPieza[h.papelFinal]!)}' : articulo(h.papelFinal);
  final f = <String>[];

  if (h.enroque) {
    f.add(trf(m.to.file > m.from.file ? '{0}: {1} se enrocan en corto.' : '{0}: {1} se enrocan en largo.', [san, yo]));
  } else {
    f.add([
      trf('{0}: {1} {2} va de {3} a {4}', [san, articulo(h.papel), _color(h.papel, h.mueve), m.from.name, m.to.name, tr(nombresPieza[h.papel]!)]),
      if (h.capturada case final c?) trf(' y captura {0} {1}', [_femeninas.contains(c) ? 'una' : 'un', tr(nombresPieza[c]!)]),
      if (m.promotion != null) trf(h.capturada == null ? ' y corona {0}' : '. Además, corona {0}', [tr(nombresPieza[m.promotion]!)]),
      '.',
    ].join());
  }

  if (h.despues.isCheckmate) {
    f.add(tr('Es jaque mate.'));
    if (!breve) f.add(textoEncierro(h.despues));
    return f.join(' ');
  }
  if (h.despues.isStalemate) {
    f.add(trf('{0} no están en jaque, pero no tienen ninguna jugada legal: es ahogado y la partida acaba en tablas.', [mayuscula(el)]));
    return f.join(' ');
  }
  if (h.despues.isInsufficientMaterial) {
    f.add(tr('Ya no quedan piezas suficientes para dar mate: son tablas.'));
    return f.join(' ');
  }

  if (h.daJaque.isNotEmpty) {
    final n = h.respuestas.length;
    f.add([
      h.doble ? tr('Es jaque doble, así que el rey está obligado a moverse') : h.descubierto ? trf('Es jaque a la descubierta: lo da {0}', [_p(h.daJaque.single)]) : tr('Da jaque'),
      n == 1 ? trf('. {0} solo tienen una respuesta legal: {1}.', [mayuscula(el), sanEspanol(h.despues, h.respuestas.single)]) : trf('. {0} tienen {1} respuestas legales.', [mayuscula(el), n]),
    ].join());
  } else if (h.respuestas.length == 1) {
    f.add(trf('No es jaque, pero {0} solo tienen una jugada legal: {1}.', [bando(h.rival), sanEspanol(h.despues, h.respuestas.single)]));
  }
  if (h.capturasDeLaPieza.isNotEmpty && h.papelFinal != Role.pawn && h.papelFinal != Role.king) {
    f.add(trf('{0} se puede capturar con {1}.', [mayuscula(esa), _o(h.capturasDeLaPieza.map((x) => sanEspanol(h.despues, x)))]));
  }
  if (h.amenazasDeMate.isNotEmpty) {
    final q = pasar(h.despues)!;
    final a = h.amenazasDeMate;
    f.add(trf(a.length == 1 ? 'Si {0} no hacen nada, viene {1}, que es mate.' : 'Si {0} no hacen nada, hay mate con {1}.', [el, _o(a.take(3).map((x) => sanEspanol(q, x)))]));
  }
  if (h.clava case final c?) f.add(trf('{0} clava {1}: detrás está su rey.', [mayuscula(esa), _p(c)]));
  if (h.ataca.isNotEmpty) {
    final x = h.ataca;
    f.add(trf('Desde {0} ataca {1}.', [h.destino.name, enumerar(x.map((a) => '${_p(a.pieza)}${a.defendida ? '' : tr(', que nadie defiende')}'))]));
  }
  return f.join(' ');
}

String _o(Iterable<String> x) {
  final l = x.toList();
  return l.length < 2 ? l.join() : '${l.take(l.length - 1).join(', ')} ${tr('o')} ${l.last}';
}

/// Explica una línea entera, jugada a jugada.
List<String> explicarLinea(Position desde, Iterable<NormalMove> jugadas) {
  var p = desde;
  final r = <String>[];
  for (final m in jugadas) {
    final n = '${p.fullmoves}${p.turn == Side.white ? '.' : '…'}';
    r.add('$n${explicarJugada(p, m)}');
    p = p.play(m);
  }
  return r;
}

/// Jugadas de una variante UCI, hasta la primera que no sea legal.
List<NormalMove> leerLinea(Position p, Iterable<String> uci) {
  final r = <NormalMove>[];
  for (final u in uci) {
    final m = leerUci(p, u);
    if (m == null) break;
    r.add(m);
    p = p.play(m);
  }
  return r;
}

String _peones(int n) => n == 1 ? tr('1 punto') : trf('{0} puntos', [n]);

/// Qué cambia en el material al final de una variante. Vacío si no cambia nada.
String balance(Position desde, List<NormalMove> linea) {
  var p = desde;
  for (final m in linea) {
    p = p.play(m);
  }
  final d = material(p) - material(desde);
  if (d == 0) return '';
  return trf('Al final de esa línea {0} han ganado {1} de material.', [bando(d > 0 ? Side.white : Side.black), _peones(d.abs())]);
}

/// Quién está mejor, con la cifra y el material.
String explicarValor(Position p, Valor v) {
  final m = material(p);
  return [
    v.mate != null
        ? trf('Dan mate {0} en {1}.', [bando(v.signo > 0 ? Side.white : Side.black), v.mate!.abs()])
        : trf('{0} La cifra es {1}: el signo + favorece a las blancas y el − a las negras.', [v.explicacion, v.cifra]),
    m == 0 ? tr('Ahora mismo el material está igualado.') : trf('Ahora mismo {0} tienen {1} más de material.', [bando(m > 0 ? Side.white : Side.black), _peones(m.abs())]),
  ].join(' ');
}

/// Compara una jugada con la mejor. Los dos valores son desde las blancas.
String compararJugada({required Position p, required NormalMove jugada, required Valor suya, required NormalMove mejor, required Valor deLaMejor}) {
  final s = p.turn == Side.white ? 1 : -1;
  final a = sanEspanol(p, jugada), b = sanEspanol(p, mejor);
  if (jugada == mejor) return tr('Es la primera opción de Stockfish.');
  final mio = suya.mate == null ? null : suya.mate! * s, otro = deLaMejor.mate == null ? null : deLaMejor.mate! * s;
  if (mio != null && mio < 0) return otro != null && otro < 0 ? trf('Con {0} también se pierde: el rival da mate en {1}.', [a, -mio]) : trf('Es un vuelco: permite mate en {0}. Stockfish prefiere {1}.', [-mio, b]);
  if (otro != null && otro > 0) return mio != null ? trf('También da mate, en {0}. Con {1} es en {2}.', [mio, b, otro]) : trf('Deja pasar un mate: con {0} era mate en {1}.', [b, otro]);
  if (mio != null) return trf('También gana: da mate en {0}.', [mio]);
  if (otro != null) return trf('Stockfish prefiere {0}, pero cambian poco las cosas.', [b]);
  final d = (deLaMejor.cp! - suya.cp!) * s;
  final cuanto = (d / 100).toStringAsFixed(2).replaceAll('.', ingles ? '.' : ',');
  double suyos(Valor v) => s > 0 ? probabilidad(v) : 100 - probabilidad(v);
  return switch (Huella.de(antes: suyos(deLaMejor), despues: suyos(suya), esMejor: false)) {
    Huella.firme || Huella.rescate => trf('Es una buena jugada: para Stockfish vale casi lo mismo que {0}.', [b]),
    Huella.rodeo => trf('Es un rodeo: se puede jugar, pero Stockfish prefiere {0} por {1} puntos.', [b, cuanto]),
    Huella.grieta => trf('Es una grieta: pierde {0} puntos respecto a {1}.', [cuanto, b]),
    Huella.vuelco => trf('Es un vuelco: pierde {0} puntos respecto a {1} y cambia el resultado que se podía esperar.', [cuanto, b]),
  };
}
