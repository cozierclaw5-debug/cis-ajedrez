import '../idioma/idioma.dart';
import 'ingles.dart';
import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/notacion.dart';
import '../pantallas/armazon.dart' show Seccion;
import '../ajedrez/explorador.dart';
import 'aperturas.dart';
import 'charla.dart';
import 'glosario.dart';
import 'hablado.dart';

/// Lo que pide la persona. Un modelo podrá producirlas más adelante; ahora las reconocen reglas fijas.
sealed class Intencion {
  const Intencion();
}

class Saludar extends Intencion {
  const Saludar();
}

class PedirAyuda extends Intencion {
  const PedirAyuda();
}

class Agradecer extends Intencion {
  const Agradecer();
}

class Definir extends Intencion {
  const Definir(this.terminos);
  final List<Termino> terminos;
}

class QuienEstaMejor extends Intencion {
  const QuienEstaMejor();
}

class MejorJugada extends Intencion {
  const MejorJugada();
}

class Amenazas extends Intencion {
  const Amenazas();
}

/// Explica la última jugada hecha.
class ExplicarUltima extends Intencion {
  const ExplicarUltima();
}

/// «¿Fue buena?»: compara la última jugada con la mejor.
class JuzgarUltima extends Intencion {
  const JuzgarUltima();
}

/// Explica las jugadas que quedan por delante en la partida abierta.
class ExplicarLinea extends Intencion {
  const ExplicarLinea();
}

/// «¿Y si juego…?». Con varias opciones hay que preguntar cuál.
class ProbarJugada extends Intencion {
  const ProbarJugada(this.opciones);
  final List<NormalMove> opciones;
}

/// Una jugada escrita sin más: se propone, no se hace.
class ProponerJugada extends Intencion {
  const ProponerJugada(this.opciones);
  final List<NormalMove> opciones;
}

class JugadaIlegal extends Intencion {
  const JugadaIlegal(this.texto);
  final String texto;
}

/// Guardar una nota. Con el contenido vacío, Nieve pregunta qué anotar.
class Anotar extends Intencion {
  const Anotar(this.contenido);
  final String contenido;
}

class AbrirEjercicio extends Intencion {
  const AbrirEjercicio(this.referencia);
  final String referencia;
}

class AbrirPagina extends Intencion {
  const AbrirPagina(this.numero);
  final int numero;
}

class QueEstudiar extends Intencion {
  const QueEstudiar();
}

class VerProgreso extends Intencion {
  const VerProgreso(this.dias);

  /// 0 hoy, 1 ayer. Nulo: todo.
  final int? dias;
}

class BuscarEnLibro extends Intencion {
  const BuscarEnLibro(this.tema);
  final String tema;
}

/// «Resume esta página».
class ResumirPagina extends Intencion {
  const ResumirPagina([this.numero]);
  final int? numero;
}

/// «Tómame la lección del capítulo cuatro». Sin decir cuál, el que se está leyendo.
class TomarLeccion extends Intencion {
  const TomarLeccion({this.capitulo, this.tema = ''});
  final int? capitulo;
  final String tema;
}

/// «Ponme la siciliana». Nula si no se dijo cuál.
class PedirApertura extends Intencion {
  const PedirApertura(this.apertura);
  final Apertura? apertura;
}

/// «Háblame de la siciliana». Nula: la apertura de la partida que se ve.
class SaberApertura extends Intencion {
  const SaberApertura(this.apertura);
  final Apertura? apertura;
}

class Ir extends Intencion {
  const Ir(this.seccion);
  final Seccion seccion;
}

enum Zona { camino, calendario, lecciones, informe, derrotas, certificados }

class IrAZona extends Intencion {
  const IrAZona(this.zona);
  final Zona zona;
}

class JugarPartida extends Intencion {
  const JugarPartida({this.nivel, this.color, this.aCiegas = false});
  final int? nivel;
  final Side? color;
  final bool aCiegas;
}

class AnalizarUltima extends Intencion {
  const AnalizarUltima();
}

/// «¿Qué me toca hoy?» solo informa; «vamos a entrenar» empieza.
class Hoy extends Intencion {
  const Hoy({required this.empezar});
  final bool empezar;
}

class Colgar extends Intencion {
  const Colgar();
}

