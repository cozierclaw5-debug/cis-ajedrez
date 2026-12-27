import '../idioma/idioma.dart';
import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/notacion.dart';
import '../datos/base.dart';
import 'libro.dart';

/// Cómo responde la persona a un ejercicio que no es de mate.
sealed class Forma {
  const Forma();
}

class Opciones extends Forma {
  const Opciones(this.lista);

  /// Valor con el que se corrige y texto que se lee.
  final List<(String, String)> lista;
}

/// Hoja de respuesta. Con [tablero], también se puede contestar moviendo una pieza.
class Escrita extends Forma {
  const Escrita(this.ejemplo, {this.tablero = false});
  final String ejemplo;
  final bool tablero;
}

/// Respuesta con palabras propias: la compara la persona con la del libro.
class Libre extends Forma {
  const Libre();
}

enum Juicio { bien, mal, autocalificar }

/// Resultado de corregir. Si la respuesta no se entiende, [aviso] dice por qué y no se cuenta.
class Correccion {
  const Correccion(Juicio this.nota) : aviso = null;
  const Correccion.repetir(String this.aviso) : nota = null;
  final Juicio? nota;
  final String? aviso;
}

const _piezas = ['peón', 'caballo', 'alfil', 'torre', 'dama', 'rey'];
String _mayuscula(String s) => s[0].toUpperCase() + s.substring(1);

/// El valor queda como en el libro; solo se traduce lo que se lee.
List<(String, String)> _iguales(List<String> l) => [for (final x in l) (x, _mayuscula(tr(x)))];
String _bandoDe(String pieza, bool blanca) => '$pieza ${blanca ? 'blanc' : 'negr'}${pieza == 'torre' || pieza == 'dama' ? 'a' : 'o'}';

/// Las opciones con palabras empiezan por mayúscula; las jugadas se dejan como están.
String _rotulo(String s) => s.contains(RegExp(r'\d')) ? s : s[0].toUpperCase() + s.substring(1);

/// Respuesta del libro, sin la letra de la opción: «b) Romper con …d5». Si solo trae la letra, la opción que nombra.
Object? _respuesta(Map<String, dynamic> d) => switch ((d['answer'], d['options'])) {
  // En las partidas históricas la jugada lleva su número: «47…f3».
  (final String r, _) when d['kind'] == 'jugada' => r.replaceFirst(RegExp(r'^\d+[.…]\s*'), ''),
  (final String r, final List o) when !o.contains(r) && o.contains(r.toLowerCase()) => r.toLowerCase(),
  (final String r, final List o) when !o.contains(r) && RegExp(r'^[a-z]$').hasMatch(r) => o[r.codeUnitAt(0) - 97],
  (final String r, final List o) when r.endsWith('.') && o.contains(r.substring(0, r.length - 1)) => r.substring(0, r.length - 1),
  (final String r, final List o) when !o.contains(r) => r.replaceFirst(RegExp(r'^[a-z]\) '), ''),
  (final r, _) => r,
};

/// Ejercicios de una sola jugada, si traen posición: «linea» en el capítulo 1 pregunta otra cosa. En algunos el libro admite otra, y lo dice en la solución.
const _deJugada = {'ahogar', 'capturar', 'castigo', 'golpe', 'unica', 'defensor', 'entrega', 'salvar', 'respuesta', 'jugada-apertura', 'continuar', 'linea', 'tactica', 'combinacion', 'mejor_jugada', 'recaptura', 'defensa', 'clasificar_defensa', 'tablas', 'contraataque', 'iniciativa', 'jugada_intermedia', 'defender_o_contraatacar', 'golpe_centro', 'desesperado', 'candidata', 'final_unico', 'jugada_unica', 'jugada_metodo', 'ganar_pieza', 'ficha', 'final', 'continuacion', 'adivinar', 'jugada'};

bool _esJugada(Object? r) => r is String && RegExp(r'^(0-0|[RDTAC]?[a-h]?[1-8]?x?[a-h][1-8])').hasMatch(r);

