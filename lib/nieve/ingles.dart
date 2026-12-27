/// Lo propio del inglés: entender lo que se escribe y redactar lo que se calcula con las reglas.
/// El texto fijo va con tr() y sus traducciones en idioma/en_nieve.dart.
library;

import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/explicacion.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/repaso.dart' show probabilidad;
import '../ajedrez/huellas.dart';
import '../idioma/idioma.dart';
import '../pantallas/armazon.dart' show Seccion;
import 'aperturas.dart';
import 'charla.dart';
import 'glosario.dart';
import 'intencion.dart';

// ───── Cómo se dicen las jugadas y los nombres ─────

const piezasEnIngles = {Role.king: 'king', Role.queen: 'queen', Role.rook: 'rook', Role.bishop: 'bishop', Role.knight: 'knight', Role.pawn: 'pawn'};
const _puntos = {Role.pawn: 1, Role.knight: 3, Role.bishop: 3, Role.rook: 5, Role.queen: 9, Role.king: 100};

/// La jugada escrita: con K Q R B N en inglés y R D T A C en español.
String sanIdioma(Position p, Move m) => ingles ? p.makeSan(m).$2 : sanEspanol(p, m);

String describirIdioma(Position p, NormalMove m) {
  if (!ingles) return describir(p, m);
  final r = p.board.roleAt(m.from)!, q = p.play(m);
  final jaque = q.isCheckmate ? ', checkmate' : q.isCheck ? ', with check' : '';
  if (esEnroque(p, m)) return 'Castles ${m.to.file > m.from.file ? 'kingside' : 'queenside'}$jaque';
  final captura = p.board.pieceAt(m.to) != null || (r == Role.pawn && m.from.file != m.to.file);
  return [
    '${mayuscula(piezasEnIngles[r]!)} from ${m.from.name} ${captura ? 'takes on' : 'to'} ${m.to.name}',
    if (m.promotion != null) ' and promotes to a ${piezasEnIngles[m.promotion]}',
    jaque,
  ].join();
}

String bandoIdioma(Side s) => !ingles ? bando(s) : s == Side.white ? 'White' : 'Black';

String conArticuloIdioma(Role r, Square q) => ingles ? 'the ${piezasEnIngles[r]} on ${q.name}' : conArticulo(r, q);

/// «12,345».
String enMilesIdioma(int n) => ingles ? enMiles(n).replaceAll('.', ',') : enMiles(n);

/// «Volumen I, capítulo 7» → «Volume I, chapter 7».
String lugarIdioma(String s) => ingles ? s.replaceAll('Volumen', 'Volume').replaceAll('Capítulo', 'Chapter').replaceAll('capítulo', 'chapter').replaceAll('página', 'page') : s;

String _y(Iterable<String> x, [String nexo = 'and']) {
  final l = x.toList();
  return l.length < 2 ? l.join() : '${l.take(l.length - 1).join(', ')} $nexo ${l.last}';
}

String _la(Pieza x) => conArticuloIdioma(x.papel, x.en);

// ───── Lo que se calcula con las reglas ─────

String textoEncierroIdioma(Position p) {
  if (!ingles) return textoEncierro(p);
  final b = p.board, yo = p.turn, rey = b.kingOf(yo)!;
  final sinRey = b.occupied.diff(SquareSet.fromSquare(rey));
  final atacantes = <Pieza>[for (final q in p.checkers.squares) (en: q, papel: b.roleAt(q)!)];
  final propias = <Square>[];
  final por = <Pieza, List<Square>>{};
  for (final q in kingAttacks(rey).squares) {
    if (b.sideAt(q) == yo) {
      propias.add(q);
    } else {
      final a = b.attacksTo(q, yo.opposite, occupied: sinRey).first!;
      por.putIfAbsent((en: a, papel: b.roleAt(a)!), () => []).add(q);
    }
  }
  final color = yo == Side.white ? 'white' : 'black';
  return [
    atacantes.length > 1
        ? 'It is a double check, given by ${_y(atacantes.map(_la))}. Only a king move would help, and there is none.'
        : 'The check comes from ${_la(atacantes.single)}. ${bandoIdioma(yo)} cannot capture it or block the check with another piece.',
    if (propias.isNotEmpty)
      'The $color king on ${rey.name} is blocked by its own ${propias.length == 1 ? 'piece' : 'pieces'} on ${_y(propias.map((q) => q.name))}.'
    else
      'The $color king is on ${rey.name}.',
    for (final MapEntry(key: x, value: c) in por.entries) '${mayuscula(_la(x))} takes away ${_y(c.map((q) => q.name))}.',
  ].join(' ');
}