/// Conversación sobre la partida o el ajedrez.
class Charlar extends Intencion {
  const Charlar(this.tema);

  /// Nulo: un comentario cualquiera durante la partida.
  final Tema? tema;
}

/// Pregunta general de ajedrez con respuesta preparada.
class Saber extends Intencion {
  const Saber(this.texto);
  final String texto;
}

/// «Dígame la jugada», cuando la pista no basta.
class Soplar extends Intencion {
  const Soplar();
}

class PedirTablas extends Intencion {
  const PedirTablas();
}

class Rendirse extends Intencion {
  const Rendirse();
}

/// «Márcalo como hecho»: no se puede sin hacerlo. Solo se reconoce en inglés.
class MarcarHecho extends Intencion {
  const MarcarHecho();
}

/// Deshacer desde el chat. Solo se reconoce en inglés.
class Deshacer extends Intencion {
  const Deshacer();
}

class NoEntiendo extends Intencion {
  const NoEntiendo();
}

/// Minúsculas, sin tildes ni signos.
String simplificar(String s) {
  const de = 'áéíóúüöäø', a = 'aeiouuoao';
  var t = s.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    t = t.replaceAll(de[i], a[i]);
  }
  // Los niños dicen «caballito» o «torrecita».
  return t.replaceAll(RegExp(r'[^a-z0-9ñ+#=\-]+'), ' ').trim().replaceAllMapped(RegExp(r'\b(caballit|peoncit|alfilit|torrecit|reinit|damit|reycit)[oa](s?)\b'), (m) => '${_diminutivos[m[1]]}${m[2]}');
}

const _diminutivos = {'caballit': 'caballo', 'peoncit': 'peon', 'alfilit': 'alfil', 'torrecit': 'torre', 'reinit': 'reina', 'damit': 'dama', 'reycit': 'rey'};

const _letras = {'a': 'a', 'be': 'b', 'b': 'b', 'ce': 'c', 'c': 'c', 'de': 'd', 'd': 'd', 'e': 'e', 'efe': 'f', 'f': 'f', 'ge': 'g', 'g': 'g', 'hache': 'h', 'h': 'h'};
const _cifras = {'uno': '1', 'dos': '2', 'tres': '3', 'cuatro': '4', 'cinco': '5', 'seis': '6', 'siete': '7', 'ocho': '8'};

/// Convierte casillas dichas en voz alta: «caballo efe tres» pasa a «caballo f3».
String casillasHabladas(String t) => t.replaceAllMapped(
  RegExp('\\b(${_letras.keys.join('|')}) (${_cifras.keys.join('|')}|[1-8])\\b'),
  (m) => '${_letras[m[1]]}${_cifras[m[2]] ?? m[2]}',
);

final _casilla = RegExp(r'[a-h][1-8]|\b0-0|\bo-o');

/// Busca una jugada dentro de una frase. Nulo si no nombra ninguna casilla.
Lectura? jugadaEn(Position p, String original) {
  final hablada = casillasHabladas(original.replaceAll(RegExp('[¿?¡!,;:]'), ' ').replaceAllMapped(RegExp(r'\b[A-ZÁÉÍÓÚ][a-záéíóú]+\b'), (m) => m[0]!.toLowerCase()))
      .replaceAll(RegExp(r'\benroque corto\b', caseSensitive: false), '0-0')
      .replaceAll(RegExp(r'\benroque largo\b', caseSensitive: false), '0-0-0')
      .replaceAllMapped(RegExp(r'\benroc[oa] (?:en )?(corto|largo)\b', caseSensitive: false), (m) => m[1]!.toLowerCase() == 'corto' ? '0-0' : '0-0-0')
      .replaceAll(RegExp(r'\b(?:toma|come|captura)\s+(?:a\s+|en\s+)?(?=[a-h][1-8])', caseSensitive: false), 'captura en ')
      .replaceAll(RegExp(r'\breina\b', caseSensitive: false), 'dama');
  if (!_casilla.hasMatch(hablada.toLowerCase())) return null;
  final w = hablada.trim().split(RegExp(r'\s+'));
  // Primero el trozo más largo: «caballo de g1 a f3» dice más que «f3».
  for (var n = w.length; n > 0; n--) {
    for (var i = 0; i + n <= w.length; i++) {
      final trozo = w.sublist(i, i + n).join(' ');
      if (!_casilla.hasMatch(trozo.toLowerCase())) continue;
      // «f3» suelto dentro de «dama f3» no debe leerse como jugada de peón.
      if (i > 0 && simplificar(w.sublist(0, i).join(' ')).split(' ').any(_piezas.contains)) continue;
      // Aquí llega en notación española: lo dicho en inglés ya se ha convertido.
      final l = leerJugada(p, trozo, enIngles: false);
      if (l is! LecturaIlegal) return l;
    }
  }
  return const LecturaIlegal();
}