/// Desde el volumen III, lo que dice cómo se contesta es la respuesta y no el tipo.
bool _porRespuesta(Ejercicio e) => e.volumen > 2 && e.kind != 'vf' && e.kind != 'refutacion';

final _casilla = RegExp(r'^[a-h][1-8]$'), _resultado = RegExp(r'^(tablas|ganan( las)? (blancas|negras))$', caseSensitive: false), _ventaja = RegExp(r'^(igualdad|ventaja (ligera|clara|decisiva) de las (blancas|negras))$', caseSensitive: false), _orden = RegExp(r'^[a-e](, [a-e])+$');
bool _esCasilla(Object? r) => r is String && r.split(' o ').every(_casilla.hasMatch);
bool _todas(Object? r, bool Function(Object?) f) => r is List && r.isNotEmpty && r.every(f);

/// Lee números como los escribe el libro, «1.500.000» y «−0,45», y también con punto decimal.
num? _numero(String s) {
  var t = s.trim().replaceAll('−', '-').replaceAll(' ', '');
  if (RegExp(r'^[+-]?[1-9]\d{0,2}(\.\d{3})+(,\d+)?$').hasMatch(t)) t = t.replaceAll('.', '');
  return num.tryParse(t.replaceAll(',', '.'));
}

Forma _formaPorRespuesta(Ejercicio e) {
  final r = _respuesta(e.datos);
  if (e.kind == 'mate') return Escrita(tr('La jugada, por ejemplo Dxf2'));
  if (e.kind == 'parar') return Opciones([('true', tr('Se puede parar')), ('false', tr('Falta una jugada'))]);
  if (e.kind == 'estado') return Opciones(_iguales(['jaque', 'mate', 'ahogado', 'nada']));
  if (r is bool) return Opciones([('true', tr('Sí')), ('false', tr('No'))]);
  if (r is num || r is String && _numero(r) != null) return Escrita(tr('Un número, por ejemplo 7'));
  if (r is String) {
    // Con la misma inicial que la respuesta del libro.
    Forma opciones(List<String> l) => Opciones([for (final x in l) r[0] == r[0].toLowerCase() ? (x, ingles ? tr(x) : _mayuscula(x)) : (_mayuscula(x), _mayuscula(tr(x)))]);
    final m = r.toLowerCase();
    if (m == 'sí' || m == 'no') return opciones(['sí', 'no']);
    if (m == 'ruido' || m == 'señal') return opciones(['señal', 'ruido']);
    if (e.kind == 'final_resultado' || e.capitulo == 'V4-C47' && e.kind == 'resultado') return opciones(['ganan', 'tablas']);
    if (_resultado.hasMatch(r)) return opciones(m.contains(' las ') || e.volumen == 4 ? ['ganan las blancas', 'tablas', 'ganan las negras'] : ['ganan blancas', 'tablas', 'ganan negras']);
    if (_ventaja.hasMatch(r)) return opciones(['igualdad', for (final b in ['blancas', 'negras']) for (final v in ['ligera', 'clara', 'decisiva']) 'ventaja $v de las $b']);
    if (e.kind == 'traduccion' && _esJugada(r)) return Escrita(tr('La jugada en español, por ejemplo Td1'));
    if (_orden.hasMatch(r)) return Escrita(tr('Las letras, en orden: a, b, c'));
  }
  if (_esCasilla(r) || e.kind == 'cruce_alfil') return Escrita(tr('Una casilla, por ejemplo e4'));
  if (_todas(r, _esCasilla)) return Escrita(tr('Todas las casillas: a3, c3'));
  if (_todas(r, (x) => x == 'clara' || x == 'oscura')) return Escrita(tr('En orden: clara, oscura'));
  return const Libre();
}