String explicarJugadaIdioma(Position p, NormalMove m) {
  if (!ingles) return explicarJugada(p, m);
  final h = hechosDe(p, m);
  final san = sanIdioma(p, m);
  final yo = bandoIdioma(h.mueve), el = bandoIdioma(h.rival);
  final esa = 'the ${piezasEnIngles[h.papelFinal]}';
  final f = <String>[];

  if (h.enroque) {
    f.add('$san: $yo castles ${m.to.file > m.from.file ? 'kingside' : 'queenside'}.');
  } else {
    f.add([
      '$san: the ${h.mueve == Side.white ? 'white' : 'black'} ${piezasEnIngles[h.papel]} goes from ${m.from.name} to ${m.to.name}',
      if (h.capturada != null) ' and captures a ${piezasEnIngles[h.capturada]}',
      if (m.promotion != null) '${h.capturada == null ? ' and' : '. It also'} promotes to a ${piezasEnIngles[m.promotion]}',
      '.',
    ].join());
  }
  if (h.despues.isCheckmate) return [...f, 'It is checkmate.', textoEncierroIdioma(h.despues)].join(' ');
  if (h.despues.isStalemate) return [...f, '$el is not in check but has no legal move: it is stalemate and the game is drawn.'].join(' ');
  if (h.despues.isInsufficientMaterial) return [...f, 'There is not enough material left to mate: it is a draw.'].join(' ');

  if (h.daJaque.isNotEmpty) {
    final n = h.respuestas.length;
    final como = h.doble ? 'It is a double check, so the king has to move' : h.descubierto ? 'It is a discovered check, given by ${_la(h.daJaque.single)}' : 'It gives check';
    f.add('$como. $el has ${n == 1 ? 'only one legal reply: ${sanIdioma(h.despues, h.respuestas.single)}' : '$n legal replies'}.');
  } else if (h.respuestas.length == 1) {
    f.add('It is not check, but $el has only one legal move: ${sanIdioma(h.despues, h.respuestas.single)}.');
  }
  if (h.capturasDeLaPieza.isNotEmpty && h.papelFinal != Role.pawn && h.papelFinal != Role.king) {
    f.add('${mayuscula(esa)} can be captured with ${_y(h.capturasDeLaPieza.map((x) => sanIdioma(h.despues, x)), 'or')}.');
  }
  if (h.amenazasDeMate.isNotEmpty) {
    final q = pasar(h.despues)!;
    final a = h.amenazasDeMate;
    final cuales = _y(a.take(3).map((x) => sanIdioma(q, x)), 'or');
    f.add('If $el does nothing, ${a.length == 1 ? '$cuales is coming, and it is mate' : 'there is mate with $cuales'}.');
  }
  if (h.clava case final c?) f.add('${mayuscula(esa)} pins ${_la(c)}: the king is behind it.');
  if (h.ataca.isNotEmpty) {
    f.add('From ${h.destino.name} it attacks ${_y(h.ataca.map((a) => '${_la(a.pieza)}${a.defendida ? '' : ', which is undefended'}'))}.');
  }
  return f.join(' ');
}

List<String> explicarLineaIdioma(Position desde, Iterable<NormalMove> jugadas) {
  if (!ingles) return explicarLinea(desde, jugadas);
  var p = desde;
  final r = <String>[];
  for (final m in jugadas) {
    r.add('${p.fullmoves}${p.turn == Side.white ? '.' : '…'}${explicarJugadaIdioma(p, m)}');
    p = p.play(m);
  }
  return r;
}

/// «1.e4 e5 2.Nf3».
List<String> numerarIdioma(Position desde, List<NormalMove> l) {
  var p = desde;
  final r = <String>[];
  for (final (i, m) in l.indexed) {
    r.add('${p.turn == Side.white ? '${p.fullmoves}.' : i == 0 ? '${p.fullmoves}…' : ''}${sanIdioma(p, m)}');
    p = p.play(m);
  }
  return r;
}

String _puntosDe(int n) => n == 1 ? '1 point' : '$n points';

String balanceIdioma(Position desde, List<NormalMove> linea) {
  if (!ingles) return balance(desde, linea);
  var p = desde;
  for (final m in linea) {
    p = p.play(m);
  }
  final d = material(p) - material(desde);
  return d == 0 ? '' : 'At the end of that line ${d > 0 ? 'White' : 'Black'} has won ${_puntosDe(d.abs())} of material.';
}

String explicarValorIdioma(Position p, Valor v) {
  if (!ingles) return explicarValor(p, v);
  final m = material(p);
  final lado = v.signo > 0 ? 'White' : 'Black';
  final String quien;
  if (v.mate != null) {
    quien = '$lado mates in ${v.mate!.abs()}.';
  } else {
    final x = v.cp!.abs();
    final juicio = x < Valor.margen ? 'It is about equal.' : x < 150 ? '$lado is slightly better.' : x < 400 ? '$lado is better.' : '$lado is much better.';
    quien = '$juicio The score is ${v.cifra.replaceAll(',', '.')}: the + sign favours White and the − sign Black.';
  }
  return '$quien ${m == 0 ? 'Material is level.' : '${m > 0 ? 'White' : 'Black'} has ${_puntosDe(m.abs())} more material.'}';
}

