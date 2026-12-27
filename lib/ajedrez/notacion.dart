import 'package:dartchess/dartchess.dart';

import '../idioma/idioma.dart';

const _letras = {Role.king: 'R', Role.queen: 'D', Role.rook: 'T', Role.bishop: 'A', Role.knight: 'C'};
const _letrasIngles = {Role.king: 'K', Role.queen: 'Q', Role.rook: 'R', Role.bishop: 'B', Role.knight: 'N'};
const _nombresIngles = {Role.king: 'king', Role.queen: 'queen', Role.rook: 'rook', Role.bishop: 'bishop', Role.knight: 'knight', Role.pawn: 'pawn'};
const nombresPieza = {
  Role.king: 'rey',
  Role.queen: 'dama',
  Role.rook: 'torre',
  Role.bishop: 'alfil',
  Role.knight: 'caballo',
  Role.pawn: 'peón',
};
const _promociones = [Role.queen, Role.rook, Role.bishop, Role.knight];

/// Crea una posición y comprueba que sea legal. Lanza una excepción si no lo es.
Position posicionDesdeFen(String fen) => Chess.fromSetup(Setup.parseFen(fen));

/// Todas las jugadas legales, con las cuatro promociones por separado.
List<NormalMove> jugadasLegales(Position p) => [
  for (final MapEntry(key: de, value: destinos) in p.legalMoves.entries)
    for (final a in destinos.squares)
      if (p.board.roleAt(de) == Role.pawn && (a.rank == Rank.first || a.rank == Rank.eighth))
        for (final r in _promociones) NormalMove(from: de, to: a, promotion: r)
      else
        NormalMove(from: de, to: a),
];

/// dartchess anota el enroque como «el rey va a la torre» (e1h1). El resto del mundo escribe e1g1.
bool esEnroque(Position p, NormalMove m) =>
    p.board.roleAt(m.from) == Role.king && p.board.pieceAt(m.to) == Piece(color: p.turn, role: Role.rook);

/// Casilla a la que llega de verdad la pieza que se mueve.
Square destinoReal(Position p, NormalMove m) =>
    esEnroque(p, m) ? Square.fromCoords(m.to.file > m.from.file ? File.g : File.c, m.from.rank) : m.to;

/// Jugada en UCI, con el enroque habitual.
String aUci(Position p, NormalMove m) => '${m.from.name}${destinoReal(p, m).name}${m.promotion?.letter ?? ''}';

/// Lee una jugada UCI. Nulo si no es legal.
NormalMove? leerUci(Position p, String uci) => jugadasLegales(p).where((m) => aUci(p, m) == uci || m.uci == uci).firstOrNull;

/// Notación algebraica que se muestra: la española, R D T A C, o con la app en inglés, K Q R B N.
String sanEspanol(Position p, Move m) => _san(p, m, ingles);

String _san(Position p, Move m, bool enIngles) {
  final san = p.makeSan(m).$2;
  if (enIngles) return san;
  if (san.startsWith('O-O')) return san.replaceAll('O', '0');
  const mapa = {'K': 'R', 'Q': 'D', 'R': 'T', 'B': 'A', 'N': 'C'};
  return san.split('').map((c) => mapa[c] ?? c).join();
}

/// Descripción hablada, por ejemplo «Caballo de a5 a c6, con jaque».
String describir(Position p, NormalMove m) {
  final papel = p.board.roleAt(m.from)!;
  final despues = p.play(m);
  final jaque = despues.isCheckmate ? tr(', jaque mate') : despues.isCheck ? tr(', con jaque') : '';
  if (esEnroque(p, m)) return '${tr(m.to.file > m.from.file ? 'Enroque corto' : 'Enroque largo')}$jaque';
  final nombre = tr(nombresPieza[papel]!);
  final captura = p.board.pieceAt(m.to) != null || (papel == Role.pawn && m.from.file != m.to.file);
  return [
    trf(captura ? '{0} de {1} captura en {2}' : '{0} de {1} a {2}', ['${nombre[0].toUpperCase()}${nombre.substring(1)}', m.from.name, m.to.name]),
    if (m.promotion != null) trf(' y corona {0}', [tr(nombresPieza[m.promotion]!)]),
    jaque,
  ].join();
}

/// Resultado de interpretar lo que escribe la persona.
sealed class Lectura {
  const Lectura();
}

