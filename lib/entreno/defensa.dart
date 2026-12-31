import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/explicacion.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/repaso.dart' show probabilidad;
import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../nieve/intencion.dart' show simplificar;

/// De qué trata un plan, lo que hay que mirar en la posición y lo que se busca en el libro.
enum Idea {
  ataque(r'atac\w* al rey|ataque|enroque (?:rival|contrario|enemigo)|mate|king ?side attack|attack', 'ataque al rey enrocado'),
  columna(r'columna|open file|\bfile\b', 'columna abierta torres'),
  ruptura(r'ruptura|romper|rompo|abrir el centro|avanzar?|avanzo|break|push', 'ruptura de peones'),
  pasado(r'peon pasado|pasado|coronar|passed pawn|promote', 'peón pasado'),
  cambio(r'cambi\w*|simplific\w*|trade|exchange|swap', 'cambiar piezas con ventaja'),
  casilla(r'casilla (?:fuerte|debil)|puesto avanzado|avanzada|outpost|weak square', 'puesto avanzado del caballo'),
  seguridad(r'enrocar\w*|enroco|proteger (?:a )?(?:mi |el )?rey|rey seguro|castle|king safety', 'seguridad del rey enroque'),
  desarrollo(r'desarroll\w*|sacar (?:las |mis )?piezas|activar|mejorar|develop|improve|activate', 'mejorar la peor pieza'),
  debilidad(r'debil\w*|peon (?:aislado|doblado|retrasado)|presion\w*|weak\w*|pressure|target', 'atacar un peón débil');

  const Idea(this.patron, this.libro);
  final String patron, libro;
}

/// Lo que se entiende de un plan escrito.
class PlanEscrito {
  PlanEscrito(String texto) : _s = simplificar(texto);
  final String _s;
  static const _papeles = {
    'peon': Role.pawn, 'pawn': Role.pawn, 'caballo': Role.knight, 'knight': Role.knight, 'alfil': Role.bishop, 'bishop': Role.bishop, //
    'torre': Role.rook, 'rook': Role.rook, 'dama': Role.queen, 'reina': Role.queen, 'queen': Role.queen, 'rey': Role.king, 'king': Role.king,
  };

  late final ideas = {for (final i in Idea.values) if (RegExp('\\b(?:${i.patron})').hasMatch(_s)) i};

  /// «llevar el caballo a d5»: la pieza y su destino. Sin pieza, cualquiera.
  late final destinos = () {
    final r = <({Role? papel, Square a})>[];
    final w = _s.split(RegExp('[^a-z0-9ñ]+'));
    Role? ultimo;
    var hace = 9;
    for (final (i, x) in w.indexed) {
      hace++;
      if (_papeles[x] case final p?) (ultimo, hace) = (p, 0);
      final m = RegExp(r'^[rdtacnbqk]?([a-h][1-8])$').firstMatch(x);
      if (m == null) continue;
      // «el caballo de f3 a d5»: f3 es de dónde sale.
      if (i > 0 && const {'de', 'desde', 'from', 'on'}.contains(w[i - 1]) && i + 1 < w.length && const {'a', 'hasta', 'to'}.contains(w[i + 1])) continue;
      r.add((papel: hace <= 5 ? ultimo : null, a: Square.fromName(m[1]!)));
    }
    return r;
  }();
  bool get vacio => ideas.isEmpty && destinos.isEmpty;
}

/// La misma posición con el turno cambiado, para contar jugadas seguidas de un bando. Nula si no sería legal.
Position? _otraVez(Position p) {
  try {
    final c = p.fen.split(' ');
    c[1] = c[1] == 'w' ? 'b' : 'w';
    c[3] = '-';
    return posicionDesdeFen(c.join(' '));
  } on PositionSetupException {
    return null;
  }
}

