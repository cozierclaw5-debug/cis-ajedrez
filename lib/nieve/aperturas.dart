import 'package:dartchess/dartchess.dart';

import '../ajedrez/explorador.dart';
import '../ajedrez/partida.dart';

/// Una apertura o variante con nombre establecido.
class Apertura {
  const Apertura(this.nombre, this.claves, this.san) : uci = null;
  const Apertura.uci(this.nombre, String this.uci) : claves = const [], san = '';
  final String nombre;

  /// Formas de nombrarla, en minúsculas y sin tildes.
  final List<String> claves;

  /// Jugadas en notación inglesa, separadas por espacios.
  final String san;

  /// Las del explorador traen sus jugadas así.
  final String? uci;

  /// Lanza una excepción si alguna jugada no es legal.
  Partida get partida {
    if (uci case final u?) return Partida.desdeUci(Chess.initial.fen, u, titulo: nombre);
    final p = Partida(titulo: nombre);
    for (final s in san.split(' ')) {
      final m = p.posicion.parseSan(s);
      if (m is! NormalMove) throw PartidaInvalida('$nombre: $s no es legal.');
      p.jugar(p.posicion.normalizeMove(m) as NormalMove);
    }
    return p;
  }
}

const _abierta = 'e4 e5 Nf3 Nc6', _espanola = '$_abierta Bb5', _morphy = '$_espanola a6 Ba4 Nf6 O-O Be7';
const _siciliana = 'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3';

const aperturas = [
  // Juegos abiertos: 1.e4 e5
  Apertura('Apertura italiana', ['italiana', 'giuoco'], '$_abierta Bc4'),
  Apertura('Giuoco piano', ['giuoco piano', 'italiana clasica'], '$_abierta Bc4 Bc5'),
  Apertura('Gambito Evans', ['gambito evans', 'evans'], '$_abierta Bc4 Bc5 b4'),
  Apertura('Defensa de los dos caballos', ['dos caballos'], '$_abierta Bc4 Nf6'),
  Apertura('Apertura española', ['espanola', 'española', 'ruy lopez'], _espanola),
  Apertura('Española cerrada', ['espanola cerrada', 'española cerrada', 'ruy lopez cerrada'], _morphy),
  Apertura('Española, variante del cambio', ['espanola del cambio', 'española del cambio', 'espanola variante del cambio', 'española variante del cambio'], '$_espanola a6 Bxc6'),
  Apertura('Española, defensa berlinesa', ['berlinesa', 'defensa berlin', 'muro de berlin'], '$_espanola Nf6'),
  Apertura('Española, ataque Marshall', ['ataque marshall', 'marshall'], '$_morphy Re1 b5 Bb3 O-O c3 d5'),
  Apertura('Apertura escocesa', ['escocesa'], '$_abierta d4'),
  Apertura('Apertura de los cuatro caballos', ['cuatro caballos'], '$_abierta Nc3 Nf6'),
  Apertura('Defensa Petrov', ['petrov', 'petroff', 'defensa rusa', 'rusa'], 'e4 e5 Nf3 Nf6'),
  Apertura('Defensa Philidor', ['philidor', 'filidor'], 'e4 e5 Nf3 d6'),
  Apertura('Gambito de rey', ['gambito de rey', 'gambito del rey'], 'e4 e5 f4'),
  Apertura('Apertura vienesa', ['vienesa'], 'e4 e5 Nc3'),
  Apertura('Apertura de alfil', ['apertura de alfil', 'apertura del alfil'], 'e4 e5 Bc4'),
  // Juegos semiabiertos: 1.e4 y otra respuesta
  Apertura('Defensa siciliana', ['siciliana'], 'e4 c5'),
  Apertura('Siciliana, variante Najdorf', ['najdorf'], '$_siciliana a6'),
  Apertura('Siciliana, variante del dragón', ['dragon'], '$_siciliana g6'),
  Apertura('Siciliana, variante Scheveningen', ['scheveningen'], '$_siciliana e6'),
  Apertura('Siciliana, variante Sveshnikov', ['sveshnikov'], 'e4 c5 Nf3 Nc6 d4 cxd4 Nxd4 Nf6 Nc3 e5'),
  Apertura('Siciliana cerrada', ['siciliana cerrada'], 'e4 c5 Nc3'),
  Apertura('Siciliana, variante Alapin', ['alapin'], 'e4 c5 c3'),
  Apertura('Defensa francesa', ['francesa'], 'e4 e6'),
  Apertura('Francesa, variante del avance', ['francesa del avance', 'francesa variante del avance', 'francesa avance'], 'e4 e6 d4 d5 e5'),
  Apertura('Francesa, variante Winawer', ['winawer'], 'e4 e6 d4 d5 Nc3 Bb4'),
  Apertura('Francesa, variante Tarrasch', ['francesa tarrasch', 'francesa variante tarrasch'], 'e4 e6 d4 d5 Nd2'),
  Apertura('Defensa Caro-Kann', ['caro kann', 'caro-kann', 'carokann'], 'e4 c6'),
  Apertura('Caro-Kann, variante del avance', ['caro kann del avance', 'caro kann variante del avance', 'caro kann avance'], 'e4 c6 d4 d5 e5'),
  Apertura('Defensa escandinava', ['escandinava'], 'e4 d5'),
  Apertura('Defensa Pirc', ['pirc'], 'e4 d6 d4 Nf6 Nc3 g6'),
  Apertura('Defensa moderna', ['defensa moderna', 'moderna'], 'e4 g6'),
  Apertura('Defensa Alekhine', ['alekhine', 'alejin', 'aliojin'], 'e4 Nf6'),
  // Juegos cerrados y defensas indias: 1.d4
  Apertura('Gambito de dama', ['gambito de dama', 'gambito de la dama', 'gambito de reina'], 'd4 d5 c4'),
  Apertura('Gambito de dama aceptado', ['gambito de dama aceptado'], 'd4 d5 c4 dxc4'),
  Apertura('Gambito de dama rehusado', ['gambito de dama rehusado', 'gambito de dama declinado'], 'd4 d5 c4 e6'),
  Apertura('Defensa eslava', ['eslava'], 'd4 d5 c4 c6'),
  Apertura('Defensa semieslava', ['semieslava', 'semi eslava'], 'd4 d5 c4 c6 Nf3 Nf6 Nc3 e6'),
  Apertura('Sistema Londres', ['sistema londres', 'londres'], 'd4 d5 Nf3 Nf6 Bf4'),
  Apertura('Apertura catalana', ['catalana'], 'd4 Nf6 c4 e6 g3'),
  Apertura('Defensa nimzoindia', ['nimzoindia', 'nimzo india'], 'd4 Nf6 c4 e6 Nc3 Bb4'),
  Apertura('Defensa india de dama', ['india de dama'], 'd4 Nf6 c4 e6 Nf3 b6'),
  Apertura('Defensa india de rey', ['india de rey', 'india del rey'], 'd4 Nf6 c4 g6 Nc3 Bg7 e4 d6'),
  Apertura('Defensa Grünfeld', ['grunfeld', 'gruenfeld'], 'd4 Nf6 c4 g6 Nc3 d5'),
  Apertura('Benoni moderna', ['benoni', 'benoni moderna'], 'd4 Nf6 c4 c5 d5 e6'),
  Apertura('Gambito Benko', ['benko', 'gambito volga', 'volga'], 'd4 Nf6 c4 c5 d5 b5'),
  Apertura('Gambito Budapest', ['budapest'], 'd4 Nf6 c4 e5'),
  Apertura('Defensa holandesa', ['holandesa'], 'd4 f5'),
  // Aperturas de flanco
  Apertura('Apertura inglesa', ['inglesa'], 'c4'),
  Apertura('Apertura Réti', ['reti'], 'Nf3 d5 c4'),
  Apertura('Apertura Bird', ['bird'], 'f4'),
];