Correccion _corregirPorRespuesta(Ejercicio e, String texto) {
  final r = _respuesta(e.datos);
  var t = texto.toLowerCase();
  if (ingles) t = t.replaceAll('light', 'clara').replaceAll('dark', 'oscura');
  Correccion segun(bool b) => Correccion(b ? Juicio.bien : Juicio.mal);
  List<String> partes(String patron) => [for (final m in RegExp(patron).allMatches(t)) m[0]!];
  if (e.kind == 'mate') {
    final p = posicionDesdeFen(e.positionFen);
    return switch (_leer(p, texto)) {
      LecturaUnica(:final jugada) => segun(p.play(jugada).isCheckmate),
      LecturaAmbigua() => Correccion.repetir(trf('«{0}» puede ser más de una jugada. Indique también la casilla de salida.', [texto.trim()])),
      LecturaIlegal() => Correccion.repetir(trf('«{0}» no es una jugada legal en esa posición.', [texto.trim()])),
    };
  }
  if (e.kind == 'traduccion') return segun(_exacta(texto) == _exacta(r as String));
  final n = r is num ? r : r is String ? _numero(r) : null;
  if (n != null) {
    final dado = _numeroDado(texto);
    return dado == null ? Correccion.repetir(tr('Escriba solo un número.')) : segun(dado == n);
  }
  if (r is String && _orden.hasMatch(r)) return segun(partes('[a-e]').join(', ') == r);
  final casillas = partes('[a-h][1-8]').toSet();
  if (_esCasilla(r) || e.kind == 'cruce_alfil') return segun(casillas.isNotEmpty && (r is List ? r : (r as String).split(' o ')).toSet().containsAll(casillas));
  if (_todas(r, _esCasilla)) return segun(_mismos(casillas, {...(r as List).cast<String>()}));
  return segun(partes('clara|oscura').join() == (r as List).join());
}

bool _pideJugada(Ejercicio e) => e.positionFen.isNotEmpty && (_deJugada.contains(e.kind) || e.kind == 'mate' && !e.desdeLejos);

Forma formaDe(Ejercicio e) {
  final d = e.datos;
  // Las opciones impresas mandan sobre el tipo.
  if (d['options'] case final List l when l.every((o) => o is String) && l.contains(_respuesta(d))) return Opciones([for (final o in l.cast<String>()) (o, _rotulo(o))]);
  if (_pideJugada(e)) return Escrita(tr(e.kind == 'mate' ? 'La primera jugada, por ejemplo Rf6' : 'Por ejemplo, Cxe5'), tablero: true);
  if (_porRespuesta(e)) return _formaPorRespuesta(e);
  switch (e.kind) {
    case 'color':
      return Opciones(_iguales(['clara', 'oscura']));
    case 'linea':
      final a = (d['squares'] as List).first as String;
      return Opciones([('fila ${a[1]}', trf('Fila {0}', [a[1]])), ('columna ${a[0]}', trf('Columna {0}', [a[0]])), ..._iguales(['diagonal', 'ninguna'])]);
    case 'inicial':
      return Opciones(_iguales([for (final b in [true, false]) for (final p in _piezas) _bandoDe(p, b), 'vacía']));
    case 'clasificar':
      return Opciones(_iguales(['jaque', 'mate', 'ahogado', 'normal']));
    case 'legalidad':
      return Opciones(_iguales(['legal', 'ilegal']));
    case 'enroque':
      return Opciones(_iguales(['solo el corto', 'solo el largo', 'los dos', 'ninguno']));
    case 'resultado':
      return Opciones([('1-0', tr('Ganan las blancas')), ('0-1', tr('Ganan las negras')), ('1/2', tr('Tablas')), ('sigue', tr('La partida sigue')), ('gana quien da mate', tr('Gana quien da mate'))]);
    case 'vf':
      return Opciones([('true', tr('Verdadero')), ('false', tr('Falso'))]);
    case 'transposicion' when d['answer'] is String:
      return Opciones([('sí', tr('Sí')), ('no', tr('No'))]);
    case 'excepcion':
      return Opciones([('true', tr('Está justificada')), ('false', tr('Es un error'))]);
    case 'alfil':
      return Opciones(_iguales(['bueno', 'malo']));
    case 'familia':
      return Opciones(_iguales(['abierta', 'semiabierta', 'cerrada', 'semicerrada', 'de flanco']));
    case 'sacrificio':
      return Opciones([('true', tr('Es correcto')), ('false', tr('No es correcto'))]);
    case 'material' || 'cambio_damas' || 'transposicion':
      return Opciones([('true', tr('Sí')), ('false', tr('No'))]);
    case 'elegir':
      return Opciones([for (final o in d['options'] as List) ((o as Map)['move'] as String, o['move'] as String)]);
    case 'alcance' || 'viaje':
      return Escrita(tr('Un número, por ejemplo 7'));
    case 'cambio':
      return Escrita(tr('Lo que gana o pierde: 2, 0 o -1'));
    case 'saltos' || 'casillas':
      return Escrita(tr('Todas las casillas: a3, c3'));
    case 'refutacion':
      return Escrita(tr('La respuesta del rival, por ejemplo Cxe5'));
    case 'capturas' || 'respuestas':
      return Escrita(tr('Todas las jugadas: Txb6, cxb6'));
    case 'al_paso':
      return Escrita(tr('La captura, o «no»'));
    case 'notacion' || 'escribir':
      return Escrita(tr('La jugada completa, por ejemplo Tad1'));
    case 'amenaza':
      return Escrita(tr('La jugada del rival, por ejemplo Dxf2'));
    case 'desarrollo':
      return Escrita(tr('Blancas y negras: 5 y 3'));
    case 'ruta' || 'ruta_caballo':
      return Escrita(tr('Las casillas, en orden: d2, f1, g3'));
    case 'seguir' when e.volumen == 1 || d['answer'] is List || _esJugada(d['answer']):
      if (_esJugada(d['answer'])) return Escrita(tr('La jugada, por ejemplo Dxf2'));
      return Escrita(tr(d['answer'] is List ? 'Blancas y negras: 2 y 1' : 'Por ejemplo, un peón negro'));
    default:
      return const Libre();
  }
}

