import '../idioma/idioma.dart';
import 'ingles.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/foundation.dart';

import '../ajedrez/explicacion.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import 'hablado.dart';
import 'intencion.dart';

/// Lo que pide la persona y debe hacer la pantalla.
enum PideCiegas { mostrar, oscurecer, terminar }

/// Frases que se reconocen además de las jugadas.
const ordenesCiegas = [
  'cómo está el tablero', 'describe el tablero', 'muéstrame el tablero', 'muestra el tablero', 'pantalla oscura', 'repite', 'última jugada', 'deshacer', 'deshacer la jugada', 'me rindo', 'terminar', 'terminar la partida', 'ayuda', 'sí', 'no', 'la primera', 'la segunda', 'la tercera', 'la cuarta', //
];

const _ayuda = 'Diga una jugada, como «caballo efe tres». También puede decir: «¿cómo está el tablero?», «¿qué hay en e cuatro?», «repite», «deshacer», «muéstrame el tablero», «me rindo» o «terminar».';

/// Las órdenes en inglés, pasadas a las españolas. Nulo si no es ninguna.
String? _ordenIngles(String texto) {
  final t = llanoIngles(texto);
  for (final (patron, es) in const [
    (r'^(?:yes|yeah)\b', 'si'),
    (r'^(?:no|nope)\b', 'no'),
    (r'^(?:the )?first(?: one)?$', 'primera'),
    (r'^(?:the )?second(?: one)?$', 'segunda'),
    (r'^(?:the )?third(?: one)?$', 'tercera'),
    (r'^(?:the )?fourth(?: one)?$', 'cuarta'),
    (r'\b(?:dark screen|screen off|turn off the screen)\b', 'pantalla oscura'),
    (r'^(?:stop|quit|exit|end|end the game|bye|hang up)$', 'terminar'),
    (r'\b(?:show|see)\b.*\bboard\b', 'ver tablero'),
    (r'\b(?:describe|where are|how does the board look)\b|^position$', 'describe el tablero'),
    (r'^(?:repeat|say (?:that |it )?again)\b|\b(?:last move|what did you play)\b', 'repite'),
    (r'^(?:undo|take (?:it |that |the move )?back|go back)\b', 'deshacer'),
    (r'\b(?:i resign|i give up|resign)\b', 'me rindo'),
    (r'\bhelp\b|\bwhat can i (?:say|do)\b', 'ayuda'),
  ]) {
    if (RegExp(patron).hasMatch(t)) return es;
  }
  final casilla = RegExp(r'\b(?:what is|whats|which piece is) on ([a-h][1-8])\b').firstMatch(t)?[1];
  return casilla == null ? null : 'que hay en $casilla';
}

/// Partida sin ver el tablero. No conoce la interfaz: habla con [decir] y pide las respuestas a [rival].
class PartidaACiegas extends ChangeNotifier {
  PartidaACiegas({required this.persona, required this.rival, required this.decir, this.charlar});
  final Side persona;
  final Future<NormalMove> Function(Partida p) rival;
  final Future<void> Function(String texto) decir;

  /// Contesta si lo dicho es conversación y no una jugada. Nulo si no lo es.
  final Future<String?> Function(String texto)? charlar;

  var partida = Partida();
  Position get posicion => partida.posicion;

  /// Nieve está pensando su jugada.
  var pensando = false;

  /// Stockfish falló y hay que volver a pedirle la jugada.
  var fallo = false;

  /// Jugadas entre las que hay que elegir o confirmar.
  List<NormalMove> opciones = const [];
  var _rendirse = false;

  /// «1-0», «0-1» o «1/2-1/2». Nulo si sigue.
  String? resultado;
  var _cerrada = false;
  bool get tocaPersona => resultado == null && posicion.turn == persona;

  Iterable<String> get frases => [
    ...frasesDeJugadas(posicion),
    ...ordenesCiegas,
    for (final q in Square.values) 'qué hay en ${casillaHablada(q)}', //
  ];

  Future<void> empezar() async {
    await _decir(tr(persona == Side.white ? 'Usted lleva las blancas. Diga su primera jugada.' : 'Usted lleva las negras. Empiezo yo.'));
    if (!_cerrada && !tocaPersona) await responder();
  }

  Future<void> _decir(String t) async {
    if (!_cerrada) await decir(t);
  }

  void _avisar() {
    if (!_cerrada) notifyListeners();
  }