/// Las que se ofrecen cuando no se dice cuál.
const principales = ['Apertura italiana', 'Apertura española', 'Defensa siciliana', 'Defensa francesa', 'Defensa Caro-Kann', 'Gambito de dama', 'Defensa india de rey', 'Apertura inglesa'];

/// Palabras que también se usan al hablar de cualquier posición: por sí solas no nombran una apertura.
final _corrientes = RegExp(r'\b(?:rey|dama|alfil|caballos?|peon(?:es)?|torres?|centro|dobles?|abiert[oa]|cerrad[oa]|modern[oa]|clasic[oa]|antigu[oa]|principal|central|ala|flanco|final|jaque|mate|enroque|cambio|avance|sacrificio|clavada|cort[oa]|larg[oa]|normal|dos|tres|cuatro|jugada|libre|global|tranquil[oa]|agud[oa]|tradicional|standard|sin|al)\b');

/// Como [buscarApertura], pero también con los nombres de [e] cuando concretan más.
Apertura? nombrada(String t, Explorador? e) {
  final a = buscarApertura(t), r = e?.buscar(t);
  final conTipo = RegExp(r'\b(?:defensa|apertura|variante|ataque|gambito|contragambito|sistema|linea)\b').hasMatch(t);
  // «La italiana» es una apertura; «la comida italiana», no.
  if (!conTipo && (a == null || !a.claves.any((c) => RegExp('(?:^|\\b(?:la|el|una?|del?|contra|con|a|y|juego|jugar|juega) )${RegExp.escape(c)}(?: |\$)').hasMatch(t)))) return null;
  if (r == null || a == null && e!.buscar(t.replaceAll(_corrientes, ' ')) == null) return a;
  final (n, palabras) = r;
  if (a != null && palabras <= (e!.buscar(a.nombre)?.$2 ?? 9)) return a;
  return Apertura.uci(n.nombre, n.uci.join(' '));
}

/// Apertura nombrada en [t], ya sin tildes. Gana el nombre más largo: «siciliana cerrada» antes que «siciliana».
/// Con [exacta], [t] no puede decir nada más que el nombre.
Apertura? buscarApertura(String t, {bool exacta = false}) {
  final limpio = exacta ? t.replaceAll(RegExp(r'^(?:(?:la|el|una|un|apertura|defensa|variante) )+'), '') : t;
  (String, Apertura)? mejor;
  for (final a in aperturas) {
    for (final c in a.claves) {
      if (mejor != null && c.length <= mejor.$1.length) continue;
      if (exacta ? limpio == c || t == c : RegExp('(?:^| )${RegExp.escape(c)}(?: |\$)').hasMatch(t)) mejor = (c, a);
    }
  }
  return mejor?.$2;
}
