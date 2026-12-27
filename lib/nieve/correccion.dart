import '../idioma/idioma.dart';
import 'dart:math';

import 'intencion.dart' show simplificar;

/// Arregla nombres de ajedrez mal escritos o mal oídos por el dictado, para poder buscarlos en el libro.
/// Solo toca los términos de esta lista: corregir cualquier palabra cambiaría preguntas bien escritas.
const _terminos = [
  'zugzwang', 'zwischenzug', 'fianchetto', 'gambito', 'clavada', 'enfilada', 'horquilla', 'descubierta', 'rayos x', 'oposicion', 'triangulacion', 'profilaxis', 'fortaleza', 'ahogado', 'enroque',
  'siciliana', 'caro-kann', 'francesa', 'escandinava', 'grunfeld', 'nimzoindia', 'catalana', 'benoni', 'berlinesa', 'najdorf', 'sveshnikov',
  'capablanca', 'alekhine', 'kasparov', 'karpov', 'fischer', 'carlsen', 'botvinnik', 'petrosian', 'nimzowitsch', 'steinitz', 'lasker', 'morphy', 'philidor', 'lucena', 'anastasia', 'boden',
];

/// Cómo suele escribir el dictado en español las palabras extranjeras.
final _oidas = {
  RegExp(r'\b(?:sub|sug|sus|suk|zug|tsug|tsuk|sud) ?-?(?:su?wan[gk]?|swan[gk]?|svan[gk]?|sban[gk]?|zwan[gk]?|suan[gk]?|zvan[gk]?|van[gk]?)\b'): 'zugzwang',
  RegExp(r'\b(?:su?i[sz]h?en|tsvi?shen|zwi[sc]+hen) ?-?(?:su[gk]|zu[gk]|tsu[gk])\b'): 'zwischenzug',
  RegExp(r'\bfian ?-?(?:ch|qu|k)et+o\b'): 'fianchetto',
  RegExp(r'\b(?:al paso|an passant|en pasant|ampasant)\b'): 'al paso',
  RegExp(r'\b[ck]aro ?-?(?:can|kan|kann|cann)\b'): 'caro-kann',
  RegExp(r'\b(?:enrr?o[qk]ue?|enroc?ke|enrrroque|enrroque)\b'): 'enroque',
  RegExp(r'\b(?:cava(?:ll|y|l)o|cabayo|kaballo|cavalo)\b'): 'caballo',
  RegExp(r'\b(?:alfin|halfil)\b'): 'alfil',
  RegExp(r'\b(?:grunfel|grunfelt|grumfeld)\b'): 'grunfeld',
};

/// Distancia de edición, con letras cambiadas de sitio como un solo error.
int distancia(String a, String b) {
  var antes = <int>[], fila = [for (var j = 0; j <= b.length; j++) j];
  for (var i = 1; i <= a.length; i++) {
    final nueva = [i];
    for (var j = 1; j <= b.length; j++) {
      var d = min(min(nueva[j - 1] + 1, fila[j] + 1), fila[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) d = min(d, antes[j - 2] + 1);
      nueva.add(d);
    }
    antes = fila;
    fila = nueva;
  }
  return fila.last;
}

/// El texto simplificado con los términos corregidos y cuáles se cambiaron. Nulo si no había nada que arreglar.
({String texto, List<String> terminos})? corregir(String texto) {
  if (ingles) return _corregirIngles(texto);
  var t = simplificar(texto);
  final cambiados = <String>[];
  for (final MapEntry(key: patron, value: bueno) in _oidas.entries) {
    final m = patron.firstMatch(t);
    if (m == null || m[0] == bueno) continue;
    t = t.replaceFirst(patron, bueno);
    cambiados.add(bueno);
  }
  final palabras = t.split(' ');
  for (var i = 0; i < palabras.length; i++) {
    final p = palabras[i];
    // Un plural bien escrito no es una errata.
    if (p.length < 5 || _terminos.any((x) => p == x || p == '${x}s' || p == '${x}es')) continue;
    for (final x in _terminos) {
      if (x[0] != p[0] || distancia(p, x) > (x.length >= 8 ? 2 : 1)) continue;
      palabras[i] = x;
      cambiados.add(x);
      break;
    }
  }
  return cambiados.isEmpty ? null : (texto: palabras.join(' '), terminos: cambiados);
}

const _terminosIngleses = [
  'zugzwang', 'zwischenzug', 'fianchetto', 'gambit', 'skewer', 'opposition', 'prophylaxis', 'fortress', 'stalemate', 'castling',
  'sicilian', 'french', 'scandinavian', 'grunfeld', 'catalan', 'benoni', 'najdorf', 'sveshnikov',
  'capablanca', 'alekhine', 'kasparov', 'karpov', 'fischer', 'carlsen', 'botvinnik', 'petrosian', 'nimzowitsch', 'steinitz', 'lasker', 'morphy', 'philidor', 'lucena', 'anastasia', 'boden',
];

/// Erratas en inglés. Los apóstrofos se quitan antes, para no partir las palabras.
({String texto, List<String> terminos})? _corregirIngles(String texto) {
  final palabras = simplificar(texto.replaceAll(RegExp('[\'’]'), '')).split(' ');
  final cambiados = <String>[];
  for (var i = 0; i < palabras.length; i++) {
    final p = palabras[i];
    if (p.length < 6 || _terminosIngleses.any((x) => p == x || p == '${x}s' || p == '${x}es')) continue;
    for (final x in _terminosIngleses) {
      if (x[0] != p[0] || distancia(p, x) > (x.length >= 8 ? 2 : 1)) continue;
      palabras[i] = x;
      cambiados.add(x);
      break;
    }
  }
  return cambiados.isEmpty ? null : (texto: palabras.join(' '), terminos: cambiados);
}

/// «zugzwang», «háblame de la clavada»: piden que se explique, aunque no sean preguntas.
String? temaSuelto(String t) {
  final m = RegExp(r'^(?:nieve )?(?:hablame (?:de|sobre) |explicame |que sabes (?:de|sobre) )?(?:el |la |los |las )?(.+)$').firstMatch(simplificar(t));
  final x = m?[1];
  return x != null && _terminos.contains(x) ? x : null;
}