class LecturaUnica extends Lectura {
  const LecturaUnica(this.jugada);
  final NormalMove jugada;
}

class LecturaAmbigua extends Lectura {
  const LecturaAmbigua(this.opciones);
  final List<NormalMove> opciones;
}

class LecturaIlegal extends Lectura {
  const LecturaIlegal();
}

String _limpiar(String s) => s
    .replaceAll(RegExp(r'[áÁ]'), 'a')
    .replaceAll(RegExp(r'[óÓ]'), 'o')
    .replaceAll(RegExp(r'[+#!?.=]'), '')
    .replaceAll(RegExp(r'[oO]-[oO]-[oO]'), '0-0-0')
    .replaceAll(RegExp(r'[oO]-[oO]'), '0-0')
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

Set<String> _formas(Position p, NormalMove m, bool enIngles) {
  final papel = p.board.roleAt(m.from)!;
  final san = _limpiar(_san(p, m, enIngles));
  final letras = enIngles ? _letrasIngles : _letras;
  final de = m.from.name, a = m.to.name;
  final promo = m.promotion == null ? '' : letras[m.promotion]!;
  final nombre = _limpiar(nombresPieza[papel]!);
  // Sin letra de coronación también se acepta: si hay varias, la app pregunta.
  final colas = m.promotion == null
      ? ['']
      : [
          '', promo, ' $promo', ' corona ${nombresPieza[m.promotion]}', //
          if (enIngles) ...[' promotes to ${_nombresIngles[m.promotion]}', ' promoting to ${_nombresIngles[m.promotion]}'],
        ];
  final letra = letras[papel] ?? '';
  final ingles = _nombresIngles[papel]!;
  final lado = m.to.file > m.from.file ? ['kingside', 'short'] : ['queenside', 'long'];
  return {
    san,
    san.replaceAll('x', ''),
    if (enIngles && esEnroque(p, m))
      for (final x in lado) ...{'castle $x', 'castles $x', '$x castle', '$x castles'},
    for (final c in colas) ...{
      '$letra$a$c',
      if (letra.isNotEmpty) '${letra}x$a$c',
      '$letra$de$a$c',
      '$de$a$c',
      '$de-$a$c',
      '$nombre $a$c',
      '$nombre a $a$c',
      '$nombre $de $a$c',
      '$nombre de $de a $a$c',
      '$nombre por $a$c',
      '$nombre captura $a$c',
      '$nombre captura en $a$c',
      if (enIngles) ...{
        '$ingles $a$c',
        '$ingles to $a$c',
        '$ingles $de $a$c',
        '$ingles from $de to $a$c',
        '$ingles takes $a$c',
        '$ingles takes on $a$c',
        '$ingles captures $a$c',
        '$ingles captures on $a$c',
      },
    },
  };
}

/// Convierte texto en una jugada legal. Nunca adivina: si encajan varias, las devuelve todas.
/// Con la app en inglés se lee la notación inglesa. Para leer el texto del libro, [enIngles] es falso.
Lectura leerJugada(Position p, String texto, {bool? enIngles}) {
  final t = _limpiar(texto);
  if (t.isEmpty) return const LecturaIlegal();
  final legales = jugadasLegales(p);
  final formas = {for (final m in legales) m: _formas(p, m, enIngles ?? ingles)};
  // Las mayúsculas distinguen el alfil (Ab5) del peón (ab5): primero se busca tal cual.
  var hallo = legales.where((m) => formas[m]!.contains(t)).toList();
  if (hallo.isEmpty) {
    final n = t.toLowerCase();
    hallo = legales.where((m) => formas[m]!.any((f) => f.toLowerCase() == n)).toList();
  }
  return switch (hallo.length) {
    0 => const LecturaIlegal(),
    1 => LecturaUnica(hallo.single),
    _ => LecturaAmbigua(hallo),
  };
}

/// Piezas de un bando en el orden habitual: rey, dama, torre, alfil, caballo, peón.
List<({String nombre, String casilla})> piezasDe(Position p, Side bando) => [
  for (final r in [Role.king, Role.queen, Role.rook, Role.bishop, Role.knight, Role.pawn])
    for (final q in p.board.piecesOf(bando, r).squares) (nombre: nombresPieza[r]!, casilla: q.name),
];

/// «12.345», o en inglés «12,345».
String enMiles(int n) => '$n'.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}${ingles ? ',' : '.'}');