/// Camino más corto, de tres jugadas como mucho, si el rival no moviera.
List<NormalMove>? camino(Position p, Role? papel, Square a) {
  var frente = <(Position, List<NormalMove>, Square?)>[(p, const [], null)];
  final vistas = <(Square, Square)>{};
  for (var n = 0; n < 3; n++) {
    final siguiente = <(Position, List<NormalMove>, Square?)>[];
    for (final (q, van, pieza) in frente) {
      for (final m in jugadasLegales(q)) {
        if (pieza != null ? m.from != pieza : papel != null && q.board.roleAt(m.from) != papel) continue;
        if (m.promotion != null && m.promotion != Role.queen) continue;
        final d = destinoReal(q, m), origen = van.isEmpty ? m.from : van.first.from;
        if (d == a) return [...van, m];
        if (!vistas.add((origen, d))) continue;
        final r = _otraVez(q.play(m));
        if (r != null) siguiente.add((r, [...van, m], d));
      }
    }
    frente = siguiente;
  }
  return null;
}

bool _columnaAbierta(Position p, int c) => ![for (var f = 0; f < 8; f++) Square(f * 8 + c)].any((s) => p.board.roleAt(s) == Role.pawn);
bool _pasado(Position p, Square s, Side b) {
  for (var c = s.file - 1; c <= s.file + 1; c++) {
    if (c < 0 || c > 7) continue;
    for (var f = b == Side.white ? s.rank + 1 : s.rank - 1; f > 0 && f < 7; b == Side.white ? f++ : f--) {
      final x = p.board.pieceAt(Square(f * 8 + c));
      if (x != null && x.role == Role.pawn && x.color != b) return false;
    }
  }
  return true;
}

/// Lo que dice la posición sobre una idea. Nulo si no hay nada seguro que decir.
String? hechoDe(Position p, Idea i) {
  final yo = p.turn, tablero = p.board;
  Iterable<Square> de(Side b, Role r) => tablero.piecesOf(b, r).squares;
  switch (i) {
    case Idea.columna:
      final l = [for (var c = 0; c < 8; c++) if (_columnaAbierta(p, c)) 'abcdefgh'[c]];
      return l.isEmpty ? tr('No hay ninguna columna abierta todavía: antes hace falta un cambio de peones.') : trf('Columnas abiertas: {0}.', [enumerar(l)]);
    case Idea.pasado:
      final l = [for (final s in de(yo, Role.pawn)) if (_pasado(p, s, yo)) s.name];
      return l.isEmpty ? tr('Ahora mismo no tiene ningún peón pasado.') : trf('Tiene peón pasado en {0}.', [enumerar(l)]);
    case Idea.ataque:
      final rey = tablero.kingOf(yo.opposite)!;
      var n = 0;
      for (var d = 0; d < 64; d++) {
        final s = Square(d);
        if ((s.file - rey.file).abs() > 1 || (s.rank - rey.rank).abs() > 1) continue;
        n += tablero.attacksTo(s, yo).squares.where((x) => tablero.roleAt(x) != Role.pawn).toSet().isEmpty ? 0 : 1;
      }
      return n == 1 ? tr('Sus piezas apuntan a 1 casilla junto al rey rival.') : trf('Sus piezas apuntan a {0} casillas junto al rey rival.', [n]);
    case Idea.cambio:
      final d = material(p) * (yo == Side.white ? 1 : -1);
      return d > 0 ? tr('Tiene ventaja de material: cambiar piezas suele ayudarle.') : d < 0 ? tr('Va por detrás en material: cambiar piezas suele ayudar al rival.') : tr('El material está igualado: pregúntese qué pieza suya mejora con el cambio.');
    case Idea.seguridad:
      return p.castles.castlingRights.squares.any((s) => s.rank == (yo == Side.white ? 0 : 7)) ? tr('Todavía puede enrocar.') : tr('Ya no puede enrocar: su rey se protege con peones y piezas.');
    case Idea.debilidad:
      final l = [for (final s in de(yo.opposite, Role.pawn)) if (tablero.attacksTo(s, yo).isNotEmpty && tablero.attacksTo(s, yo.opposite).isEmpty) s.name];
      return l.isEmpty ? tr('Ningún peón rival atacado está sin defensa ahora mismo.') : trf('Peones rivales atacados y sin defensa: {0}.', [enumerar(l)]);
    case Idea.casilla || Idea.ruptura || Idea.desarrollo:
      return null;
  }
}