String compararJugadaIdioma({required Position p, required NormalMove jugada, required Valor suya, required NormalMove mejor, required Valor deLaMejor}) {
  if (!ingles) return compararJugada(p: p, jugada: jugada, suya: suya, mejor: mejor, deLaMejor: deLaMejor);
  final s = p.turn == Side.white ? 1 : -1;
  final a = sanIdioma(p, jugada), b = sanIdioma(p, mejor);
  if (jugada == mejor) return 'It is Stockfish’s first choice.';
  final mio = suya.mate == null ? null : suya.mate! * s, otro = deLaMejor.mate == null ? null : deLaMejor.mate! * s;
  if (mio != null && mio < 0) return otro != null && otro < 0 ? '$a loses too: the opponent mates in ${-mio}.' : 'It turns the game around: it allows mate in ${-mio}. Stockfish prefers $b.';
  if (otro != null && otro > 0) return mio != null ? 'It mates too, in $mio. With $b it is in $otro.' : 'It misses a mate: $b was mate in $otro.';
  if (mio != null) return 'It wins too: it mates in $mio.';
  if (otro != null) return 'Stockfish prefers $b, but it changes little.';
  final cuanto = ((deLaMejor.cp! - suya.cp!) * s / 100).toStringAsFixed(2);
  double suyos(Valor v) => s > 0 ? probabilidad(v) : 100 - probabilidad(v);
  return switch (Huella.de(antes: suyos(deLaMejor), despues: suyos(suya), esMejor: false)) {
    Huella.firme || Huella.rescate => 'It is a good move: for Stockfish it is worth almost the same as $b.',
    Huella.rodeo => 'It is a detour: it is playable, but Stockfish prefers $b by $cuanto points.',
    Huella.grieta => 'It is a crack: it loses $cuanto points compared with $b.',
    Huella.vuelco => 'It turns the game around: it loses $cuanto points compared with $b and changes the expected result.',
  };
}

/// Puntos que vale cada pieza, para quien quiera ordenarlas.
int puntosDe(Role r) => _puntos[r]!;

// ───── Aperturas ─────

/// Nombre en inglés y, si hace falta, otras formas de decirlo. La clave es el nombre de [aperturas].
const aperturasEnIngles = <String, List<String>>{
  'Apertura italiana': ['Italian Game', 'italian'],
  'Giuoco piano': ['Giuoco Piano'],
  'Gambito Evans': ['Evans Gambit', 'evans'],
  'Defensa de los dos caballos': ['Two Knights Defense', 'two knights'],
  'Apertura española': ['Ruy Lopez', 'spanish opening', 'spanish game', 'spanish'],
  'Española cerrada': ['Closed Ruy Lopez', 'closed spanish'],
  'Española, variante del cambio': ['Ruy Lopez, Exchange Variation', 'exchange ruy lopez', 'exchange spanish', 'ruy lopez exchange'],
  'Española, defensa berlinesa': ['Ruy Lopez, Berlin Defense', 'berlin'],
  'Española, ataque Marshall': ['Ruy Lopez, Marshall Attack', 'marshall'],
  'Apertura escocesa': ['Scotch Game', 'scotch'],
  'Apertura de los cuatro caballos': ['Four Knights Game', 'four knights'],
  'Defensa Petrov': ['Petrov Defense', 'petrov', 'petroff', 'russian defense'],
  'Defensa Philidor': ['Philidor Defense', 'philidor'],
  'Gambito de rey': ['King’s Gambit', 'kings gambit'],
  'Apertura vienesa': ['Vienna Game', 'vienna'],
  'Apertura de alfil': ['Bishop’s Opening', 'bishops opening'],
  'Defensa siciliana': ['Sicilian Defense', 'sicilian'],
  'Siciliana, variante Najdorf': ['Sicilian, Najdorf Variation', 'najdorf'],
  'Siciliana, variante del dragón': ['Sicilian, Dragon Variation', 'dragon'],
  'Siciliana, variante Scheveningen': ['Sicilian, Scheveningen Variation', 'scheveningen'],
  'Siciliana, variante Sveshnikov': ['Sicilian, Sveshnikov Variation', 'sveshnikov'],
  'Siciliana cerrada': ['Closed Sicilian'],
  'Siciliana, variante Alapin': ['Sicilian, Alapin Variation', 'alapin'],
  'Defensa francesa': ['French Defense', 'french'],
  'Francesa, variante del avance': ['French, Advance Variation', 'french advance', 'advance french'],
  'Francesa, variante Winawer': ['French, Winawer Variation', 'winawer'],
  'Francesa, variante Tarrasch': ['French, Tarrasch Variation', 'french tarrasch'],
  'Defensa Caro-Kann': ['Caro-Kann Defense', 'caro kann'],
  'Caro-Kann, variante del avance': ['Caro-Kann, Advance Variation', 'caro kann advance', 'advance caro kann'],
  'Defensa escandinava': ['Scandinavian Defense', 'scandinavian'],
  'Defensa Pirc': ['Pirc Defense', 'pirc'],
  'Defensa moderna': ['Modern Defense', 'modern defence'],
  'Defensa Alekhine': ['Alekhine Defense', 'alekhines defense', 'alekhine'],
  'Gambito de dama': ['Queen’s Gambit', 'queens gambit'],
  'Gambito de dama aceptado': ['Queen’s Gambit Accepted', 'queens gambit accepted'],
  'Gambito de dama rehusado': ['Queen’s Gambit Declined', 'queens gambit declined'],
  'Defensa eslava': ['Slav Defense', 'slav'],
  'Defensa semieslava': ['Semi-Slav Defense', 'semi slav'],
  'Sistema Londres': ['London System', 'london'],
  'Apertura catalana': ['Catalan Opening', 'catalan'],
  'Defensa nimzoindia': ['Nimzo-Indian Defense', 'nimzo indian', 'nimzo'],
  'Defensa india de dama': ['Queen’s Indian Defense', 'queens indian'],
  'Defensa india de rey': ['King’s Indian Defense', 'kings indian'],
  'Defensa Grünfeld': ['Grünfeld Defense', 'grunfeld'],
  'Benoni moderna': ['Modern Benoni', 'benoni'],
  'Gambito Benko': ['Benko Gambit', 'benko', 'volga gambit'],
  'Gambito Budapest': ['Budapest Gambit', 'budapest'],
  'Defensa holandesa': ['Dutch Defense', 'dutch'],
  'Apertura inglesa': ['English Opening'],
  'Apertura Réti': ['Réti Opening', 'reti'],
  'Apertura Bird': ['Bird’s Opening', 'birds opening'],
};