/// ¿Se ve el diagrama desde el principio? Hay ejercicios que piden montarlo o seguirlo de cabeza.
bool diagramaVisible(Ejercicio e) => switch (e.kind) {
  _ when e.capitulo == 'V3-C29' => false, // El ajedrez a ciegas.
  'cuadrado' when e.capitulo == 'V3-C30' => true,
  'seguir' || 'cuadrado' || 'entrar' => false,
  'ciegas' => false,
  'castigo' => !e.statement.contains(': 1.'),
  _ => !e.statement.startsWith('Bl.') && !e.nombreBloque.contains(RegExp('sin (tablero|diagrama)|dictadas')),
};

/// ¿La posición guardada es ya la respuesta? Entonces no se ofrece el tablero hasta contestar.
bool posicionSecreta(Ejercicio e) => const {'seguir', 'dibujar', 'partida', 'ciegas'}.contains(e.kind) || e.kind == 'corregir' && e.capitulo == 'V3-C29';

String _sin(String s) => s.toLowerCase().replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i').replaceAll('ó', 'o').replaceAll('ú', 'u').replaceAll(RegExp(r'\b(un|una|el|la|hay)\b|[.¡!]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
bool _mismos(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

/// Notación exacta: solo se perdonan los signos finales y la o del enroque.
String _exacta(String s) => s.trim().replaceAll(RegExp(r'[+#!?]+$'), '').replaceAll(RegExp('[oO]'), '0').replaceAll(' ', '');

String _sinArticulos(String s) => s.toLowerCase().replaceAll(RegExp(r'\b(a|an|the|there|is|square)\b|[.!]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Letras de las piezas: las del libro y sus equivalentes en inglés.
const _aLibro = {'K': 'R', 'Q': 'D', 'R': 'T', 'B': 'A', 'N': 'C'};
const _delLibro = {'R': 'K', 'D': 'Q', 'T': 'R', 'A': 'B', 'C': 'N'};
const _palabras = {'king': 'rey', 'queen': 'dama', 'rook': 'torre', 'bishop': 'alfil', 'knight': 'caballo', 'pawn': 'peón', 'takes': 'captura', 'captures': 'captura', 'to': 'a', 'from': 'de'};

/// Una jugada escrita en inglés, con las letras y palabras del libro. La «b» minúscula es la columna, no el alfil.
String _desdeIngles(String t) => t
    .trim()
    .replaceAllMapped(RegExp('\\b(${_palabras.keys.join('|')})\\b', caseSensitive: false), (m) => _palabras[m[1]!.toLowerCase()]!)
    .replaceFirstMapped(RegExp(r'^[KQRBNkqrn](?=[a-h1-8x])'), (m) => _aLibro[m[0]!.toUpperCase()]!)
    .replaceFirstMapped(RegExp(r'(?<=[18]=?)[QRBNqrn](?=[+#!?]*$)'), (m) => _aLibro[m[0]!.toUpperCase()]!);

/// Una jugada del libro, con las letras inglesas.
String _aIngles(String s) => s.replaceAllMapped(RegExp(r'^[RDTAC](?=[a-h1-8x])|(?<==)[RDTAC]|(?<=[18])[DTAC](?![a-z])'), (m) => _delLibro[m[0]!]!);

/// Las jugadas del libro están en español, sea cual sea el idioma de la app.
T _enEspanol<T>(T Function() leer) {
  final antes = ingles;
  ingles = false;
  try {
    return leer();
  } finally {
    ingles = antes;
  }
}

/// Lee lo que escribe la persona. En inglés valen K Q R B N y, si así no es legal, las letras del libro.
Lectura _leer(Position p, String texto) {
  if (!ingles) return leerJugada(p, texto);
  final t = _desdeIngles(texto);
  return _enEspanol(() {
    final r = leerJugada(p, t);
    return r is LecturaIlegal && t != texto ? leerJugada(p, texto) : r;
  });
}

/// Notación exacta. En inglés no se admite la «R» del libro, que allí es la torre.
bool _mismaNotacion(String dada, String libro) {
  if (!ingles) return _exacta(dada) == _exacta(libro);
  return _exacta(dada) == _exacta(_aIngles(libro)) || !libro.contains('R') && _exacta(dada) == _exacta(libro);
}

/// En inglés la coma separa los miles.
num? _numeroDado(String s) {
  final t = s.trim().replaceAll('−', '-').replaceAll(' ', '');
  if (ingles && RegExp(r'^[+-]?[1-9]\d{0,2}(,\d{3})+(\.\d+)?$').hasMatch(t)) return num.tryParse(t.replaceAll(',', ''));
  return _numero(s);
}

/// Compara [texto] con la respuesta del libro.
Correccion corregir(Ejercicio e, String texto) {
  final r = _respuesta(e.datos);
  Correccion segun(bool b) => Correccion(b ? Juicio.bien : Juicio.mal);
  if (texto.trim().isEmpty) return Correccion.repetir(tr('Escriba su respuesta.'));
  final forma = formaDe(e);
  if (forma is Opciones) return segun(texto == '$r');
  if (forma is Libre) return const Correccion(Juicio.autocalificar);
  if (_porRespuesta(e) && !_pideJugada(e)) return _corregirPorRespuesta(e, texto);
  switch (e.kind) {
    case 'alcance' || 'viaje' || 'cambio':
      final n = int.tryParse(texto.trim().replaceAll('−', '-').replaceAll('+', ''));
      return n == null ? Correccion.repetir(tr('Escriba solo un número.')) : segun(n == r);
    case 'saltos' || 'casillas':
      return segun(_mismos({for (final m in RegExp('[a-h][1-8]').allMatches(texto.toLowerCase())) m[0]!}, {...(r as List).cast<String>()}));
    case 'ruta' || 'ruta_caballo':
      final dadas = [for (final m in RegExp('[a-h][1-8]').allMatches(texto.toLowerCase())) m[0]!].join(' ');
      final rutas = (r as List).first is List ? r.cast<List>() : [r];
      // La casilla de salida se puede escribir o no.
      if (rutas.any((x) => dadas == x.join(' ') || dadas == x.skip(1).join(' '))) return const Correccion(Juicio.bien);
      // Otro camino igual de corto puede servir: se compara con el del libro.
      final n = dadas.split(' ').length;
      return Correccion(rutas.any((x) => dadas.endsWith('${x.last}') && (n == x.length || n == x.length - 1)) ? Juicio.autocalificar : Juicio.mal);
    case 'notacion' || 'escribir':
      return segun(_mismaNotacion(texto, r as String));
    case 'seguir' || 'desarrollo':
      if (_esJugada(r)) return segun(_mismaNotacion(texto, r as String));
      if (r is! List) return segun(_sin(texto) == _sin(r as String) || ingles && _sinArticulos(texto) == _sinArticulos(tr(r)));
      final n = [for (final m in RegExp(r'\d+').allMatches(texto)) int.parse(m[0]!)];
      return n.length != 2 ? Correccion.repetir(tr('Escriba dos números: las blancas y las negras.')) : segun(n[0] == r[0] && n[1] == r[1]);
  }

  // Quedan los que se contestan con jugadas.
  var p = posicionDesdeFen(e.positionFen);
  if (e.kind == 'amenaza') p = Chess(board: p.board, turn: p.turn.opposite, castles: p.castles, halfmoves: p.halfmoves, fullmoves: p.fullmoves);
  // La refutación responde a la captura que propone el enunciado.
  if (e.kind == 'refutacion') p = p.play((_enEspanol(() => leerJugada(p, RegExp(r'1[.…]\s*(\S+)').firstMatch(e.statement)![1]!)) as LecturaUnica).jugada);
  if (e.kind == 'al_paso' && _sin(texto) == 'no') return segun(r == 'no');
  final varias = e.kind == 'capturas' || e.kind == 'respuestas' || e.kind == 'al_paso';
  final dadas = <String>{};
  final lista = ingles && varias ? texto.replaceAll(RegExp(r'\b(and|or)\b', caseSensitive: false), ',') : texto;
  for (final t in varias ? lista.split(RegExp(r'[,;\n]|\s+(?:[yo]\s+)?')) : [texto]) {
    if (t.trim().isEmpty) continue;
    switch (_leer(p, t)) {
      case LecturaUnica(:final jugada):
        dadas.add(jugada.uci);
      case LecturaAmbigua():
        return Correccion.repetir(trf('«{0}» puede ser más de una jugada. Indique también la casilla de salida.', [t.trim()]));
      case LecturaIlegal():
        // En «al paso», creer que se puede cuando no se puede es el error que se examina.
        if (e.kind == 'al_paso' && RegExp(r'^[a-h]x?[a-h]?[36]').hasMatch(t.trim())) return const Correccion(Juicio.mal);
        return Correccion.repetir(trf('«{0}» no es una jugada legal en esta posición.', [t.trim()]));
    }
  }
  final buenas = {
    for (final x in r is List ? r.cast<String>() : r == 'no' ? const <String>[] : [r as String])
      if (_enEspanol(() => leerJugada(p, x)) case LecturaUnica(:final jugada)) jugada.uci,
  };
  if (_mismos(dadas, buenas)) return const Correccion(Juicio.bien);
  if (e.kind == 'amenaza') {
    if (p.play(NormalMove.fromUci(dadas.single)).isCheckmate) return const Correccion(Juicio.bien);
    // Si la del libro no es mate, el rival puede tener otra buena.
    return Correccion(p.play(NormalMove.fromUci(buenas.single)).isCheckmate ? Juicio.mal : Juicio.autocalificar);
  }
  // Contra un error puede haber más de un buen castigo, y a veces el libro admite otra jugada: se compara con la solución.
  return Correccion(const {'castigo', 'refutacion', 'adivinar', 'jugada'}.contains(e.kind) || _deJugada.contains(e.kind) && e.solutionExplanation.contains('ambién') ? Juicio.autocalificar : Juicio.mal);
}

/// Respuesta del libro tal como la escribiría la persona.
String respuestaModelo(Ejercicio e) {
  final r = switch (_respuesta(e.datos)) {
    final List l when l.first is List => (l.first as List).join(', '),
    final List l => l.join(', '),
    final x => '$x',
  };
  if (!ingles || e.kind == 'traduccion' || formaDe(e) is! Escrita) return r;
  return r.replaceAll(' o ', ' or ').split(', ').map((x) => _esJugada(x) ? _aIngles(x) : tr(x)).join(', ');
}
