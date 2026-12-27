import '../idioma/idioma.dart';
import 'ingles.dart';
import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/notacion.dart';
import 'intencion.dart';

/// Lo que se dice en voz alta: números, jugadas y las frases que la gramática de voz espera.

const _unidades = ['cero', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez', 'once', 'doce', 'trece', 'catorce', 'quince', 'dieciseis', 'diecisiete', 'dieciocho', 'diecinueve', 'veinte', 'veintiuno', 'veintidos', 'veintitres', 'veinticuatro', 'veinticinco', 'veintiseis', 'veintisiete', 'veintiocho', 'veintinueve'];
const _decenas = ['treinta', 'cuarenta', 'cincuenta', 'sesenta', 'setenta', 'ochenta', 'noventa'];
const _centenas = ['cien', 'doscientos', 'trescientos', 'cuatrocientos', 'quinientos', 'seiscientos', 'setecientos', 'ochocientos', 'novecientos'];

/// Menor que mil, a partir de la palabra [i]. Nulo si ahí no hay ningún número.
(int, int)? _centena(List<String> w, int i) {
  final desde = i;
  var n = 0;
  final c = i < w.length ? (w[i] == 'ciento' ? 0 : _centenas.indexOf(w[i].replaceFirst(RegExp(r'ientas$'), 'ientos'))) : -1;
  if (c >= 0) {
    n = (c + 1) * 100;
    i++;
  }
  if (i < w.length) {
    final d = _decenas.indexOf(w[i]);
    final u = _unidades.indexOf(w[i].replaceFirst(RegExp(r'(?<=^|veinti)una?$'), 'uno'));
    if (d >= 0) {
      n += (d + 3) * 10;
      i++;
      if (i + 1 < w.length && w[i] == 'y') {
        final x = _unidades.indexOf(w[i + 1] == 'un' || w[i + 1] == 'una' ? 'uno' : w[i + 1]);
        if (x > 0 && x < 10) {
          n += x;
          i += 2;
        }
      }
    } else if (u > 0 || u == 0 && n == 0) {
      n += u;
      i++;
    }
  }
  return i == desde ? null : (n, i);
}

/// Número de 0 a 9999 que empieza en la palabra [i], y la palabra que le sigue. Entiende también cifras sueltas: «tres cinco siete».
(int, int)? numeroEn(List<String> w, int i) {
  if (i >= w.length) return null;
  if (RegExp(r'^\d{1,4}$').hasMatch(w[i])) return (int.parse(w[i]), i + 1);
  var k = i;
  while (k < w.length && k < i + 4 && _unidades.take(10).contains(w[k])) {
    k++;
  }
  if (k > i + 1) return (int.parse([for (final x in w.sublist(i, k)) _unidades.indexOf(x)].join()), k);
  final a = w[i] == 'mil' ? (1, i) : _centena(w, i);
  if (a == null) return null;
  final (n, j) = a;
  if (j >= w.length || w[j] != 'mil') return a;
  if (n < 1 || n > 9) return null;
  final b = _centena(w, j + 1);
  return b == null ? (n * 1000, j + 1) : (n * 1000 + b.$1, b.$2);
}

/// Pasa a cifras los números que siguen a «ejercicio», «capítulo», «nivel»… No toca los demás: «efe tres» es una casilla.
String numerosEnCifras(String t) {
  final w = t.split(' ');
  final r = <String>[];
  for (var i = 0; i < w.length;) {
    final tras = i > 0 && (const {'volumen', 'capitulo', 'tema', 'ejercicio', 'practica', 'pagina', 'nivel'}.contains(w[i - 1]) || w[i - 1] == 'numero');
    if (tras ? numeroEn(w, i) : null case (final n, final j)) {
      r.add('$n');
      i = j;
    } else {
      r.add(w[i++]);
    }
  }
  return r.join(' ');
}

/// El modelo de voz no conoce «gambito» ni «Kann» y oye lo más parecido.
String corregirOido(String t) => t.replaceAll(RegExp(r'\bambito(?= de (?:la )?(?:dama|reina|rey)\b| del rey\b| evans\b)'), 'gambito').replaceAll(RegExp(r'\bcaro (?:can|kan|cam)\b'), 'caro kann');

const _letras = ['a', 'be', 'ce', 'de', 'e', 'efe', 'ge', 'hache'];
String casillaHablada(Square q) => '${_letras[q.file]} ${_unidades[q.rank + 1]}';

/// «caballo por efe tres, jaque». Dice el origen si dos piezas iguales pueden ir a la misma casilla.
String jugadaHablada(Position p, NormalMove m) {
  if (ingles) {
    final x = describirIdioma(p, m);
    return '${x[0].toLowerCase()}${x.substring(1)}';
  }
  final q = p.play(m);
  final cola = q.isCheckmate ? ', jaque mate' : q.isCheck ? ', jaque' : '';
  if (esEnroque(p, m)) return 'enroque ${m.to.file > m.from.file ? 'corto' : 'largo'}$cola';
  final r = p.board.roleAt(m.from)!;
  final captura = p.board.pieceAt(m.to) != null || r == Role.pawn && m.from.file != m.to.file;
  final varias = jugadasLegales(p).any((x) => x.to == m.to && x.from != m.from && p.board.roleAt(x.from) == r);
  return [
    nombresPieza[r]!,
    if (varias) ' de ${casillaHablada(m.from)}',
    captura ? ' por ' : varias ? ' a ' : ' ',
    casillaHablada(m.to),
    if (m.promotion != null) ', corona ${nombresPieza[m.promotion]}',
    cola,
  ].join();
}

final _san = RegExp(r'(?<![\wáéíóúñ])([RDTAC])?([a-h]?[1-8]?)(x?)([a-h])([1-8])(?:=?([DTAC]))?([+#]?)(?![\wáéíóúñ])');
const _nombres = {'R': 'rey', 'D': 'dama', 'T': 'torre', 'A': 'alfil', 'C': 'caballo'};

/// Prepara un texto para leerlo en voz alta: «1.Cxf3+» se lee «caballo por efe tres, jaque».
String paraVoz(String texto) => ingles ? texto.replaceAll(RegExp('[«»]'), '') : texto
    .replaceAll(RegExp(r'\b\d+(?:\.|…)(?=[RDTAC]|[a-h]|0-0)'), '')
    .replaceAll('0-0-0', 'enroque largo')
    .replaceAll('0-0', 'enroque corto')
    .replaceAllMapped(_san, (m) {
      String letra(String s) => _letras['abcdefgh'.indexOf(s)];
      final origen = [for (final c in m[2]!.split('')) c.isEmpty ? '' : int.tryParse(c) == null ? letra(c) : _unidades[int.parse(c)]].join(' ');
      return [
        if (m[1] != null) '${_nombres[m[1]]} ',
        if (origen.isNotEmpty) '$origen ',
        if (m[3]!.isNotEmpty) 'por ',
        '${letra(m[4]!)} ${_unidades[int.parse(m[5]!)]}',
        if (m[6] != null) ' corona ${_nombres[m[6]]}',
        if (m[7] == '+') ', jaque',
        if (m[7] == '#') ', jaque mate',
      ].join();
    })
    .replaceAll(RegExp('[«»]'), '');

/// Todas las formas de decir las jugadas legales de [p].
Set<String> frasesDeJugadas(Position p) => {
  for (final m in jugadasLegales(p))
    if (esEnroque(p, m)) ...{'enroque ${m.to.file > m.from.file ? 'corto' : 'largo'}'} else ..._formas(p, m),
};

Iterable<String> _formas(Position p, NormalMove m) sync* {
  final r = p.board.roleAt(m.from)!;
  final a = casillaHablada(m.to), captura = p.board.pieceAt(m.to) != null || r == Role.pawn && m.from.file != m.to.file;
  final cola = m.promotion == null ? '' : ' corona ${nombresPieza[m.promotion]}';
  if (r == Role.pawn) yield '$a$cola';
  for (final n in [nombresPieza[r]!, if (r == Role.queen) 'reina']) {
    yield '$n $a$cola';
    if (captura) yield '$n por $a$cola';
    yield '$n de ${casillaHablada(m.from)} a $a$cola';
  }
}

/// Jugadas que encajan con lo dicho. [dudosa] si faltaba algo o no se oyó bien: entonces hay que confirmarla.
typedef Dicho = ({List<NormalMove> opciones, bool dudosa});

/// Por debajo de esta confianza en alguna palabra, la jugada se confirma. Es alta porque «be», «de» y «e» se confunden:
/// con voz sintética, .85 dejaba pasar un 3 % de jugadas equivocadas y .95, menos del 1 %.
const certeza = .95;

/// Lee una jugada dicha. Nulo si no nombra ninguna. [confianza] es nula si se escribió.
Dicho? leerDicha(Position p, String texto, {double? confianza}) {
  if (confianza == null) {
    return switch (jugadaEn(p, texto)) {
      null => null,
      LecturaUnica(:final jugada) => (opciones: [jugada], dudosa: false),
      LecturaAmbigua(:final opciones) => (opciones: opciones, dudosa: true),
      LecturaIlegal() => (opciones: const [], dudosa: false),
    };
  }
  final t = simplificar(texto).replaceAll('reina', 'dama').replaceFirst(RegExp(r'\benroc[oa] (?:en )?'), 'enroque ');
  final legales = jugadasLegales(p);
  if (RegExp(r'\benroque\b').hasMatch(t)) {
    final largo = t.contains('largo'), corto = t.contains('corto');
    final l = [for (final m in legales) if (esEnroque(p, m) && (largo == corto || largo == m.to.file < m.from.file)) m];
    return (opciones: l, dudosa: largo == corto || confianza < certeza);
  }
  final s = casillasHabladas(t);
  final pieza = nombresPieza.entries.where((e) => RegExp('\\b${simplificar(e.value)}\\b').hasMatch(s.split(' corona ').first)).firstOrNull?.key;
  final corona = RegExp(r'\bcorona (dama|torre|alfil|caballo)\b').firstMatch(s)?[1];
  final casillas = [for (final m in RegExp(r'\b[a-h][1-8]\b').allMatches(s)) m[0]!];
  // «torre cuatro» o «torre ge»: se perdió la letra o el número.
  final resto = s.split(' ');
  final fila = casillas.isNotEmpty ? null : resto.map(_unidades.indexOf).where((n) => n > 0 && n < 9).lastOrNull;
  final columna = casillas.isNotEmpty ? null : resto.map(_letras.indexOf).where((n) => n >= 0 && n != 0 && n != 3).lastOrNull;
  if (casillas.isEmpty && (pieza == null || fila == null && columna == null)) return null;
  bool encaja(NormalMove m, Role? r) =>
      !esEnroque(p, m) &&
      (r == null || p.board.roleAt(m.from) == r) &&
      (corona == null || m.promotion == null || nombresPieza[m.promotion] == corona) &&
      (casillas.isEmpty ? (fila == null || m.to.rank == fila - 1) && (columna == null || m.to.file == columna) : m.to.name == casillas.last && (casillas.length < 2 || m.from.name == casillas.first));
  var l = legales.where((m) => encaja(m, pieza ?? (casillas.length == 1 ? Role.pawn : null))).toList();
  var duda = casillas.isEmpty || confianza < certeza || l.length > 1;
  if (l.isEmpty && pieza == null) {
    // Puede haberse perdido el nombre de la pieza.
    l = legales.where((m) => encaja(m, null)).toList();
    duda = true;
  }
  return (opciones: l, dudosa: duda);
}

/// Frase de activación. Las demás palabras compiten con ella: sin ellas, «hola, nieto» la activaría.
const activacion = ['hola nieve', 'hey nieve', 'oye nieve'];
const gramaticaDeActivacion = [
  ...activacion, 'hola', 'hoy', 'ella', 'oye', 'hey', 'nieto', 'llueve', 'breve', 'nueve', 'viene', 'nieva', 'nube', 'nubes', 'nivel', 'mueve', 'debe', 'bien', 'nada', 'llave', 'leve', 'tiene', 'quiero', 'que', 'la', 'el', 'en', 'y', 'se', 'hielo', 'hora', 'ola', 'siete', 'ese', 'eso', //
];
bool llamaANieve(String texto, double confianza) => confianza >= .7 && activacion.any(texto.endsWith);

/// Órdenes que se reconocen con seguridad durante la llamada, además de lo que se diga libremente.
final ordenesDichas = <String>{
  for (final s in ['inicio', 'los libros', 'los ajustes', 'las notas', 'mi progreso', 'el calendario', 'el camino', 'las lecciones', 'el analizador']) ...{'abre $s', 'llévame a $s'},
  for (final n in ['', ' nivel uno', ' nivel dos', ' nivel tres', ' nivel cuatro', ' nivel cinco', ' nivel seis', ' nivel siete', ' nivel ocho'])
    for (final c in ['', ' con blancas', ' con negras']) 'vamos a jugar$n$c',
  for (final a in ['la siciliana', 'la siciliana cerrada', 'la francesa', 'la italiana', 'la española', 'la escocesa', 'la vienesa', 'la escandinava', 'la eslava', 'la inglesa', 'la catalana', 'la holandesa', 'la moderna', 'la caro can', 'la variante del dragón', 'la india de rey', 'la india de dama', 'los dos caballos', 'los cuatro caballos', 'el sistema londres', 'el ámbito de dama', 'el ámbito de dama aceptado', 'el ámbito de rey']) 'ponme $a', //
  for (final o in ['marca', 'anota', 'apunta', 'escribe', 'crea']) ...{'$o una nota', '$o una nota en mi ejercicio', '$o una nota en este ejercicio', '$o una nota en esta página'},
  ...['vamos a jugar a ciegas', 'analiza mi última partida', 'qué me toca hoy', 'vamos a entrenar', 'cuelga', 'adiós nieve', 'sí', 'no', 'la primera', 'la segunda', 'la tercera', 'la cuarta'],
  ...['quién está mejor', 'cuál es la mejor jugada', 'qué amenaza el rival', 'explica la última jugada', 'fue buena esa jugada', 'mi última partida', 'la del analizador', 'poner una apertura'],
  ..._referencias,
};

/// Números de ejercicio dichos por partes. El reconocedor las une de par en par.
final _referencias = [
  for (final n in _unidades.skip(1)) ...['abre el ejercicio $n', 'volumen $n capítulo $n ejercicio $n', 'página $n'],
  for (final d in _decenas) ...['ejercicio $d', '$d y ${_unidades.skip(1).take(9).join(' $d y ')}'],
  for (final c in ['ciento', ..._centenas.skip(1), 'mil', 'dos mil', 'tres mil']) ...['ejercicio $c', for (final d in _decenas) '$c $d', for (final n in _unidades.skip(1)) '$c $n'],
];

/// Elige entre lo oído libremente y lo que encajó en la gramática. La gramática siempre devuelve algo parecido,
/// así que solo vale si es una orden completa, con confianza, y casi tan larga como lo oído.
bool valeLaGramatica(String gramatica, double confianza, String libre, Set<String> frases) {
  int palabras(String s) => s.split(' ').where((x) => x.isNotEmpty).length;
  final n = palabras(gramatica);
  if (n == 0 || gramatica.contains('[unk]') || confianza < .7 || palabras(libre) - n > 1) return false;
  return frases.contains(gramatica) || interpretar(gramatica, Chess.initial) is AbrirEjercicio;
}
