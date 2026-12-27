import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../datos/base.dart';
import 'intencion.dart' show simplificar;

/// Un párrafo del libro, tal como está escrito.
class Pasaje {
  Pasaje(this.edicion, this.pagina, this.tema, this.texto) : _tema = raices(tema).toSet(), _titulo = raices(tema.split(': ').first).toSet(), _justo = simplificar(tema.split(': ').first).split(' ').where((x) => !const {'la', 'el', 'los', 'las', 'de', 'del'}.contains(x)).length, _texto = raices(texto);
  final String edicion;
  final int pagina;

  /// Título de la página y, si lo hay, del apartado: «Las tres tareas: El orden recomendado».
  final String tema;
  final String texto;
  final Set<String> _tema, _titulo;

  /// Palabras del título: «Para qué sirve la oposición» no se titula justo «oposición».
  final int _justo;
  final List<String> _texto;

  /// Hasta [largo] letras, sin cortar una frase si se puede.
  static String cita(String texto, [int largo = 480]) {
    if (texto.length <= largo) return texto;
    final corte = texto.substring(0, largo), punto = corte.lastIndexOf('. ');
    return punto > largo ~/ 3 ? corte.substring(0, punto + 1) : '${corte.substring(0, corte.lastIndexOf(' '))}…';
  }

  static const _vacias = {
    ...{'a', 'al', 'ante', 'aqui', 'asi', 'aun', 'cada', 'como', 'con', 'contra', 'cual', 'cuales', 'cuando', 'cuanto', 'cuantos', 'de', 'del', 'desde', 'donde', 'e', 'el', 'ella', 'en', 'entre', 'era', 'es', 'esa', 'ese', 'eso', 'esta', 'este', 'esto', 'estan'},
    ...{'fue', 'ha', 'hace', 'hacer', 'hago', 'han', 'hay', 'la', 'las', 'le', 'les', 'lo', 'los', 'mas', 'me', 'mi', 'mis', 'muy', 'ni', 'no', 'o', 'para', 'pero', 'por', 'porque', 'puede', 'puedo', 'que', 'quien', 'se', 'ser', 'si', 'sin', 'sirve', 'sobre', 'son', 'su', 'sus'},
    ...{'te', 'tengo', 'tiene', 'todo', 'tu', 'tus', 'un', 'una', 'uno', 'unos', 'usted', 'va', 'y', 'ya', 'yo', 'debo', 'deberia', 'oye', 'nieve', 'hola', 'favor', 'gracias', 'hacen', 'tener'},
    // Con lo que se pide, no lo que se busca.
    ...{'diferencia', 'consiste', 'consisten', 'principio', 'regla', 'funciona', 'descubrio', 'aporto', 'quienes', 'fueron', 'idea'},
    ...{'libro', 'libros', 'capitulo', 'capitulos', 'pagina', 'paginas', 'volumen', 'dice', 'dicen', 'habla', 'hablame', 'explica', 'explicame', 'explicar', 'busca', 'buscar', 'abre', 'cuentame', 'dime', 'ensename', 'enseñame', 'quiero', 'saber', 'aprender', 'estudiar', 'entiendo', 'significa', 'trata', 'aparece', 'encuentro', 'ajedrez', 'tema', 'leccion', 'preguntas'},
  };

  /// Palabras con contenido, sin plurales, géneros ni terminaciones de verbo: «enrocar» y «enroque» coinciden.
  static List<String> raices(String s) => [
    for (final p in simplificar(s).split(RegExp('[^a-z0-9ñ]+')))
      if (p.isNotEmpty && !_vacias.contains(p)) raiz(p),
  ];

  /// Las palabras con contenido tal como se escribieron, para volver a preguntar por ellas.
  static String palabras(String s) => [for (final p in simplificar(s).split(RegExp('[^a-z0-9ñ-]+'))) if (p.isNotEmpty && !_vacias.contains(p)) p].join(' ');