const _piezas = {'rey', 'dama', 'torre', 'alfil', 'caballo', 'peon'};

/// «uve uno ce cuatro te dos e trescientos cincuenta y siete».
Match? _idDeletreado(String t) {
  final w = t.replaceAll(' guion', '').split(' ');
  final n = <int>[];
  var i = 0;
  for (final letra in const [{'v', 've', 'uve'}, {'c', 'ce'}, {'t', 'te'}, {'e'}]) {
    if (i >= w.length || !letra.contains(w[i])) return null;
    final x = numeroEn(w, i + 1);
    if (x == null) return null;
    n.add(x.$1);
    i = x.$2;
  }
  return RegExp(r'^(\d+) (\d+) (\d+) (\d+)$').firstMatch(n.join(' '));
}

const _verboIr = r'^(?:por favor )?(?:nieve )?(?:quiero |puedes |vamos a |quisiera )?(?:abre(?:me)?|abrir|ve|vete|ir|vamos|lleva(?:me)?|llevarme|muestra(?:me)?|ensena(?:me)?|enseña(?:me)?|ver|pasa|entra|entrar|vuelve|regresa)(?: (?:a|al|en|el|la|los|las|mi|mis|tu|de|del|pantalla|seccion|pestaña))* ';
const _destinos = <String, Object>{
  'inicio|principio': Seccion.inicio,
  'libros?|biblioteca': Seccion.libro,
  'entrenar|entrenamiento|ejercicios': Seccion.entrenar,
  'analizador|analizar|analisis|tablero': Seccion.analizar,
  'chat|nieve': Seccion.nieve,
  'progreso|estadisticas?': Seccion.progreso,
  'notas?|cuaderno': Seccion.notas,
  'ajustes|configuracion|opciones': Seccion.ajustes,
  'calendario': Zona.calendario,
  'camino': Zona.camino,
  'lecciones|leccion|clases': Zona.lecciones,
  'informe(?: mensual| del mes)?': Zona.informe,
  '(?:errores de mis )?derrotas|errores': Zona.derrotas,
  'certificados?': Zona.certificados,
};

/// Órdenes para manejar la app y colocar aperturas.
Intencion? _orden(String t, bool Function(String) hay, Explorador? explorador) {
  if (hay(r'^(?:nieve )?(?:cuelga|colgar|adios|hasta (?:luego|mañana|pronto)|chao)\b|\b(?:corta|termina|acaba) la llamada\b')) return const Colgar();
  if (hay(r'^(?:vamos a |quiero |a )?(?:entrenar|entrenemos|entreno)(?: (?:hoy|contigo|un poco|ya))*$|\bempezar? el entrenamiento\b')) return const Hoy(empezar: true);
  for (final MapEntry(:key, :value) in _destinos.entries) {
    if (hay('$_verboIr(?:$key)(?: por favor)?\$')) return value is Seccion ? Ir(value) : IrAZona(value as Zona);
  }
  if (hay(r'\b(?:analiza|analicemos|analizar|repasa|revisa|abre|abrir|ver|mira|miremos)\b.*\bultima partida\b')) return const AnalizarUltima();
  final color = switch (RegExp(r'\bcon (?:las )?(blancas|negras)\b').firstMatch(t)?[1]) {
    'blancas' => Side.white,
    'negras' => Side.black,
    _ => null,
  };
  final nivel = int.tryParse(RegExp(r'\bnivel (\d+)').firstMatch(t)?[1] ?? '');
  if (hay(r'\ba ciegas\b') && !hay(r'^(?:que es|como (?:se|puedo)|para que)\b')) return JugarPartida(nivel: nivel, color: color, aCiegas: true);
  if (hay(r'\bno (?:quiero|queremos|deseo|voy a|vamos a) (?:seguir )?(?:jugar|jugando)\b')) return Saber(tr('De acuerdo, lo dejamos por ahora.'));
  if (hay(r'\b(?:vamos a jugar|quiero jugar|juguemos|jugamos|juega conmigo|jugar (?:contigo|contra ti)|(?:echemos|echamos|jugar|juguemos) una partida)\b') && jugadaEn(Chess.initial, t) == null) return JugarPartida(nivel: nivel, color: color);
  if (hay(r'\bque (?:me )?toca(?: hacer)?(?: para)? hoy\b|^que (?:me )?toca$|\bque hay para hoy\b')) return const Hoy(empezar: false);

  final a = corregirOido(t);
  if (!hay(r'\b(?:pagina|libro|capitulo|nota|que es|por que|explica)\b')) {
    final pide = RegExp(r'\b(?:pon(?:me|er|ga|game)?|coloca(?:me|r)?|muestra(?:me)?|ensena(?:me)?|enseña(?:me)?|abre|carga|quiero ver|prepara(?:me)?|vamos con|monta)\b').hasMatch(a);
    if (pide ? nombrada(a, explorador) : buscarApertura(a, exacta: true) case final x?) return PedirApertura(x);
    if (pide && RegExp(r'\b(?:apertura|defensa|gambito)\b').hasMatch(a)) return const PedirApertura(null);
  }
  return null;
}