  /// Entiende una frase. [confianza] es nula si se escribió.
  Future<PideCiegas?> oir(String texto, {double? confianza}) async {
    final dicho = simplificar(texto.replaceAll('[unk]', ' '));
    final t = ingles ? _ordenIngles(texto) ?? dicho : dicho;
    if (t.isEmpty) return null;
    bool hay(String r) => RegExp(r).hasMatch(t);

    final pendientes = opciones, rendirse = _rendirse;
    opciones = const [];
    _rendirse = false;
    _avisar();
    if (rendirse && hay(r'^si\b')) {
      resultado = persona == Side.white ? '0-1' : '1-0';
      _avisar();
      await _decir(tr('Partida terminada. Gracias por jugar.'));
      return null;
    }
    if (pendientes.isNotEmpty) {
      if (hay(r'^si\b') && pendientes.length == 1) {
        await _jugar(pendientes.single);
        return null;
      }
      final n = const ['primera', 'segunda', 'tercera', 'cuarta'].indexWhere((x) => hay('^(?:la )?$x\$'));
      if (n >= 0 && n < pendientes.length) {
        await _jugar(pendientes[n]);
        return null;
      }
    }
    if (hay(r'^no\b')) {
      if (pendientes.isNotEmpty || rendirse) await _decir(rendirse ? trf('Seguimos. {0}', [_turno()]) : tr('De acuerdo. Dígame la jugada otra vez.'));
      return null;
    }

    if (hay(r'\b(?:pantalla oscura|a oscuras|apaga la pantalla)\b')) return PideCiegas.oscurecer;
    if (hay(r'^(?:terminar|termina|salir|cuelga|adios|acabar)\b')) return PideCiegas.terminar;
    if (hay(r'\b(?:muestra|muestrame|ensename|enseñame|ver)\b.*\btablero\b')) return PideCiegas.mostrar;
    final casilla = RegExp(r'\bque (?:hay|pieza hay|pieza esta) en ([a-h][1-8])\b').firstMatch(casillasHabladas(t))?[1];
    if (casilla != null) {
      final q = Square.fromName(casilla);
      final x = posicion.board.pieceAt(q);
      await _decir(x == null ? trf('En {0} no hay nada.', [q.name]) : trf('En {0} hay {1}.', [q.name, nombrePieza(x)]));
    } else if (hay(r'\b(?:como (?:esta|va)(?! la partida)|describe|describeme|donde estan)\b|^posicion$')) {
      await _decir(describirTablero(posicion));
    } else if (hay(r'^(?:repite|repitelo|repetir|otra vez)\b|\b(?:ultima jugada|que (?:jugaste|has jugado|jugo))\b')) {
      await _decir(_ultima());
    } else if (hay(r'^(?:deshacer|deshaz|atras|vuelve atras|retira)\b')) {
      await _deshacer();
    } else if (hay(r'\b(?:me rindo|abandono)\b')) {
      if (resultado == null) {
        _rendirse = true;
        await _decir(tr('¿Quiere rendirse? Diga sí o no.'));
      }
    } else if (hay(r'\bayuda\b|\bque puedo (?:decir|hacer)\b')) {
      await _decir(tr(_ayuda));
    } else {
      final charla = resultado == null ? await charlar?.call(texto) : null;
      charla == null ? await _jugada(texto, confianza) : await _decir(charla);
    }
    return null;
  }

  /// Tablas de mutuo acuerdo.
  void acordarTablas() {
    resultado = '1/2-1/2';
    _avisar();
  }

  Future<void> _jugada(String texto, double? confianza) async {
    if (resultado != null) return _decir(tr('La partida ha terminado.'));
    if (!tocaPersona) return _decir(tr('Todavía me toca a mí.'));
    final p = posicion;
    // Lo escrito en inglés se pasa antes a la forma española.
    final d = leerDicha(p, ingles && confianza == null ? jugadaAEspanol(texto) : texto, confianza: confianza);
    if (d == null) return _decir(tr('No le he entendido. Diga la pieza y la casilla, como «caballo efe tres».'));
    if (d.opciones.isEmpty) return _decir(trf('Esa jugada no es legal ahora. {0}Pruebe con otra.', [p.isCheck ? tr('Está en jaque. ') : '']));
    // Se repite lo oído, por si no era eso: siempre puede deshacerla.
    if (!d.dudosa) return _jugar(d.opciones.single, eco: confianza == null ? '' : '${mayuscula(jugadaHablada(p, d.opciones.single))}. ');
    if (d.opciones.length > 4) return _decir(tr('Hay varias jugadas posibles. Diga la pieza, de qué casilla sale y a cuál va.'));
    opciones = d.opciones;
    _avisar();
    final l = [for (final m in opciones) jugadaHablada(p, m).split(tr(', jaque')).first];
    return _decir(l.length == 1 ? trf('¿Quiso decir {0}?', [l.single]) : trf('¿Cuál de estas? {0}.', [[for (final (i, x) in l.indexed) '${tr(const ['Primera', 'Segunda', 'Tercera', 'Cuarta'][i])}: $x'].join('. ')]));
  }

  /// Hace la jugada elegida y pide la respuesta.
  Future<void> elegir(NormalMove m) {
    opciones = const [];
    return _jugar(m);
  }

  Future<void> _jugar(NormalMove m, {String eco = ''}) async {
    if (!tocaPersona || !posicion.isLegal(m)) return;
    partida.jugar(m);
    if (_comprobarFinal()) return _decir('${_ultima()} ${_motivo()}');
    await responder(eco: eco);
  }