  static String raiz(String p) {
    if (p.length < 4) return p;
    final verbo = p.replaceFirst(RegExp(r'(?:ando|iendo|ar|er|ir)$'), ''), r = verbo != p && verbo.length > 3 ? verbo : p.replaceFirst(RegExp(r'(?:es|as|os|a|o|e|s)$'), '');
    return (r.length < 3 ? p : r).replaceFirst(RegExp(r'qu$'), 'c').replaceFirst(RegExp(r'gu$'), 'g').replaceFirst(RegExp(r'z$'), 'c').replaceFirst('jueg', 'jug').replaceFirst('defens', 'defend').replaceFirst(RegExp(r'ie(?=[a-zñ]{1,2}$)'), 'e').replaceFirst(RegExp(r'ue(?=[a-zñ]{1,2}$)'), 'o');
  }
}

/// [justo]: el primer pasaje habla de casi todo lo que se pregunta.
typedef Hallazgo = ({List<Pasaje> pasajes, Set<String> faltan, bool justo});

/// Busca en el texto de los 49 capítulos, en el dispositivo. El archivo se crea con `herramientas/estudio/indice.py`.
class Estudio {
  Estudio(String datos) {
    for (final l in datos.split('\n')) {
      final [e, p, t, x] = l.split('\t');
      final n = Pasaje(e, int.parse(p), t, x);
      pasajes.add(n);
      _largo += n._texto.length;
      final suyas = {...n._texto, ...n._tema};
      // El título del capítulo, que está en su primera página, vale para todas.
      final capitulo = _capitulo[e] ??= n._titulo;
      if (!_enPagina.containsKey('$e $p')) _primeros.add(n);
      (_enPagina['$e $p'] ??= {...capitulo}).addAll(suyas);
      for (final r in suyas) {
        _en[r] = (_en[r] ?? 0) + 1;
      }
    }
    _largo /= pasajes.length;
  }
  final pasajes = <Pasaje>[];
  final _en = <String, int>{};
  final _enPagina = <String, Set<String>>{}, _capitulo = <String, Set<String>>{};
  final _primeros = <Pasaje>{};
  var _largo = 0.0;

  static Future<Estudio>? _uno;
  static Estudio? _listo;

  /// Texto de los volúmenes que se descargan aparte. Al cambiarlo se vuelve a leer todo.
  static Future<String?> Function(String archivo) _extra = (_) async => null;
  static set extra(Future<String?> Function(String archivo) f) {
    _extra = f;
    _uno = _listo = null;
  }

  /// Inmediato a partir de la segunda vez.
  static FutureOr<Estudio> cargar() => _listo ?? (_uno ??= rootBundle.loadString('assets/estudio/libro.txt', cache: false).then((s) async => _listo = Estudio([s, ?await _extra('estudio.txt')].join('\n'))));

  /// Para leer con letra grande: el texto del buscador más las líneas de jugadas.
  static Future<Estudio> paraLeer() => rootBundle.loadString('assets/estudio/lector.txt', cache: false).then((s) async => Estudio([s.trimRight(), ?await _extra('lector.txt')].join('\n')));

  static final _definicion = RegExp(r'\b(?:se llama|llamad[oa]|es una?|son|consiste|significa|ocurre cuando|hay \w+ cuando)\b');

  static final _recuerda = RegExp(r'^(?:El|En el|Este) capítulo(?: \d+)?\b');

  double _peso(String r) => log(1 + pasajes.length / (1 + (_en[r] ?? 0)));