/// [enMesa]: hay una partida en curso con Nieve y [p] es su posición.
Intencion interpretar(String texto, Position p, {bool enMesa = false, Explorador? explorador}) {
  final t = numerosEnCifras(simplificar(texto));
  if (t.isEmpty) return const NoEntiendo();
  bool hay(String r) => RegExp(r).hasMatch(t);

  // El dictado sigue siendo en español: lo que no se entienda como inglés se prueba como siempre.
  if (ingles) {
    if (interpretarIngles(texto, p, enMesa: enMesa) case final q?) return q;
  }

  // La nota va primero: su contenido puede parecer cualquier otra cosa.
  final nota = RegExp(
    r'^\s*(?:(?:(?:hola|hey|oye),?\s+)?nieve[,\s]+)?(?:por favor,?\s+)?(?:an[oó]tame|anota|ap[uú]ntame|apunta|guarda\s+esto|(?:cr[eé]a|escribe|guarda|a[ñn][aá]de|haz|marca|m[aá]rcame|pon|ponme|agrega|toma|deja|hazme)(?:\s+(?:una|la))?\s+nota|nota)(?=[\s:,]|$)'
    r'(?:\s+(?:en|a|al|sobre|para)\s*(?:mi|el|la|este|esta)?\s+(?:ejercicio|p[aá]gina|libro)(?:\s+abiert[oa])?)?(?=[\s:,]|$)[\s:,]*(?:(?:de\s+|diciendo\s+)?que\s+)?(.*)$',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(texto);
  if (nota != null) return Anotar(mayusculaInicial(nota[1]!.trim()));

  final deEstudio = RegExp(r'\b(?:tomame|tomeme|toma|repasemos|repasamos|preguntame) la leccion\b|\b(?:hazme|hagame|haz|ponme|pongame) (?:unas |algunas |\d+ )?preguntas\b|\b(?:examiname|examineme|ponme a prueba|pongame a prueba)\b|^(?:preguntame|pregunteme)(?: algo)?(?: (?:sobre|de|del)\b.*)?$').firstMatch(t);
  if (deEstudio != null) {
    final resto = t.replaceFirst(deEstudio[0]!.startsWith('pregunt') ? RegExp(r'^\w+(?: la leccion| algo)?') : RegExp(RegExp.escape(deEstudio[0]!)), ' ');
    return TomarLeccion(capitulo: int.tryParse(RegExp(r'\bcapitulo (\d+)').firstMatch(resto)?[1] ?? ''), tema: resto.replaceAll(RegExp(r'\b(?:capitulo|volumen) \d+\b|\b(?:sobre|de|del|la|el|los|las|este|esta|capitulo|pagina|por favor|libro)\b'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim());
  }
  if (hay(r'\b(?:resum\w+|de que (?:trata|va|habla)|que (?:dice|explica))\b.*\bpagina\b|\bexplica(?:me)? (?:esta|la) pagina\b')) return ResumirPagina(int.tryParse(RegExp(r'\bpagina (?:numero )?(\d+)').firstMatch(t)?[1] ?? ''));

  final probar = hay(r'\b(y si|que pasa si|que tal|es buen[ao]|es mal[ao]|puedo (jugar|mover)|si juego|si muevo|por que no)\b');
  final id = RegExp(r'\bv(\d)-?c(\d+)-?t(\d+)-?e(\d+)\b').firstMatch(t) ?? _idDeletreado(t) ?? RegExp(r'\bvolumen (\d+),? capitulo (\d+),? tema (\d+),? ejercicio (\d+)\b').firstMatch(t);
  if (id != null) {
    String n(int g, int l) => '${int.parse(id[g]!)}'.padLeft(l, '0');
    return AbrirEjercicio('V${n(1, 1)}-C${n(2, 2)}-T${n(3, 2)}-E${n(4, 4)}');
  }
  final ejercicio = RegExp(r'\b(?:ejercicio|practica)\s+(?:numero\s+)?(p?\s*\d+)\b').firstMatch(t);
  if (ejercicio != null) {
    String parte(String nombre, String patron) => switch (RegExp('\\b$patron (\\d+)').firstMatch(t)) {
      null => '',
      final m => '$nombre ${m[1]}, ',
    };
    final donde = '${parte('volumen', 'vol(?:umen)?')}${parte('capítulo', 'capitulo')}';
    return AbrirEjercicio('$donde${donde.isEmpty ? '' : 'ejercicio '}${ejercicio[1]}');
  }

  final pagina = RegExp(r'\bpagina (?:numero )?(\d+)\b').firstMatch(t)?[1];
  if (pagina != null) return AbrirPagina(int.parse(pagina));

  if (enMesa) {
    if (pideTablas(t)) return const PedirTablas();
    if (seRinde(t)) return const Rendirse();
    if (hay(r'\b(?:dime|digame|sopla(?:me)?|dame) (?:ya )?la (?:mejor )?jugada\b')) return const Soplar();
  }
  if (_orden(t, hay, explorador) case final o?) return o;

  final jugada = jugadaEn(p, texto);
  if (jugada != null) {
    final op = switch (jugada) {
      LecturaUnica(:final jugada) => [jugada],
      LecturaAmbigua(:final opciones) => opciones,
      LecturaIlegal() => null,
    };
    if (op == null) return JugadaIlegal(texto.trim());
    return probar || hay(r'\b(explica|por que|opinas|me parece|te parece|creo que)\b') ? ProbarJugada(op) : ProponerJugada(op);
  }

  if (!hay(r'\b(?:pagina|libro|capitulo)\b')) {
    if (hay(r'\b(?:que|cual|como se llama)\b.*\b(?:apertura|defensa)\b.*\b(?:es est[aeo]|es esa|esta|he jugado|hemos jugado|jugue|jugamos|estoy jugando|estamos jugando|se llama)\b|^como se llama esta (?:apertura|defensa|posicion)|\bmas (?:jugad[ao]s?|popular(?:es)?|comun(?:es)?|frecuentes?)\b.*\b(?:aqui|ahora|posicion)\b|\bque se (?:suele jugar|juega) (?:aqui|ahora|en esta posicion)\b')) {
      return const SaberApertura(null);
    }
    if (hay(r'\b(?:que es|en que consiste|habla(?:me|r)|cuenta(?:me)?|que (?:me dices|sabes|opinas|piensas|te parece)|como (?:se juega|juego|jugar|funciona|respondo|es)|explica(?:me)?|que (?:tal|juego|jugar|se juega|hago|hacer)|es buena|contra|responder|estadisticas?|cuanto gana|quien gana|mas jugad[ao]|plan(?:es)?|ideas?|estudiar|aprender|conoces)\b')) {
      if (nombrada(corregirOido(t), explorador) case final a?) return SaberApertura(a);
    }
  }

  final tema = Tema.de(t, enMesa: enMesa);
  if (enMesa && tema != null) return Charlar(tema);
  if (saberDe(t) case final s?) return Saber(s);
  // El plan «aquí» sale de la posición del tablero, no de un párrafo del libro.
  if (hay(r'\b(?:que plan|cual (?:es|seria) (?:el|mi) plan|que (?:hago|puedo hacer|debo hacer))\b.*\b(?:aqui|ahora|esta posicion)\b|^(?:nieve )?(?:y )?(?:ahora )?(?:cual (?:es|seria) (?:el|mi) plan|que plan (?:tengo|sigo)|que hago(?: ahora)?|no se que (?:hacer|jugar)|(?:dame )?una pista|pista)\W*$')) return const MejorJugada();

  if (hay(r'\b(quien|quienes)\b.*\b(mejor|gana|ganando|ganan|ventaja)\b') && !hay(r'\b(partido|futbol|ayer|anoche|campeon|mundial)\b')) return const QuienEstaMejor();
  if (hay(r'\b(evalua|evaluacion|como (va|esta) la (partida|posicion)|voy (ganando|perdiendo))\b')) return const QuienEstaMejor();
  if (hay(r'^(y )?(fue|era|es) (buena|mala)\b|\bacerte\b|\bme equivoque\b')) return const JuzgarUltima();
  if (hay(r'\bamenaz|\bque (quiere|pretende|busca)n? (el rival|las (blancas|negras))\b')) return const Amenazas();
  if (hay(r'\b(mejor(es)? jugadas?|que (juego|jugar|muevo|mover|jugarias|harias|debo jugar)|recomiendas|recomienda|sugiere|sugieres|analiza|analizar|que dice stockfish|que (?:me )?conviene (?:jugar|mover))\b')) return const MejorJugada();
  if (hay(r'\bque (deberia |debo |me toca |puedo )?(estudi|practic|repas|entren)|\b(que|cual) ejercicios? (hago|toca|sigue|me toca)\b|\bsiguiente ejercicio\b')) return const QueEstudiar();
  if (hay(r'\b(progreso|racha|como voy|estadisticas?)\b|\bcuant[oa]s\b.*\b(ejercicios?|aprob|resol|hice|fall)')) {
    return VerProgreso(hay(r'\bayer\b') ? 1 : hay(r'\bhoy\b') ? 0 : null);
  }
  if (hay(r'\bexplica(me)?\b.*\b(linea|solucion|variante|partida|jugadas)\b')) return const ExplicarLinea();
  if (hay(r'\b(ultima jugada|esa jugada|esta jugada|la jugada)\b') || t == 'explica' || t == 'por que') return const ExplicarUltima();

  final terminos = _terminos(t);
  if (hay(r'\b(pagina|libro|capitulo)\b')) {
    return BuscarEnLibro(t);
  }
  if (terminos.isNotEmpty && (hay(r'\b(que es|que son|que significa|significa|define|definicion|explica(me)?|diferencia|como (se )?(mueve|juega|funciona|hace|captura|enroc)|cuando (puedo|se puede)|puedo|que quiere decir)\b') || terminos.any((x) => x.claves.contains(t.replaceFirst(RegExp(r'^(el|la|una?) '), ''))))) {
    return Definir(terminos);
  }
  if (hay(r'^(hola|buen[oa]s)\b')) return const Saludar();
  if (hay(r'\bgracias\b')) return const Agradecer();
  if (hay(r'\bayuda(me|r|s|rme)?\b|\bque (puedes|sabes) hacer\b|\bquien eres\b')) return const PedirAyuda();
  if (tema != null) return Charlar(tema);
  return enMesa && (ingles ? comentarioEnIngles(llanoIngles(texto)) : comentario(t)) ? const Charlar(null) : const NoEntiendo();
}

String mayusculaInicial(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Términos nombrados, los más largos primero y sin repetir letras: «jaque mate» no cuenta también como «jaque».
List<Termino> _terminos(String t) {
  final todas = [for (final x in glosario) for (final c in x.claves) (c, x)]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  var resto = t;
  final hallados = <Termino, int>{};
  for (final (c, x) in todas) {
    final m = RegExp('\\b$c\\b').firstMatch(resto);
    if (m == null) continue;
    hallados.putIfAbsent(x, () => m.start);
    resto = resto.replaceRange(m.start, m.end, '_' * (m.end - m.start));
  }
  return (hallados.keys.toList()..sort((a, b) => hallados[a]!.compareTo(hallados[b]!))).take(3).toList();
}