/// El nombre que se enseña. Los que solo conoce el explorador se quedan en español.
String aperturaIdioma(String nombre) => ingles ? aperturasEnIngles[nombre]?.first ?? nombre : nombre;

String _llano(String s) => simplificar(s.replaceAll(RegExp('[\'’]'), '').replaceAll('defence', 'defense')).replaceAll('-', ' ');

/// Apertura nombrada en inglés. Gana el nombre más largo.
Apertura? aperturaEnIngles(String t) {
  final x = ' ${_llano(t).replaceAll('defence', 'defense')} ';
  (int, String)? mejor;
  for (final MapEntry(key: es, value: nombres) in aperturasEnIngles.entries) {
    for (final n in nombres) {
      final c = _llano(n);
      if (c.length > (mejor?.$1 ?? 0) && x.contains(' $c ')) mejor = (c.length, es);
    }
  }
  return mejor == null ? null : aperturas.firstWhere((a) => a.nombre == mejor!.$2);
}

// ───── Glosario ─────

const _claves = <String, List<String>>{
  'Mate del pasillo': ['back rank mate', 'back rank', 'corridor mate'],
  'Mate de la escalera': ['ladder mate', 'staircase mate', 'ladder'],
  'Mate de Anastasia': ['anastasias mate', 'anastasia'],
  'Mate árabe': ['arabian mate'],
  'Mate de Boden': ['bodens mate', 'boden'],
  'Mate de Morphy': ['morphys mate', 'morphy'],
  'Red de mate': ['mating net', 'mating nets'],
  'Mate de la coz': ['smothered mate'],
  'Jaque mate': ['checkmate', 'check mate', 'mate'],
  'Ahogado': ['stalemate'],
  'Jaque doble': ['double check'],
  'Jaque a la descubierta': ['discovered check', 'discovered attack'],
  'Jaque': ['check'],
  'Clavada': ['pin', 'pins', 'pinned', 'absolute pin', 'relative pin'],
  'Enfilada': ['skewer', 'skewers', 'x ray'],
  'Horquilla': ['fork', 'forks', 'double attack'],
  'Desviación': ['deflection', 'deflect'],
  'Sobrecarga': ['overloading', 'overload', 'overloaded piece'],
  'Sacrificio': ['sacrifice', 'sacrifices'],
  'Enroque': ['castling', 'castle'],
  'Captura al paso': ['en passant'],
  'Coronación': ['promotion', 'promote', 'promoting'],
  'Tablas': ['draw', 'drawn game', 'draws'],
  'Oposición': ['opposition'],
  'Peón pasado': ['passed pawn', 'passed pawns'],
  'Caballo': ['knight', 'knights'],
  'Alfil': ['bishop', 'bishops'],
  'Torre': ['rook', 'rooks'],
  'Dama': ['queen', 'queens'],
  'Rey': ['king'],
  'Peón': ['pawn', 'pawns'],
  'Notación': ['notation', 'algebraic'],
  'Stockfish': ['stockfish', 'engine'],
};

/// Términos nombrados en inglés, los más largos primero.
List<Termino> terminosEnIngles(String t) {
  final todas = [for (final e in _claves.entries) for (final c in e.value) (c, e.key)]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  var resto = t;
  final hallados = <String, int>{};
  for (final (c, nombre) in todas) {
    final m = RegExp('\\b$c\\b').firstMatch(resto);
    if (m == null) continue;
    hallados.putIfAbsent(nombre, () => m.start);
    resto = resto.replaceRange(m.start, m.end, '_' * (m.end - m.start));
  }
  final orden = hallados.keys.toList()..sort((a, b) => hallados[a]!.compareTo(hallados[b]!));
  return [for (final n in orden.take(3)) glosario.firstWhere((x) => x.nombre == n)];
}

// ───── Lo que se escribe ─────

const _numeros = ['one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty'];

/// Texto en inglés, en minúsculas, sin apóstrofos ni signos y con las cifras en su sitio.
String llanoIngles(String s) {
  final w = simplificar(s.replaceAll(RegExp('[\'’]'), '')).split(' ');
  for (var i = 1; i < w.length; i++) {
    if (const {'volume', 'chapter', 'topic', 'exercise', 'page', 'level', 'number'}.contains(w[i - 1])) {
      final n = _numeros.indexOf(w[i]);
      if (n >= 0) w[i] = '${n + 1}';
    }
  }
  return w.join(' ');
}

const _sanIngles = {'K': 'R', 'Q': 'D', 'R': 'T', 'B': 'A', 'N': 'C'};
const _piezas = {'knight': 'caballo', 'bishop': 'alfil', 'rook': 'torre', 'queen': 'dama', 'king': 'rey', 'pawn': 'peon'};