  /// Pide la jugada de Nieve. También sirve para reintentar si falló.
  Future<void> responder({String eco = ''}) async {
    if (pensando || resultado != null || tocaPersona) return;
    pensando = true;
    fallo = false;
    _avisar();
    try {
      final m = await rival(partida);
      if (_cerrada || resultado != null) return;
      partida.jugar(m);
      pensando = false;
      final fin = _comprobarFinal();
      _avisar();
      await _decir('$eco${_ultima()}${fin ? ' ${_motivo()}' : ''}');
    } on MotorNoDisponible catch (e) {
      fallo = true;
      pensando = false;
      _avisar();
      await _decir(trf('No he podido pensar mi jugada. {0}', [tr(e.motivo)]));
    } finally {
      pensando = false;
      _avisar();
    }
  }

  Future<void> _deshacer() async {
    final n = tocaPersona ? 2 : 1;
    if (resultado != null || pensando || partida.jugadas.length < n) return _decir(tr('No hay ninguna jugada suya que deshacer.'));
    partida = Partida.desdeUci(partida.inicial.fen, partida.uci.take(partida.jugadas.length - n).join(' '));
    fallo = false;
    _avisar();
    await _decir(trf('Deshecha. {0}', [partida.jugadas.isEmpty ? _turno() : '${_ultima()} ${_turno()}']));
  }

  String _turno() => tr(tocaPersona ? 'Le toca a usted.' : 'Me toca a mí.');

  /// «Juego caballo efe seis.» o «Usted jugó e cuatro.».
  String _ultima() {
    final u = partida.ultima;
    if (u == null) return tr('Todavía no hay jugadas.');
    final antes = _posiciones[partida.indice - 1];
    return trf(antes.turn == persona ? 'Usted jugó {0}.' : 'Juego {0}.', [jugadaHablada(antes, u)]);
  }

  String _motivo() => posicion.isCheckmate
      ? tr(posicion.turn == persona ? 'Gano yo. Ha sido una buena práctica.' : '¡Ha ganado usted!')
      : trf('Son tablas: {0}.', [tr(posicion.isStalemate ? 'rey ahogado' : posicion.isInsufficientMaterial ? 'no quedan piezas para dar mate' : posicion.halfmoves >= 100 ? 'cincuenta jugadas sin capturas ni avances de peón' : 'la posición se repitió tres veces')]);

  List<Position> get _posiciones {
    final l = [partida.inicial];
    for (final m in partida.jugadas) {
      l.add(l.last.play(m));
    }
    return l;
  }

  /// Piezas, turno, enroques y captura al paso: lo que cuenta para la repetición.
  static String _clave(Position p) => p.fen.split(' ').take(4).join(' ');

  bool _comprobarFinal() {
    final p = posicion;
    if (p.isCheckmate) {
      resultado = p.turn == Side.white ? '0-1' : '1-0';
    } else if (p.isStalemate || p.isInsufficientMaterial || p.halfmoves >= 100 || _posiciones.where((q) => _clave(q) == _clave(p)).length >= 3) {
      resultado = '1/2-1/2';
    }
    if (resultado != null) _avisar();
    return resultado != null;
  }

  @override
  void dispose() {
    _cerrada = true;
    super.dispose();
  }
}

/// «una torre blanca», «el rey negro».
String nombrePieza(Piece x) {
  if (ingles) return '${x.role == Role.king ? 'the' : 'a'} ${x.color == Side.white ? 'white' : 'black'} ${piezasEnIngles[x.role]}';
  final f = x.role == Role.queen || x.role == Role.rook;
  return '${x.role == Role.king ? 'el' : f ? 'una' : 'un'} ${nombresPieza[x.role]} ${x.color == Side.white ? 'blanc' : 'negr'}${f ? 'a' : 'o'}';
}

/// Todas las piezas, de quién es el turno y si hay jaque.
String describirTablero(Position p) {
  if (ingles) {
    String de(Side s) {
      final l = piezasDe(p, s);
      return [
        for (final r in [Role.king, Role.queen, Role.rook, Role.bishop, Role.knight, Role.pawn])
          if (p.board.piecesOf(s, r).squares.map((q) => q.name).toList() case final c when c.isNotEmpty && l.isNotEmpty) '${piezasEnIngles[r]}${c.length == 1 ? '' : 's'} on ${c.length == 1 ? c.single : '${c.take(c.length - 1).join(', ')} and ${c.last}'}',
      ].join('; ');
    }

    return 'White: ${de(Side.white)}.\nBlack: ${de(Side.black)}.\n${p.turn == Side.white ? 'White' : 'Black'} to move${p.isCheck ? ', in check' : ''}.';
  }
  String lado(Side s) {
    final l = piezasDe(p, s);
    final r = <String>[];
    for (final n in {for (final x in l) x.nombre}) {
      final c = [for (final x in l) if (x.nombre == n) x.casilla];
      final plural = c.length == 1 ? n : switch (n) {
        'peón' => 'peones',
        'alfil' => 'alfiles',
        _ => '${n}s',
      };
      r.add('$plural en ${enumerar(c)}');
    }
    return r.join('; ');
  }

  return 'Blancas: ${lado(Side.white)}.\nNegras: ${lado(Side.black)}.\nJuegan ${p.turn == Side.white ? 'blancas' : 'negras'}${p.isCheck ? ', en jaque' : ''}.';
}