enum Turno { plan, respuesta, fin }

/// La conversación: la persona dice su plan, Nieve lo comprueba, le pone la mejor respuesta del rival y al final lo valora.
class Defensa {
  Defensa(this.posicion, this._consultar, this._libro);
  final Position posicion;
  final Future<Informe> Function(Position) _consultar;
  final Estudio _libro;

  var turno = Turno.plan;

  /// Lo que se ve en el tablero: después de la réplica del rival, la posición nueva.
  late Position ahora = posicion;
  Informe? _antes;
  Informe? _tras;
  PlanEscrito? _plan;
  NormalMove? _primera;
  var _pierde = 0.0, _prevista = false, _concreto = false;

  /// Probabilidad que se pierde, de 0 a 100, desde el lado de quien mueve en [p].
  static double _coste(Position p, Valor mejor, Valor suyo) => (probabilidad(mejor) - probabilidad(suyo)) * (p.turn == Side.white ? 1 : -1);

  Future<List<String>> decir(String texto) => switch (turno) {
    Turno.plan => _oirPlan(texto),
    Turno.respuesta => _oirRespuesta(texto),
    Turno.fin => Future.value(const []),
  };

  Future<List<String>> _oirPlan(String texto) async {
    final plan = _plan = PlanEscrito(texto);
    final jugada = switch (leerJugada(posicion, texto)) {
      LecturaUnica(:final jugada) => jugada,
      _ => null,
    };
    if (plan.vacio && jugada == null) return [tr('No me queda claro el plan. Dígame qué pieza mueve, a qué casilla y para qué. Por ejemplo: «llevo el caballo a d5 para atacar al rey».')];
    final r = <String>[], antes = _antes ??= await _consultar(posicion), mejor = leerLinea(posicion, antes.lineas.first.jugadas).first;
    NormalMove? m = jugada;
    for (final d in plan.destinos) {
      if (jugada != null) break;
      final c = camino(posicion, d.papel, d.a);
      final pieza = d.papel == null ? tr('ninguna pieza') : ingles ? 'any ${tr(nombresPieza[d.papel]!)}' : '${{Role.queen, Role.rook}.contains(d.papel) ? 'ninguna' : 'ningún'} ${nombresPieza[d.papel]}';
      if (c == null && posicion.board.sideAt(d.a) == posicion.turn) {
        r.add(trf('En {0} está ahora su propia pieza: {1}. Antes tendría que moverla.', [d.a.name, conArticulo(posicion.board.roleAt(d.a)!, d.a)]));
      } else if (c == null) {
        r.add(trf('No veo {0} que llegue a {1} en tres jugadas.', [pieza, d.a.name]));
      } else {
        if (c.length > 1) r.add(trf('Para llegar a {0} necesita {1} jugadas, y empieza con {2}. El rival mueve entre medias.', [d.a.name, c.length, sanEspanol(posicion, c.first)]));
        m ??= c.first;
      }
    }
    for (final i in plan.ideas) {
      if (hechoDe(posicion, i) case final h?) r.add(h);
    }
    _concreto = m != null;
    if (m == null) r.add(trf('Su idea no dice por qué jugada empieza. Probemos con {0}.', [sanEspanol(posicion, mejor)]));
    final primera = _primera = m ?? mejor, q = posicion.play(primera);
    if (q.isGameOver) {
      turno = Turno.fin;
      ahora = q;
      return [...r, q.isCheckmate ? trf('{0} es jaque mate: no hace falta defender más el plan.', [sanEspanol(posicion, primera)]) : tr('Con esa jugada la partida acaba en tablas.')];
    }
    final tras = await _consultar(q);
    _pierde = _coste(posicion, antes.lineas.first.valor, tras.lineas.first.valor);
    if (_concreto) r.add(compararJugada(p: posicion, jugada: primera, suya: tras.lineas.first.valor, mejor: mejor, deLaMejor: antes.lineas.first.valor));
    final replica = leerLinea(q, tras.lineas.first.jugadas).first;
    ahora = q.play(replica);
    if (ahora.isGameOver) {
      turno = Turno.fin;
      return [...r, trf('Pero tras {0} el rival juega {1} y la partida termina ahí.', [sanEspanol(posicion, primera), sanEspanol(q, replica)])];
    }
    turno = Turno.respuesta;
    return [...r, trf('Yo no le dejaría hacerlo gratis. Tras {0}, juego {1}. {2} ¿Qué hace usted ahora?', [sanEspanol(posicion, primera), sanEspanol(q, replica), explicarJugada(q, replica)])];
  }