/// Pasa una jugada dicha o escrita en inglés a la forma que entiende el lector de jugadas.
String jugadaAEspanol(String s) => s
    // «Nf3», «Bxc4», «Raxd1»: cambia la letra de la pieza.
    .replaceAllMapped(RegExp(r'(?<![A-Za-z])([KQRBN])(?=[a-h]?[1-8]?x?[a-h][1-8])'), (m) => _sanIngles[m[1]]!)
    .replaceAllMapped(RegExp(r'=([QRBN])'), (m) => '=${_sanIngles[m[1]]}')
    .replaceAll(RegExp(r'\b(?:castles? (?:short|kingside|king side)|(?:short|kingside) castl(?:e|ing))\b', caseSensitive: false), '0-0')
    .replaceAll(RegExp(r'\b(?:castles? (?:long|queenside|queen side)|(?:long|queenside) castl(?:e|ing))\b', caseSensitive: false), '0-0-0')
    .replaceAllMapped(RegExp(r'\b(knight|bishop|rook|queen|king|pawn)\b', caseSensitive: false), (m) => _piezas[m[1]!.toLowerCase()]!)
    .replaceAll(RegExp(r'\b(?:takes|captures|x)\s+(?:on\s+)?(?=[a-h][1-8])', caseSensitive: false), 'captura en ')
    .replaceAll(RegExp(r'\bfrom\b', caseSensitive: false), 'de')
    .replaceAll(RegExp(r'\bto\s+(?=[a-h][1-8])', caseSensitive: false), 'a ')
    .replaceAll(RegExp(r'\b(?:the|my|on)\b ?', caseSensitive: false), '');

const _ir = r'^(?:please )?(?:nieve )?(?:(?:can|could) you |i want to |i wanna |lets )?(?:open|go|go to|take me|show|show me|see|view|enter|return|go back)(?: (?:to|the|my|a|screen|section|tab))* ';
const _destinos = <String, Object>{
  'home|start screen': Seccion.inicio,
  'books?|library': Seccion.libro,
  'train|training|exercises': Seccion.entrenar,
  'analy[sz]er|analysis|analysis board|board': Seccion.analizar,
  'chat|nieve': Seccion.nieve,
  'progress|stats|statistics': Seccion.progreso,
  'notes?|notebook': Seccion.notas,
  'settings|options|preferences': Seccion.ajustes,
  'calendar': Zona.calendario,
  'path|road': Zona.camino,
  'lessons?|classes': Zona.lecciones,
  'monthly report|report': Zona.informe,
  '(?:my )?(?:losses|mistakes|defeats)': Zona.derrotas,
  'certificates?': Zona.certificados,
};