  /// Los mejores pasajes para [pregunta], de páginas distintas, y las palabras de la pregunta que no están en ningún sitio.
  /// Vacío si ninguno cubre bien lo que se pregunta: es mejor decir que no está. Con [cerca], ese capítulo tiene preferencia.
  Hallazgo buscar(String pregunta, {String? cerca, String? solo, int cuantos = 3}) {
    final q = Pasaje.raices(pregunta).toSet();
    final faltan = {
      for (final p in simplificar(pregunta).split(' '))
        if (!Pasaje._vacias.contains(p) && p.length > 3 && !_en.containsKey(Pasaje.raiz(p))) p,
    };
    if (q.isEmpty) return (pasajes: const [], faltan: faltan, justo: false);
    final total = q.fold(0.0, (s, r) => s + _peso(r));
    final define = RegExp(r'\b(?:que (?:es|son|significa)|en que consiste)\b').hasMatch(simplificar(pregunta));
    final l = <(double, Pasaje, double)>[];
    for (final p in pasajes) {
      if (solo != null && p.edicion != solo) continue;
      final vecinas = _enPagina['${p.edicion} ${p.pagina}']!;
      var v = 0.0, cubre = 0.0, enPagina = 0.0;
      for (final r in q) {
        final n = p._texto.where((x) => x == r).length, t = p._tema.contains(r);
        final w = _peso(r);
        if (vecinas.contains(r)) enPagina += w;
        if (n == 0 && !t) continue;
        cubre += w;
        v += w * (n * 2.2 / (n + 1.2 * (.4 + .6 * p._texto.length / _largo)) + (t ? 1.6 : 0));
      }
      // La página entera tiene que tratar lo que se pregunta, y el párrafo, buena parte.
      if (enPagina / total < .7 || cubre / total < .45) continue;
      v *= .5 + cubre / total;
      // La página que se titula justo así es la que lo explica.
      if (p._justo == q.length && setEquals(p._titulo, q)) v *= _primeros.contains(p) ? 4 : 1.6;
      if (define && _definicion.hasMatch(p.texto)) v *= 1.25;
      // Un párrafo de una línea casi nunca explica nada por sí solo.
      if (p.texto.length < 90) v *= .7;
      // Recordar lo que hizo otro capítulo no es explicarlo.
      if (_recuerda.hasMatch(p.texto)) v *= .7;
      if (p.edicion == cerca) v *= 1.2;
      l.add((v, p, cubre / total));
    }
    l.sort((a, b) => b.$1.compareTo(a.$1));
    final vistas = <String>{};
    return (pasajes: [for (final (_, p, _) in l) if (vistas.add('${p.edicion} ${p.pagina}')) p].take(cuantos).toList(), faltan: faltan, justo: l.isNotEmpty && l.first.$3 >= .8);
  }

  static final _pide = RegExp(r'^(?:oye |nieve |hola |dime |explicame )*(?:(?:que|cual|cuales|quien|quienes|como|cuando|cuanto|cuantos|cuantas|donde|para que|por que|en que|de que|a que|se puede|se pueden|si toco)\b)');

  /// Señalan lo que hay delante: eso no se busca en el libro.
  static final _delante = RegExp(r'\b(?:esta (?:posicion|jugada|partida|apertura|pagina|linea|posicion)|este (?:ejercicio|capitulo|tablero)|esa|ese|aqui|ahora|vas|voy|juegas|estas|estoy|llevo|toca|hoy|te parece|opinas)\b');

  /// Una pregunta sobre ajedrez en general, que el libro puede contestar. [t], simplificado.
  static bool consulta(String t) => _pide.hasMatch(t) && !_delante.hasMatch(t);

  static final _codigo = RegExp(r'\b[A-E]\d\d(?:-[A-E]?\d\d)?\b,?');

