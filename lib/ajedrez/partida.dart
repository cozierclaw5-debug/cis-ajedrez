import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'notacion.dart';

import '../idioma/idioma.dart';

class PartidaInvalida implements Exception {
  const PartidaInvalida(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

/// Una línea de jugadas desde una posición, con un punto de lectura.
class Partida {
  Partida({Position? inicial, this.titulo = ''}) : _posiciones = [inicial ?? Chess.initial];
  Partida._(this.titulo, this._posiciones);

  final String titulo;
  final List<Position> _posiciones;
  final jugadas = <NormalMove>[];

  /// Milisegundos que costó cada jugada, o nulo si no se sabe. Puede ser más corta que [jugadas].
  final tiempos = <int?>[];
  int _indice = 0;

  Position get inicial => _posiciones.first;
  Position get posicion => _posiciones[_indice];

  /// Jugadas ya hechas en la posición actual.
  int get indice => _indice;
  NormalMove? get ultima => _indice == 0 ? null : jugadas[_indice - 1];
  List<String> get uci => [for (final (i, m) in jugadas.indexed) aUci(_posiciones[i], m)];

  /// Todas las posiciones, de la inicial a la última.
  List<Position> get posiciones => List.unmodifiable(_posiciones);

  /// Copia independiente, con el punto de lectura en [indice] o donde estaba.
  Partida copia({int? indice}) => Partida._(titulo, [..._posiciones])
    ..jugadas.addAll(jugadas)
    ..tiempos.addAll(tiempos)
    ..ir(indice ?? _indice);

  /// Deja solo las primeras [n] jugadas.
  void cortar(int n) {
    if (n >= jugadas.length) return;
    jugadas.removeRange(n, jugadas.length);
    if (tiempos.length > n) tiempos.length = n;
    _posiciones.removeRange(n + 1, _posiciones.length);
    ir(_indice);
  }

  void ir(int i) => _indice = i.clamp(0, jugadas.length);

  /// Hace una jugada. Si ya había otra continuación, la sustituye.
  void jugar(NormalMove m) {
    if (!posicion.isLegal(m)) throw ArgumentError.value(m.uci, 'm', 'Jugada ilegal');
    if (_indice < jugadas.length && jugadas[_indice] == m) {
      _indice++;
      return;
    }
    final p = posicion.play(m);
    jugadas.removeRange(_indice, jugadas.length);
    if (tiempos.length > _indice) tiempos.length = _indice;
    _posiciones.removeRange(_indice + 1, _posiciones.length);
    jugadas.add(m);
    _posiciones.add(p);
    _indice++;
  }

  /// Texto de cada jugada, con su número cuando hace falta: «1.e4», «e5», «2.Cf3».
  List<String> get textos => numerar(inicial, jugadas);

  String get pgn {
    final cabeceras = {
      'Event': titulo.isEmpty ? tr('Análisis en CIS') : titulo,
      'Result': _resultado,
      if (inicial.fen != Chess.initial.fen) ...{'SetUp': '1', 'FEN': inicial.fen},
    };
    var p = inicial;
    final texto = <String>[];
    for (final (i, m) in jugadas.indexed) {
      if (p.turn == Side.white) {
        texto.add('${p.fullmoves}.');
      } else if (i == 0) {
        texto.add('${p.fullmoves}...');
      }
      final (q, san) = p.makeSan(m);
      texto.add(san);
      p = q;
    }
    String limpio(String s) => s.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '${[for (final e in cabeceras.entries) '[${e.key} "${limpio(e.value)}"]'].join('\n')}\n\n${[...texto, _resultado].join(' ')}\n';
  }

  String get _resultado => switch (_posiciones.last.outcome) {
    null => '*',
    Outcome(winner: Side.white) => '1-0',
    Outcome(winner: Side.black) => '0-1',
    _ => '1/2-1/2',
  };

  static Partida desdeUci(String fen, String uci, {String titulo = '', int? indice}) {
    final p = Partida(inicial: posicionDesdeFen(fen), titulo: titulo);
    for (final u in uci.split(' ').where((u) => u.isNotEmpty)) {
      final m = leerUci(p.posicion, u);
      if (m == null) throw PartidaInvalida(trf('La jugada {0} no es legal.', [u]));
      p.jugar(m);
    }
    if (indice != null) p.ir(indice);
    return p;
  }

}

/// Lo que costó cada jugada según los relojes que anota Chess.com o Lichess: «{[%clk 0:02:59.9]}», con el control «180+2».
/// Vacío si no hay un reloj por jugada o el control no es de segundos, como en las partidas por correspondencia.
List<int?> _relojes(String pgn, String? control, Side empieza, int n) {
  final marcas = RegExp(r'\[%clk (\d+):(\d+):(\d+(?:\.\d+)?)\]').allMatches(pgn).toList();
  final c = RegExp(r'^(\d+)(?:\+(\d+))?$').firstMatch(control ?? '');
  if (n == 0 || marcas.length != n || c == null) return const [];
  final base = int.parse(c[1]!) * 1000, extra = int.parse(c[2] ?? '0') * 1000;
  final antes = {Side.white: base, Side.black: base};
  return [
    for (final (i, m) in marcas.indexed)
      () {
        final bando = i.isEven ? empieza : empieza.opposite;
        final queda = (int.parse(m[1]!) * 3600000 + int.parse(m[2]!) * 60000 + double.parse(m[3]!) * 1000).round();
        final gasto = antes[bando]! - queda + extra;
        antes[bando] = queda;
        return max(0, gasto);
      }(),
  ];
}

/// Los tiempos guardados con una partida.
List<int?> tiemposDe(Object? json) => json is List ? [for (final x in json) x is int ? x : null] : const [];

/// Numera una línea a partir de [desde], en la notación que se muestra.
List<String> numerar(Position desde, Iterable<NormalMove> jugadas) {
  var p = desde;
  final r = <String>[];
  for (final m in jugadas) {
    final n = p.turn == Side.white ? '${p.fullmoves}.' : (r.isEmpty ? '${p.fullmoves}…' : '');
    r.add('$n${sanEspanol(p, m)}');
    p = p.play(m);
  }
  return r;
}

final _jugadaPgn = RegExp(r'^(?:[O0]-[O0](?:-[O0])?|[KQRBN]?[a-h]?[1-8]?x?[a-h][1-8](?:=?[QRBN])?)[+#]?[!?]*$');
final _resultadoPgn = RegExp(r'^(?:1-0|0-1|1/2-1/2|\*)$');

/// Las partidas de un PGN con varias, cada una con un título para elegirla.
List<({String titulo, String pgn})> separarPgn(String texto) => [
  for (final p in texto.split(RegExp(r'(?=^\[Event )', multiLine: true)))
    if (p.trim().isNotEmpty) (titulo: _tituloPgn(p), pgn: p.trim()),
];

String _tituloPgn(String p) {
  String? campo(String c) => RegExp('^\\[$c "(.*)"\\]', multiLine: true).firstMatch(p)?[1];
  final b = campo('White'), n = campo('Black');
  if (b == null && n == null) return tr('Partida');
  return [trf('{0} contra {1}', [b ?? '?', n ?? '?']), ?campo('Result'), ?campo('Date') ?? campo('UTCDate')].join(' · ');
}

/// Lee un FEN o la primera partida de un PGN. [aviso] dice qué se dejó fuera.
({Partida partida, String? aviso}) leerPartida(String texto) {
  final t = texto.trim();
  if (t.isEmpty) throw PartidaInvalida(tr('Pegue un FEN o un PGN.'));
  if (RegExp(r'^[1-8pnbrqkPNBRQK]+(?:/[1-8pnbrqkPNBRQK]+){7}(?:\s|$)').hasMatch(t)) {
    try {
      return (partida: Partida(inicial: posicionDesdeFen(t)), aviso: null);
    } catch (_) {
      throw PartidaInvalida(tr('El FEN no describe una posición legal.'));
    }
  }

  // Se revisa cada palabra antes de leer: una jugada mal escrita no debe pasar por otra.
  final cuerpo = t
      .replaceAll(RegExp(r'^\s*\[.*\]\s*$', multiLine: true), '\n[]\n')
      .replaceAll(RegExp(r'\{[^}]*\}', dotAll: true), ' ')
      .replaceAll(RegExp(r';.*$', multiLine: true), ' ');
  final partes = cuerpo.split('[]').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  final primera = partes.firstOrNull ?? '';
  final hayVariantes = primera.contains('(');
  var hondo = 0;
  final linea = StringBuffer();
  for (final c in primera.split('')) {
    if (c == '(') hondo++;
    if (hondo == 0) linea.write(c);
    if (c == ')') {
      hondo--;
      linea.write(' ');
    }
  }
  if (hondo != 0) throw PartidaInvalida(tr('El PGN tiene paréntesis sin cerrar.'));

  final sans = <String>[];
  for (final palabra in '$linea'.replaceAll(RegExp(r'\d+\.+'), ' ').split(RegExp(r'\s+'))) {
    if (palabra.isEmpty || palabra.startsWith(r'$') || palabra.startsWith('…')) continue;
    if (_resultadoPgn.hasMatch(palabra)) break;
    if (!_jugadaPgn.hasMatch(palabra)) {
      throw PartidaInvalida(trf('No entiendo «{0}». El PGN usa letras inglesas: K rey, Q dama, R torre, B alfil, N caballo.', [palabra]));
    }
    sans.add(palabra.replaceAll(RegExp(r'[!?]+$'), '').replaceAll('0', 'O'));
  }

  final PgnHeaders cab;
  final Position inicio;
  try {
    cab = PgnGame.parsePgn(t).headers;
    inicio = PgnGame.startingPosition(cab);
  } catch (_) {
    throw PartidaInvalida(tr('El PGN empieza en una posición que no es legal o es una variante del ajedrez.'));
  }
  if (inicio is! Chess || (cab['Variant'] ?? '').contains('960')) throw PartidaInvalida(tr('Solo se admite el ajedrez clásico.'));
  String? nombre(String k) => switch (cab[k]) {
    null || '' || '?' => null,
    final s => s,
  };
  final titulo = nombre('White') == null && nombre('Black') == null
      ? nombre('Event') ?? ''
      : trf('{0} contra {1}', [nombre('White') ?? '?', nombre('Black') ?? '?']);
  final p = Partida(inicial: inicio, titulo: titulo);
  for (final s in sans) {
    final m = p.posicion.parseSan(s);
    if (m is! NormalMove) {
      throw PartidaInvalida(trf('La jugada {0} no es legal en esa posición.', ['${p.posicion.fullmoves}${p.posicion.turn == Side.white ? '.' : '…'}$s']));
    }
    p.jugar(p.posicion.normalizeMove(m) as NormalMove);
  }
  if (sans.isEmpty && !t.contains('[')) throw PartidaInvalida(tr('No encuentro jugadas en ese texto.'));
  p.tiempos.addAll(_relojes(t, cab['TimeControl'], inicio.turn, p.jugadas.length));
  final varias = RegExp(r'^\s*\[Event ', multiLine: true).allMatches(t).length > 1;
  final aviso = [
    if (varias) tr('Se abrió solo la primera partida.'),
    if (hayVariantes) tr('Se abrió la línea principal, sin las variantes.'),
  ].join(' ');
  return (partida: p, aviso: aviso.isEmpty ? null : aviso);
}