/// Lo que se entiende en inglés. Nulo si no se reconoce nada: entonces se prueba como español.
Intencion? interpretarIngles(String texto, Position p, {bool enMesa = false}) {
  final t = llanoIngles(texto);
  if (t.isEmpty) return null;
  bool hay(String r) => RegExp(r).hasMatch(t);
  int? numero(String palabra) => int.tryParse(RegExp('\\b$palabra (?:number )?(\\d+)').firstMatch(t)?[1] ?? '');

  final nota = RegExp(
    r'^\s*(?:(?:hi|hey|hello),?\s+)?(?:nieve[,\s]+)?(?:please,?\s+)?(?:(?:take|make|add|write|save|create|leave)\s+(?:(?:a|an|another)\s+)?note|note\s+down|write\s+(?:this\s+)?down|jot\s+(?:this\s+)?down|note)(?=[\s:,]|$)'
    r'(?:\s+(?:on|in|about|to|for)\s+(?:(?:my|this|the)\s+)?(?:open\s+)?(?:exercise|page|book))?(?=[\s:,]|$)[\s:,]*(?:(?:that|saying)\s+)?(.*)$',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(texto);
  if (nota != null) return Anotar(mayusculaInicial(nota[1]!.trim()));

  if (hay(r'\b(?:mark|tick|check off|count|set|register|record)\b.*\b(?:exercise|puzzle|it|this|one)\b.*\b(?:done|solved|completed?|passed|finished)\b|\bmark\b.*\b(?:done|solved|completed?|passed)\b|\bmark (?:the |this |my )?(?:exercise|puzzle)\b')) return const MarcarHecho();

  if (hay(r'\b(?:quiz me|test me|ask me (?:some |a few )?questions?|give me a (?:quiz|test))\b')) {
    final tema = terminosEnIngles(t).map((x) => x.nombre).join(' ');
    return TomarLeccion(capitulo: numero('chapter'), tema: tema);
  }
  if (hay(r'\b(?:summari[sz]e|summary of|explain|whats|what is)\b.*\b(?:this |the )?page\b')) return ResumirPagina(numero('page'));

  if (numero('exercise') ?? numero('puzzle') case final n?) {
    final donde = [if (numero('volume') case final v?) 'volumen $v, ', if (numero('chapter') case final c?) 'capítulo $c, '].join();
    return AbrirEjercicio('$donde${donde.isEmpty ? '' : 'ejercicio '}$n');
  }
  if (numero('page') case final n?) return AbrirPagina(n);

  if (hay(r'^(?:nieve )?(?:bye|goodbye|good bye|see you(?: later)?|hang up)\b|\b(?:end|hang up) the call\b')) return const Colgar();
  if (hay(r'^(?:lets |i want to )?(?:train|practice)(?: (?:today|now|with you|a bit))*$|\bstart (?:the )?training\b')) return const Hoy(empezar: true);
  for (final MapEntry(:key, :value) in _destinos.entries) {
    if (hay('$_ir(?:$key)(?: (?:screen|section|tab))?(?: please)?\$')) return value is Seccion ? Ir(value) : IrAZona(value as Zona);
  }
  if (hay(r'\b(?:analy[sz]e|review|open|show|look at)\b.*\b(?:last|latest) game\b')) return const AnalizarUltima();
  final color = switch (RegExp(r'\b(?:with|as) (?:the )?(white|black)\b').firstMatch(t)?[1]) {
    'white' => Side.white,
    'black' => Side.black,
    _ => null,
  };
  if (hay(r'\bblindfold(?:ed)?\b') && !hay(r'^(?:what is|how|why)\b')) return JugarPartida(nivel: numero('level'), color: color, aCiegas: true);
  if (hay(r'\b(?:lets play|i want to play|i wanna play|play with me|play (?:a )?(?:game|match)|play against you|start a (?:new )?game|new game)\b') && jugadaEn(Chess.initial, jugadaAEspanol(texto)) == null) return JugarPartida(nivel: numero('level'), color: color);
  if (hay(r'\bwhat (?:should i|do i) (?:do|have to do) today\b|\bwhats (?:up )?for today\b')) return const Hoy(empezar: false);

  if (hay(r'^(?:nieve )?(?:draw|a draw)$|\b(?:offer|propose|accept|take|want|agree to)(?: you)?(?: a)? draw\b|\bdraw\s*(?:offer|then)\b|\bshall we (?:call it a )?draw\b')) return const PedirTablas();
  if (hay(r'\b(?:i resign|i give up|i want to resign)\b|^resign$')) return const Rendirse();
  if (enMesa && hay(r'\b(?:tell me|give me|show me) the (?:best )?move\b')) return const Soplar();
  if (hay(r'^(?:please )?(?:undo|take (?:it |that |the move )?back|go back one move)\b|\bcan i (?:undo|take (?:it |that |the move )?back)\b|\btakeback\b')) return const Deshacer();

  if (hay(r'\b(?:books?|chapter)\b') && hay(r'\b(?:book|books|chapter)\b.*\b(?:say|says|about)\b|\b(?:search|look up|find|read)\b.*\bbooks?\b|\bwhat does the book\b')) {
    final temas = terminosEnIngles(t.replaceAll(RegExp(r'\bbooks?\b'), ' '));
    return BuscarEnLibro(temas.map((x) => x.nombre.toLowerCase()).join(' '));
  }

  // Aperturas.
  final apertura = aperturaEnIngles(t);
  if (hay(r'\bwhat (?:opening|defense|defence) (?:is (?:this|that|it)|am i|are we|did (?:i|we)|have (?:i|we))\b|\bname of this opening\b|\b(?:most (?:popular|common|played)|usually played)\b.*\b(?:here|now|position)\b')) return const SaberApertura(null);
  if (apertura != null) {
    if (hay(r'\b(?:set up|put|show|load|place|open|lets (?:see|try|look at))\b') || _llano(t).replaceAll(RegExp(r'\b(?:the|opening|defense|defence)\b'), '').trim().split(RegExp(r'\s+')).length <= 2 && !hay(r'\b(?:what|how|why|tell|about)\b')) return PedirApertura(apertura);
    if (hay(r'\b(?:what|how|why|tell|about|explain|statistics|stats|ideas?|plans?|learn|study|against|know)\b')) return SaberApertura(apertura);
  }
  if (hay(r'\b(?:show|set up|load|put)\b.*\b(?:an? )?(?:opening|defense|defence|gambit)\b')) return const PedirApertura(null);

  // Preguntas sobre las reglas: nombran el enroque o una pieza, pero no son una jugada.
  final regla = hay(r'^(?:what is|whats|what are|how|when|why|can you|can i castle|can the|is it (?:legal|allowed))\b');
  final jugada = jugadaEn(p, jugadaAEspanol(texto));
  if (jugada != null) {
    final op = switch (jugada) {
      LecturaUnica(:final jugada) => [jugada],
      LecturaAmbigua(:final opciones) => opciones,
      LecturaIlegal() => null,
    };
    if (op == null) return JugadaIlegal(texto.trim());
    final probar = hay(r'\b(?:what if|what about|how about|is .*(?:good|bad)|should i|can i|why|explain|i think|do you think)\b');
    return probar ? ProbarJugada(op) : ProponerJugada(op);
  }

  final tema = temaEnIngles(t, enMesa: enMesa);
  if (enMesa && tema != null) return Charlar(tema);
  if (saberEnIngles(t) case final s?) return Saber(tr(s));

  if (hay(r'\bwho(?:s| is)?\b.*\b(?:winning|better|ahead|advantage)\b|\b(?:am i|are you) (?:winning|losing|better|ahead)\b|\b(?:im|i am) (?:winning|losing)\b|\b(?:evaluate|evaluation|assess)\b|\bhows (?:the|this) (?:game|position)\b|\bhow is (?:the|this) (?:game|position)\b|\b(?:explain|describe) (?:the |this )?position\b')) return const QuienEstaMejor();
  if (hay(r'^(?:and )?(?:was (?:it|that)(?: a)? (?:good|bad)(?: move)?|did i (?:get it right|make a mistake))\b')) return const JuzgarUltima();
  if (hay(r'\bthreat|\bwhat (?:does|is) (?:my opponent|black|white) (?:want|planning|threatening|up to)\b')) return const Amenazas();
  if (hay(r'\b(?:hint|clue)\b')) return enMesa ? const Charlar(Tema.queTactica) : const MejorJugada();
  if (hay(r'\b(?:i )?(?:dont|do not) (?:want|wanna) (?:to )?(?:keep )?(?:play|playing)\b')) return Saber(tr('De acuerdo, lo dejamos por ahora.'));
  if (hay(r'\bwhat(?:s| is) (?:the|my) plan(?: here| now| in this position)?$')) return const MejorJugada();
  if (hay(r'\bbest moves?\b|\bwhat (?:should|do|can|would) (?:i|you) (?:play|move|do here)\b|\b(?:recommend|suggest) (?:a )?move\b|\banaly[sz]e\b')) return const MejorJugada();
  if (hay(r'\bwhat (?:should|can) i (?:study|practice|review|train)\b|\bwhich exercise\b|\bwhat exercise\b|\bnext exercise\b')) return const QueEstudiar();
  if (hay(r'\b(?:my progress|my streak|how am i doing|my stats)\b|\bhow many\b.*\b(?:exercises?|puzzles?)\b')) return VerProgreso(hay(r'\byesterday\b') ? 1 : hay(r'\btoday\b') ? 0 : null);
  if (hay(r'\bexplain\b.*\b(?:line|solution|variation|game|moves)\b')) return const ExplicarLinea();
  if (hay(r'\b(?:last|that|this) move\b') || t == 'explain' || t == 'why') return const ExplicarUltima();

  final terminos = terminosEnIngles(t);
  if (terminos.isNotEmpty &&
      (regla || hay(r'\b(?:explain|define|definition|meaning|mean|difference|rule|rules|tell me about|can i)\b') || t.replaceFirst(RegExp(r'^(?:the|a|an) '), '').split(' ').length <= 2)) {
    return Definir(terminos);
  }
  if (hay(r'^(?:hi|hello|hey|good (?:morning|afternoon|evening))\b')) return const Saludar();
  if (hay(r'\b(?:thanks|thank you)\b')) return const Agradecer();
  if (hay(r'\bhelp\b|\bwhat can you do\b|\bwho are you\b')) return const PedirAyuda();
  if (tema != null) return Charlar(tema);
  if (enMesa && comentarioEnIngles(t)) return const Charlar(null);
  return null;
}

// ───── Charla ─────

const _temas = <Tema, String>{
  Tema.animo: r'^(?:how are you(?: doing)?|how(?:s| is) it going|whats up|you ok(?:ay)?)$',
  Tema.favorita: r'\bfavou?rite\b|\bdo you like\b',
  Tema.broma: r'\b(?:joke|make me laugh|something funny)\b',
  Tema.risa: r'^(?:(?:ha|he)+|(?:ha|he)+ .*|lol.*)$',
  Tema.asentir: r'^(?:ok|okay|alright|fine|good|sure|yes|i see|interesting|great|got it)$',
  Tema.creePerder: r'\b(?:i think )?(?:im|i am) (?:really |a bit |clearly )?(?:losing|worse|lost|behind)\b|\byoure (?:winning|beating me)\b|\bi(?:m going to| will|ll) lose\b',
  Tema.creeGanar: r'\b(?:im|i am) (?:really |a bit |clearly )?(?:winning|better|ahead)\b|\bi have (?:the |an )?advantage\b|\bi(?:m going to| will|ll| can) (?:win|beat you)\b',
  Tema.creeIgual: r'\b(?:were|we are|its|it is) (?:about |pretty |almost )?(?:even|equal|level|balanced)\b',
  Tema.error: r'\b(?:i (?:made a mistake|messed up|blundered|missed|didnt see)|my (?:mistake|blunder)|oops)\b',
  Tema.elogio: r'\b(?:you play (?:really |very )?well|youre (?:so |very )?(?:good|strong|smart|great)|well played|good move nieve)\b',
  Tema.jugadaPropia: r'\b(?:good|great|nice|excellent|brilliant|bad|strong)\b.*\b(?:move|tactic|attack|idea|sacrifice)\b|\bi played (?:well|badly)\b',
  Tema.queTactica: r'\b(?:hint|clue|tactic|plan|strategy|advice|tip)s?\b|\bhelp me\b|\bwhat (?:could|should) i try\b',
  Tema.tristeza: r'\b(?:im|i am|i feel) (?:very |a bit |so )?(?:sad|down|depressed|lonely)\b|\bbad day\b',
  Tema.nervios: r'\b(?:nervous|stressed|pressure|scared|tense|anxious)\b',
  Tema.cansancio: r'\b(?:tired|sleepy|bored|exhausted)\b',
  Tema.dificil: r'\b(?:difficult|hard|complicated|i dont know what to (?:do|play|move)|im stuck)\b',
  Tema.partida: r'\bwhat do you think\b|\byour opinion\b|\bhow (?:does it look|am i doing|are we doing)\b',
};

Tema? temaEnIngles(String t, {required bool enMesa}) {
  for (final MapEntry(key: x, value: patron) in _temas.entries) {
    if ((enMesa || !x.deLaPartida) && RegExp(patron).hasMatch(t)) return x;
  }
  return null;
}

final _ajedrez = RegExp(r'\b(?:chess|games?|moves?|boards?|pieces?|pawns?|knights?|bishops?|rooks?|queens?|kings?|checks?|mates?|checkmate|stalemate|draws?|castl\w+|openings?|defen[cs]es?|gambits?|endgames?|tactics?|strategy|attacks?|cent(?:er|re)|files?|ranks?|diagonals?|squares?|clock|elo|tournaments?|opponent|win\w*|los\w+)\b');
final _otraCosa = RegExp(r'\b(?:recipe|football|soccer|weather|rain|politics|president|news|email|movie|song|music|money|bitcoin|doctor|math|homework|capital of|what time|gossip|boyfriend|girlfriend|cooking|food)\b');
bool deAjedrezEnIngles(String t) => _ajedrez.hasMatch(t) && !_otraCosa.hasMatch(t);
bool comentarioEnIngles(String t) => !_otraCosa.hasMatch(t) && (deAjedrezEnIngles(t) || !RegExp(r'^(?:what|who|which|when|where|how|why|give me|tell me|write|can you)\b').hasMatch(t));

const _mueve = r'\b(?:how (?:does|do|can) (?:a |an |the |my )?(?:PIEZA) move|how (?:to|do (?:i|you)) move (?:a |the |my )?(?:PIEZA)|what (?:does|can) (?:a |the )?(?:PIEZA) do)$';

/// Patrón en inglés → principio de la respuesta preparada en español.
final _saberes = <(String, String)>[
  (_mueve.replaceAll('PIEZA', 'pawns?'), 'El peón avanza'),
  (_mueve.replaceAll('PIEZA', 'knights?'), 'El caballo se mueve'),
  (_mueve.replaceAll('PIEZA', 'bishops?'), 'El alfil se mueve'),
  (_mueve.replaceAll('PIEZA', 'rooks?'), 'La torre se mueve'),
  (_mueve.replaceAll('PIEZA', 'queens?'), 'La dama se mueve'),
  (_mueve.replaceAll('PIEZA', 'kings?'), 'El rey se mueve'),
  (r'\bhow (?:do (?:i|you)|can (?:i|you)|to) win\b(?:.*\bgame\b|.*\bchess\b|$)', 'Se gana'),
  (r'\bhow many squares\b', 'El tablero tiene'),
  (r'\bthreefold\b|\bdraw by repetition\b', 'Si la misma'),
  (r'\bking and rook (?:vs|versus|against)\b|\bmate with (?:a |the )?rook\b|\brook mate\b', 'Sí se gana'),
  (r'\bwhat (?:do i|should i|to) (?:play|answer|do)\b.*\b(?:against|versus|vs) (?:1 ?)?e4\b', 'Contra 1.e4'),
  (r'\bwho (?:was|is) capablanca\b', 'José Raúl'),
  (r'\bwho (?:was|is) (?:bobby )?fischer\b', 'Bobby Fischer'),
  (r'\bwho (?:was|is) (?:magnus )?carlsen\b', 'Magnus Carlsen'),
  (r'\b(?:i dont know how to play|where do i (?:start|begin)|im (?:a )?(?:beginner|new)|never played|how (?:do i|to) play(?: chess)?$|teach me to play)\b', 'Empecemos por'),
  (r'\bdoubled pawns?\b', 'Dos peones'),
  (r'\bisolated pawns?\b', 'Un peón aislado'),
  (r'\bcastl\w+ (?:long|queenside)|\b(?:long|queenside) castl', 'El enroque largo'),
  (r'\bwhen (?:should i|to) castle\b|\bshould i castle\b|\bwhy\b.*\bcastl', 'Casi siempre conviene'),
  (r'\bhow (?:can i|do i|to) (?:improve|get better)\b|\braise my (?:elo|rating)\b', 'Lo que más ayuda'),
  (r'\b(?:best opening|which opening|what opening should)\b', 'No hay una mejor'),
  (r'\bbishop or (?:a |the )?knight\b|\bknight or (?:a |the )?bishop\b', 'Depende de los peones'),
  (r'\b(?:how much (?:is|are).*worth|value of (?:the )?(?:pieces?|a|the)|piece values?)\b', 'Como orientación'),
  (r'\bwhy\b.*\bcent(?:er|re)\b|\bcontrol(?:ling)? the cent(?:er|re)\b', 'Desde el centro'),
  (r'\bwhen\b.*\b(?:trade|exchange)\b|\bshould i (?:trade|exchange)\b', 'Si tiene más material'),
  (r'\b(?:time pressure|running out of time|low on time|manage (?:my |the )?(?:time|clock))\b', 'Gaste el tiempo'),
  (r'\bhow many (?:games|possible moves)\b', 'Tantas que'),
  (r'\bis chess (?:hard|difficult|a sport|boring)\b', 'Las reglas se aprenden'),
];

/// La respuesta preparada, todavía en español, para una pregunta en inglés.
String? saberEnIngles(String t) {
  for (final (r, principio) in _saberes) {
    if (RegExp(r).hasMatch(t)) return saberQueEmpieza(principio);
  }
  return null;
}