  /// El apartado cuyo título dice justo lo que se pregunta. Nulo si no hay ninguno.
  Hallazgo? titulado(String pregunta, {String? cerca}) {
    final q = Pasaje.raices(pregunta).toSet();
    if (q.isEmpty || q.any((r) => !_en.containsKey(r))) return null;
    final l = <(double, int, Pasaje)>[];
    final vistos = <String>{};
    for (final (i, p) in pasajes.indexed) {
      if (!vistos.add('${p.edicion} ${p.tema}')) continue;
      var nota = 0.0;
      final partes = p.tema.split(': ');
      for (final (n, parte) in partes.indexed) {
        final titulo = Pasaje.raices(parte.replaceAll(_codigo, '')).toSet();
        final sobran = titulo.length - q.length;
        if (sobran < 0 || sobran > 2 || !titulo.containsAll(q)) continue;
        // Menos palabras de más y título de página antes que de apartado.
        nota = max(nota, 10.0 - 3 * sobran - n);
      }
      if (nota == 0) continue;
      if (_definicion.hasMatch(p.texto)) nota += 1;
      // Cuánto habla la página de ello.
      nota += min(2, pagina(p.edicion, p.pagina).expand((x) => x._texto).where(q.contains).length / 5);
      if (p.edicion == cerca) nota += .5;
      l.add((nota, i, p));
    }
    if (l.isEmpty) return null;
    l.sort((a, b) => b.$1 == a.$1 ? a.$2 - b.$2 : b.$1.compareTo(a.$1));
    final paginas = <String>{};
    return (pasajes: [for (final (_, _, p) in l) if (paginas.add('${p.edicion} ${p.pagina}')) p].take(3).toList(), faltan: const {}, justo: true);
  }

  /// El párrafo que presenta una palabra: «la palabra alemana zugzwang», «se llama fianchetto», «el zugzwang: …».
  /// Solo para «qué es» seguido de esa palabra. Gana el primero del libro.
  Hallazgo? definicion(String pregunta) {
    final m = RegExp(r'\b(?:que (?:es|significa)) (?:el |la |un |una )?([a-z-]{4,})$').firstMatch(simplificar(pregunta));
    if (m == null) return null;
    final x = RegExp.escape(m[1]!);
    final patron = RegExp('(?:palabra [a-z]+ $x\\b|\\b(?:el|la|un|una) $x(?::| es )|\\bse (?:llama|conoce como) (?:el |la |un |una )?$x\\b(?! reciproc))');
    final p = pasajes.where((p) => patron.hasMatch(simplificar(p.texto))).firstOrNull;
    return p == null ? null : (pasajes: [p], faltan: const {}, justo: true);
  }

  /// Si el título de [p] dice exactamente lo que se pregunta, sin palabras de más.
  bool titulaJusto(Pasaje p, String pregunta) => p.tema.split(': ').any((x) => setEquals(Pasaje.raices(x).toSet(), Pasaje.raices(pregunta).toSet()));

  /// Si el párrafo o su título nombran todo lo que se pregunta.
  bool nombraTodo(Pasaje p, String pregunta) => Pasaje.raices(pregunta).every((r) => p._texto.contains(r) || p._tema.contains(r));

  /// [p] y lo que le sigue en el mismo apartado, hasta donde quepa.
  String cita(Pasaje p) {
    final l = pagina(p.edicion, p.pagina).skipWhile((x) => x != p).takeWhile((x) => x.tema == p.tema);
    var s = '';
    for (final x in l) {
      if (s.isNotEmpty && s.length + x.texto.length > 420) break;
      s = s.isEmpty ? x.texto : '$s\n${x.texto}';
    }
    return Pasaje.cita(s);
  }

  /// Lo que hay en una página.
  List<Pasaje> pagina(String edicion, int n) => [for (final p in pasajes) if (p.edicion == edicion && p.pagina == n) p];
}

/// Preguntas de verdadero o falso de un capítulo, que Nieve hace de una en una. No cuentan como ejercicios hechos.
class Leccion {
  Leccion(this.capitulo, this.edicion, this.preguntas);
  final String capitulo, edicion;
  final List<Ejercicio> preguntas;
  final fallos = <Ejercicio>[];
  var hechas = 0;
  bool get terminada => hechas >= preguntas.length;
  Ejercicio get actual => preguntas[hechas];
}