  Future<List<String>> _oirRespuesta(String texto) async {
    // «Enroque», a secas, si solo hay uno posible.
    final enroques = RegExp(r'\b(?:enroque|enroco|enrocar\w*|castle)\b').hasMatch(simplificar(texto)) ? jugadasLegales(ahora).where((m) => esEnroque(ahora, m)).toList() : const <NormalMove>[];
    final leida = switch (leerJugada(ahora, texto)) {
      LecturaIlegal() when enroques.length == 1 => LecturaUnica(enroques.single),
      LecturaIlegal() when enroques.length > 1 => LecturaAmbigua(enroques),
      final l => l,
    };
    final NormalMove m;
    switch (leida) {
      case LecturaUnica(:final jugada):
        m = jugada;
      case LecturaAmbigua(:final opciones):
        return [trf('Hay más de una forma: {0}. ¿Cuál?', [opciones.map((x) => describir(ahora, x)).join(', ')])];
      case LecturaIlegal():
        final c = PlanEscrito(texto).destinos.map((d) => camino(ahora, d.papel, d.a)).nonNulls.where((c) => c.length == 1).firstOrNull;
        if (c == null) return [tr('Dígame una jugada legal desde la posición del tablero, por ejemplo «caballo a f5».')];
        m = c.first;
    }
    final p = ahora, tras = _tras ??= await _consultar(p), mejor = leerLinea(p, tras.lineas.first.jugadas).first, q = p.play(m);
    final r = <String>[];
    if (q.isCheckmate) {
      _prevista = true;
      r.add(tr('Es jaque mate. Mejor defensa del plan, imposible.'));
    } else if (!q.isGameOver) {
      final v = (await _consultar(q)).lineas.first.valor;
      _prevista = _coste(p, tras.lineas.first.valor, v) < 10;
      r.add(compararJugada(p: p, jugada: m, suya: v, mejor: mejor, deLaMejor: tras.lineas.first.valor));
    }
    ahora = q;
    turno = Turno.fin;
    return [...r, ..._veredicto()];
  }

  /// Tres puntos: concreto, encaja y previó la réplica.
  int get puntos => [_concreto, _concreto && _pierde < 10, _prevista].where((x) => x).length;

  List<String> _veredicto() {
    final linea = leerLinea(posicion, _antes!.lineas.first.jugadas.take(5)), libro = _plan!.ideas.map((i) => _libro.buscar(i.libro, cuantos: 1).pasajes.firstOrNull).nonNulls.firstOrNull;
    return [
      trf('Su plan se lleva {0} de 3 puntos.', [puntos]),
      _concreto ? tr('✓ Es concreto: sabe por qué jugada empieza.') : tr('✗ Le falta concretar: un plan empieza por una jugada.'),
      if (_concreto) _pierde < 10 ? trf('✓ Encaja con la posición: {0} no estropea nada.', [sanEspanol(posicion, _primera!)]) : trf('✗ No encaja con la posición: {0} le cuesta demasiado.', [sanEspanol(posicion, _primera!)]) else tr('✗ Sin una jugada suya no se puede medir si encaja con la posición.'),
      _prevista ? tr('✓ Tenía respuesta para el rival.') : tr('✗ La réplica del rival le hizo daño: antes de elegir un plan, busque la mejor respuesta contraria.'),
      '${tr('El plan de Stockfish, paso a paso:')}\n${explicarLinea(posicion, linea).join('\n')}',
      if (libro != null) '${trf('El libro lo trata en «{0}», página {1}:', [libro.tema, libro.pagina])}\n«${Pasaje.cita(libro.texto, 320)}»',
    ];
  }
}
