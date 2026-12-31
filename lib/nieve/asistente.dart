import '../idioma/idioma.dart';
import 'ingles.dart';
import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/foundation.dart';

import '../ajedrez/analizador.dart';
import '../ajedrez/explicacion.dart';
import '../ajedrez/explorador.dart';
import '../ajedrez/juego.dart' show Juego;
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/repaso.dart' show probabilidad;
import '../ajedrez/sesion.dart';
import '../cuenta/cuenta.dart';
import '../cuenta/cupo.dart';
import '../datos/repositorio.dart';
import '../entreno/libro.dart';
import '../pantallas/armazon.dart' show Seccion;
import 'acciones.dart';
import 'aperturas.dart';
import 'charla.dart';
import 'audiolibro.dart';
import 'estudio.dart';
import 'correccion.dart';
import 'intencion.dart';
import 'voz.dart';

/// Lo que Nieve propone hacer. Nada ocurre hasta que la persona pulsa el botón.
sealed class Propuesta {
  const Propuesta(this.boton);
  final String boton;
}

class IrAEjercicio extends Propuesta {
  const IrAEjercicio(super.boton, this.id);
  final String id;
}

class IrAPagina extends Propuesta {
  const IrAPagina(super.boton, this.pagina, {this.edicion});
  final int pagina;

  /// Capítulo. Nulo, el de los patrones de mate.
  final String? edicion;
}

class VerTablero extends Propuesta {
  const VerTablero(super.boton);
}

/// Ejercicio o página que la persona tiene abierto.
typedef Lugar = ({String? ejercicio, String? edicion, int? pagina});

class GuardarNota extends Propuesta {
  const GuardarNota(super.boton, this.contenido, [this.lugar]);
  final String contenido;

  /// Donde se dijo. Nulo, una nota suelta.
  final Lugar? lugar;
}

class Jugar extends Propuesta {
  const Jugar(super.boton, this.jugada, this.fen);
  final NormalMove jugada;

  /// Posición para la que se propuso. Si ha cambiado, ya no se aplica.
  final String fen;
}

class Preguntar extends Propuesta {
  const Preguntar(super.boton, this.texto);
  final String texto;
}

class PonerApertura extends Propuesta {
  const PonerApertura(super.boton, this.apertura);
  final Apertura apertura;
}

enum Origen { analizador, ultima, apertura, escribir }

/// Respuesta a «¿En qué posición?». Después se contesta lo que se había preguntado.
class ElegirPosicion extends Propuesta {
  const ElegirPosicion(super.boton, this.origen);
  final Origen origen;
}

/// Vuelve a la partida que había en el analizador antes de poner otra.
class Recuperar extends Propuesta {
  const Recuperar(super.boton, this.partida);
  final Partida partida;
}

/// Maneja la app.
class Hacer extends Propuesta {
  const Hacer(super.boton, this.accion);
  final Future<String?> Function(Acciones a) accion;
}

/// «¿Cuánto cuesta la app?». No confunde lo que cuesta una pieza o una jugada.
bool preguntaPrecio(String texto) {
  final s = simplificar(texto);
  if (RegExp(r'\b(?:peon(?: (?!de madera)|$)|torre|alfil|dama(?! de oro)|pieza|jugada|calidad|rook|bishop|piece|move)').hasMatch(s) && !RegExp(r'\b(?:app|aplicacion|plan|planes|cis|usd|dolares)\b').hasMatch(s)) return false;
  return RegExp(r'\b(?:cuanto (?:cuesta|vale|cobra\w*|sale|hay que pagar)|que precio|precios?|es gratis|es de pago|hay que pagar|how much|price|pricing|is it free)\b').hasMatch(s) &&
      (RegExp(r'\b(?:app|aplicacion|plan|planes|cis|gratis|pagar|precios?|suscripcion|caballo de plata|dama de oro|esto|usd|dolares|free|price|pricing|subscription|it|this)\b').hasMatch(s) || RegExp(r'^\W*(?:nieve )?(?:cuanto (?:cuesta|vale|cobra\w*)|how much)\W*$').hasMatch(s));
}

class Mensaje {
  Mensaje.persona(this.texto) : deNieve = false, fuente = null, propuestas = const [], orden = null, tablero = false, cuelga = false, concepto = null;
  Mensaje.nieve(this.texto, {this.fuente, this.propuestas = const [], this.orden, this.tablero = false, this.cuelga = false, this.concepto}) : deNieve = true;
  final String texto;
  final bool deNieve;

  /// De dónde sale la respuesta: las reglas, Stockfish, el libro o sus datos.
  final String? fuente;
  final List<Propuesta> propuestas;

  /// Orden clara de la persona, como «abre los ajustes»: se cumple sin preguntar.
  final Hacer? orden;

  /// Ha cambiado el tablero del analizador y conviene enseñarlo.
  final bool tablero;
  final bool cuelga;

  /// Término del glosario que se enseña con un tablero en movimiento, si lo tiene.
  final String? concepto;

  /// Ya se usó una propuesta que solo vale una vez.
  var usada = false;
}

const _reglas = 'Comprobado con las reglas';
const sinPartidas = 'Todavía no hay ninguna partida guardada.';

/// La partida más reciente que está guardada, lista para analizar.
Future<Partida?> ultimaPartida(Repositorio r) async {
  final g = (await r.partidas().first).firstOrNull;
  return g == null ? null : Partida.desdeUci(g.startFen, g.moves, titulo: trf('{0} contra {1}', [g.white, g.black]), indice: 0);
}

/// Contesta con hechos calculados y textos revisados. No genera texto libre.
class Asistente extends ChangeNotifier {
  Asistente(this.repo, this.analizador);
  final Repositorio repo;
  final Analizador analizador;

  /// Tope diario del plan gratis. Nulo: sin tope.
  Cupo? cupo;
  Audiolibro? audiolibro;
  Cuenta? cuenta;

  final mensajes = <Mensaje>[];

  /// Estado del dibujo de Nieve mientras trabaja. Nulo si está libre.
  String? trabajo;
  var _desechado = false;

  final _charla = Charla();

  /// Preguntas de un capítulo que Nieve está haciendo. Se puede hablar de otra cosa y contestar después.
  Leccion? _leccion;

  /// Partida en curso con Nieve, si la hay. La pone y la quita su pantalla.
  Mesa? _mesa;
  Mesa? get mesa => _mesa?.enJuego ?? false ? _mesa : null;
  void sentarse(Mesa m) => _mesa = m;
  void levantarse(Mesa m) {
    if (identical(_mesa, m)) _mesa = null;
  }

  Partida get _partida => mesa?.partida ?? analizador.partida;
  Partida get partida => _partida;

  Position get posicion => _partida.posicion;

  /// Lo que se entiende de [t] en la posición de la que se habla.
  Intencion entender(String t) => interpretar(t, _partida.posicion, enMesa: mesa != null, explorador: _explorador);
  Explorador? _explorador;

  /// Partida de la que se está hablando. Si en el analizador se abre otra, hay que volver a elegir.
  Partida? _elegida;
  bool get hayPosicion => mesa != null || identical(_elegida, _partida);

  /// Se habla de lo que hay en el analizador: la persona viene de verlo o lo ha elegido.
  void usarAnalizador() => _elegida = _partida;

  /// Pregunta que espera a que se elija la posición.
  Intencion? _pendiente;

  /// Pantallas abiertas a las que se puede unir una nota; la última es la que se ve.
  final lugares = <Lugar Function()>[];
  Lugar? get _lugar => lugares.lastOrNull?.call();

  /// Lo siguiente que se diga es el contenido de una nota.
  var esperaNota = false;

  /// Lo siguiente que se escriba son jugadas desde el principio.
  var _esperaJugadas = false;

  Future<Mensaje?> decir(String texto) {
    final t = texto.trim();
    if (t.isEmpty || trabajo != null) return Future.value();
    if (preguntaPrecio(t)) return _contestar(t, _precios);
    if (audiolibro != null) if (pedidoAudiolibro(t) case final p?) return _contestar(t, () => _escucharLibro(p));
    if (!(cupo?.puedeCharlar ?? true) && !_deLaPartida(t)) return _contestar(t, _hastaManana);
    cupo?.anotarCharla().ignore();
    return _contestar(t, () {
      if (_esperaJugadas) {
        _esperaJugadas = false;
        if (_leerJugadas(t) case final r?) return r;
      }
      if (esperaNota) {
        esperaNota = false;
        if (RegExp(r'^(?:no|mejor no|cancela|cancelar|dejalo|nada|ninguna)$').hasMatch(simplificar(t)) || ingles && RegExp(r'^(?:no thanks|cancel|never ?mind|forget it|nothing)$').hasMatch(llanoIngles(t))) return Mensaje.nieve(tr('De acuerdo, no anoto nada.'));
        return _proponerNota(mayusculaInicial(t));
      }
      if (_leccion != null) {
        if (_responderLeccion(simplificar(t)) case final r?) return r;
      }
      var q = entender(t);
      // Un nombre mal escrito o mal oído se arregla antes de buscarlo, y se dice qué se entendió.
      final arreglo = corregir(t);
      var pregunta = arreglo?.texto ?? t;
      if (arreglo != null) q = entender(pregunta);
      if (temaSuelto(pregunta) case final x? when q is NoEntiendo && !ingles) {
        pregunta = '¿qué es $x?';
        q = entender(pregunta);
      }
      // Una duda con respuesta preparada no se toma por una jugada que hacer, aunque nombre una casilla.
      if (saberDe(pregunta) case final s? when mesa == null) q = Saber(s);
      if (q is! PedirApertura) _pendiente = null;
      final r = Estudio.consulta(simplificar(pregunta)) && !otraCosa(simplificar(pregunta)) ? _bibliotecaria(pregunta, q) : _responder(q, pregunta);
      if (arreglo == null) return r;
      return r.then((m) => Mensaje.nieve('${trf('Entendí «{0}».', [arreglo.terminos.join('», «')])}\n\n${m.texto}', fuente: m.fuente, propuestas: m.propuestas, concepto: m.concepto));
    });
  }

  /// Mover, deshacer, rendirse y colgar nunca se cortan: jugar con Nieve no tiene tope.
  bool _deLaPartida(String t) {
    final q = entender(t);
    return q is Colgar || mesa != null && (q is ProponerJugada || q is JugadaIlegal || q is Deshacer || q is Rendirse || q is PedirTablas);
  }

  Future<Mensaje> _escucharLibro(({bool parar, bool empezar, Duration? tiempo}) p) async {
    final a = audiolibro!;
    if (!(cuenta?.todoAbierto ?? true)) {
      return Mensaje.nieve(tr('Puedo leerle el libro en voz alta, también con la pantalla apagada. El audiolibro viene con la Dama de oro.'), propuestas: [Hacer(tr('Ver los planes'), (a) => a.verPlanes())]);
    }
    if (!a.disponible) return Mensaje.nieve(tr('Por ahora solo puedo leer en voz alta en Android. Estamos preparando la versión para Windows.'));
    if (p.parar) {
      if (!a.abierto) return Mensaje.nieve(tr('Ahora mismo no estoy leyendo.'));
      final aqui = a.actual?.pagina;
      await a.parar();
      return Mensaje.nieve(a.suelto || aqui == null ? tr('Listo, dejo de leer.') : trf('Listo, dejo de leer. Nos quedamos en la página {0}.', [aqui]));
    }
    if (!p.empezar) return Mensaje.nieve(tr('Dígame cuánto tiempo quiere escuchar, por ejemplo: «activa el audiolibro por 1 hora y 25 minutos». Si no me dice un tiempo, leo hasta que me avise.'));
    if (Voz.actual.hayHabla == null) await Voz.actual.preparar();
    if (Voz.actual.hayHabla != true) return Mensaje.nieve(tr('Falta una voz en español en su teléfono. Instálela en los ajustes de Android, en «Salida de texto a voz», y vuelva a pedírmelo.'));
    final leida = await repo.lecturaActual(_lugar?.edicion);
    final edicion = _lugar?.edicion ?? leida?.editionId ?? repo.edicionInicial, pagina = _lugar?.pagina ?? leida?.lastPage ?? 1;
    if (!await a.empezar(edicion, pagina, tiempo: p.tiempo)) return Mensaje.nieve(tr('Desde esa página no queda nada que leer.'));
    final desde = trf('Empiezo en la página {0}.', [pagina]);
    return Mensaje.nieve(
      '$desde ${p.tiempo == null ? tr('Leo hasta que me diga «para el audiolibro».') : trf('Paro sola dentro de {0}.', [tiempoDicho(p.tiempo!)])} ${tr('Puede apagar la pantalla. Los botones de pausa están en los avisos del teléfono.')}',
    );
  }

  /// Las mismas cifras que la página de planes, servidor/planes.json. Una prueba las compara.
  Mensaje _precios() => cuenta?.activa ?? false
      ? Mensaje.nieve(
          '${trf('Empezar es gratis: el Peón de madera trae el volumen I y partidas contra mí sin límite, con {0} minutos de charla y {1} análisis al día.', [Cupo.minutosCharla, Cupo.partidasAlDia])}\n\n'
          '${tr('El Caballo de plata cuesta 5 USD al mes: quita esos topes y añade los volúmenes II, III y IV.')}\n\n'
          '${tr('La Dama de oro cuesta 10 USD al mes o 90 USD al año, y lo trae todo: el audiolibro, su tomo del mes y los libros para imprimir.')}',
          propuestas: [Hacer(tr('Ver los planes'), (a) => a.verPlanes())],
        )
      : Mensaje.nieve(tr('Esta copia es personal: lo tiene todo abierto y no se paga nada.'));

  Mensaje _hastaManana() => Mensaje.nieve(
    trf('Por hoy ya hemos hablado {0} minutos, que es lo que trae el Peón de madera. Mañana seguimos. Con el Caballo de plata o la Dama de oro podemos hablar sin límite. Jugar conmigo no tiene tope.', [Cupo.minutosCharla]),
    propuestas: [Hacer(tr('Ver los planes'), (a) => a.verPlanes())],
  );

  /// Ante una pregunta general, primero el libro: el apartado que se titula así o, si no, el pasaje que lo cubre casi todo.
  Future<Mensaje> _bibliotecaria(String t, Intencion q) async {
    // El glosario solo si su término dice todo lo preguntado: «peón de dama aislado» no es «peón».
    if (q case Definir(:final terminos)) {
      final pedido = Pasaje.raices(t).toSet(), cubre = {for (final x in terminos) for (final c in [x.nombre, ...x.claves]) ...Pasaje.raices(c)};
      if (cubre.containsAll(pedido)) return _responder(q);
    }
    if (q is Charlar && q.tema != Tema.favorita || q is BuscarEnLibro || q is QuienEstaMejor || q is MejorJugada || q is Amenazas || q is VerProgreso || q is QueEstudiar || q is Hoy) return _responder(q);
    // Las respuestas preparadas y revisadas, como cuánto vale cada pieza, van antes que un párrafo del libro.
    if (q is Saber) return _responder(q);
    final libro = await Estudio.cargar(), cerca = _lugar?.edicion;
    // Un apartado que se titula justo así manda; si no, el párrafo que presenta la palabra.
    var h = libro.titulado(t, cerca: cerca);
    if (h == null || !libro.titulaJusto(h.pasajes.first, t)) h = libro.definicion(t) ?? h;
    if (h == null) {
      final b = libro.buscar(t, cerca: cerca);
      if (b.pasajes.isNotEmpty && b.justo && b.faltan.isEmpty && libro.nombraTodo(b.pasajes.first, t)) h = b;
    }
    if (h == null) return _responder(q, t);
    final m = _citar(libro, h);
    // En una apertura también se puede mirar qué se juega.
    if (q case SaberApertura(apertura: final a?)) {
      return Mensaje.nieve(m.texto, fuente: m.fuente, propuestas: [...m.propuestas.take(2), Preguntar(tr('¿Qué se juega más?'), trf('Estadísticas de {0}', [aperturaIdioma(a.nombre)]))]);
    }
    return m;
  }

  /// Añade lo que dice la persona y la respuesta. Nulo si no había nada que decir o aún se estaba pensando.
  Future<Mensaje?> _contestar(String t, FutureOr<Mensaje> Function() responder) async {
    if (t.isEmpty || trabajo != null) return null;
    mensajes.add(Mensaje.persona(t));
    trabajo = 'pensando';
    _avisar();
    Mensaje r;
    try {
      _explorador ??= Explorador.listo ?? await Explorador.cargar();
      r = await responder();
    } on MotorNoDisponible catch (e) {
      r = Mensaje.nieve(trf('No he podido consultar a Stockfish. {0}', [tr(e.motivo)]));
    } catch (e) {
      r = Mensaje.nieve(trf('Algo ha fallado y no puedo responder a eso. ({0})', [e]));
    }
    trabajo = null;
    return informar(r);
  }

  /// Añade un mensaje de Nieve.
  Mensaje informar(Mensaje m) {
    mensajes.add(m);
    _avisar();
    return m;
  }

  /// Hace lo que se propuso en [m]. Devuelve la respuesta de Nieve, si la hay.
  Future<Mensaje?> aceptar(Mensaje m, Propuesta p, Acciones a) async {
    Future<Mensaje?> hacer(Future<String?> f) async {
      final no = await f;
      return no == null ? null : informar(Mensaje.nieve(no));
    }

    switch (p) {
      case Preguntar(:final texto):
        return decir(texto);
      case GuardarNota():
        await guardarNota(m, p);
        return mensajes.last;
      case Jugar():
        if (m.usada) return null;
        jugar(m, p);
        return mensajes.last;
      case PonerApertura(:final apertura):
        return _contestar(aperturaIdioma(apertura.nombre), () => _ponerApertura(apertura));
      case ElegirPosicion():
        return _contestar(p.boton, () => _elegir(p.origen));
      case Recuperar(:final partida):
        if (m.usada) return null;
        m.usada = true;
        analizador.abrir(partida);
        usarAnalizador();
        return informar(Mensaje.nieve(tr('He vuelto a poner lo que había.'), tablero: true));
      case VerTablero():
        return hacer(a.irA(Seccion.analizar));
      case IrAPagina(:final pagina, :final edicion):
        return hacer(a.abrirPagina(pagina, edicion: edicion));
      case IrAEjercicio(:final id):
        return hacer(a.abrirEjercicio(id));
      case Hacer(:final accion):
        return hacer(accion(a));
    }
  }

  void borrar() {
    if (trabajo != null) return;
    mensajes.clear();
    _elegida = _pendiente = null;
    _esperaJugadas = false;
    _leccion = null;
    _avisar();
  }

  static String _enLugar(Lugar? l) => switch (l) {
    null => '',
    (ejercicio: _?, edicion: _, pagina: _) => tr(' en este ejercicio'),
    _ => trf(' en la página {0}', [l.pagina]),
  };

  Mensaje _proponerNota(String contenido) {
    final l = _lugar;
    return Mensaje.nieve('${trf('¿Guardo esta nota{0}?', [_enLugar(l)])}\n\n«$contenido»', propuestas: [GuardarNota(tr('Sí, guardar'), contenido, l)]);
  }

  Future<void> guardarNota(Mensaje m, GuardarNota n) async {
    if (m.usada) return;
    m.usada = true;
    try {
      final l = n.lugar;
      await repo.crearNota(n.contenido, edicion: l?.edicion, pagina: l?.pagina, ejercicio: l?.ejercicio);
      mensajes.add(Mensaje.nieve(trf('Nota guardada{0}. La encontrará en Notas.', [_enLugar(l)])));
    } catch (e) {
      m.usada = false;
      mensajes.add(Mensaje.nieve(trf('No he podido guardar la nota. ({0})', [e])));
    }
    _avisar();
  }

  /// Hace en el tablero la jugada propuesta, si la posición sigue siendo la misma.
  void jugar(Mensaje m, Jugar j) {
    if (m.usada) return;
    m.usada = true;
    if (_partida.posicion.fen != j.fen) {
      mensajes.add(Mensaje.nieve(tr('La posición ha cambiado desde que propuse esa jugada, así que no la hago. Escríbala otra vez.')));
    } else {
      final san = sanIdioma(_partida.posicion, j.jugada);
      if (mesa case final x?) {
        // Con la jugada puede terminar la partida: el tablero ya lo dice.
        x.jugar(j.jugada);
      } else {
        analizador.jugar(j.jugada);
        usarAnalizador();
      }
      mensajes.add(Mensaje.nieve(trf('Hecho: {0} está en el tablero.', [san])));
    }
    _avisar();
  }

  void _avisar() {
    if (!_desechado) notifyListeners();
  }

  @override
  void dispose() {
    _desechado = true;
    super.dispose();
  }

  Future<Informe> _motor(Position p) async {
    trabajo = 'consultando';
    _avisar();
    final hecho = analizador.informe;
    // Durante una partida la conversación no puede hacer esperar.
    if (mesa != null) return analizador.consultar(p, tiempo: const Duration(seconds: 1));
    if (hecho != null && hecho.terminado && p.fen == analizador.posicion.fen) return hecho;
    return analizador.consultar(p);
  }

  String _fuente(Informe i) => trf('{0}, profundidad {1}', [analizador.nombre, i.profundidad]);

  /// [dicho] es la pregunta ya corregida; sin él, lo último que se escribió.
  Future<Mensaje> _responder(Intencion q, [String? escrito]) async {
    final p = _partida.posicion;
    if (mesa case final m?) {
      if (await _enMesa(m, q) case final r?) return r;
    }
    switch (q) {
      case Saludar():
        return Mensaje.nieve(tr('Hola, soy Nieve. Pregúnteme por una posición, por un término de ajedrez o por sus ejercicios. También puedo poner una apertura o llevarle a otra parte de la app.'));
      case Agradecer():
        return Mensaje.nieve(tr('De nada. Aquí sigo.'));
      case PedirAyuda():
        return Mensaje.nieve(
          tr('Puedo decirle quién está mejor, buscar la mejor jugada, explicar una jugada, mirar qué amenaza el rival, definir términos, poner aperturas y contarle qué se juega en ellas, buscar en el libro, tomarle la lección de un capítulo, abrir ejercicios y páginas, y guardar notas. También puede decirme una jugada, como «caballo efe tres», o una orden, como «abre los ajustes» o «vamos a jugar a ciegas».'),
        );
      case MarcarHecho():
        return Mensaje.nieve(tr('No puedo marcar un ejercicio como hecho sin que lo haga. Resuélvalo y quedará registrado solo.'), propuestas: [Preguntar(tr('¿Qué ejercicio me toca?'), tr('¿Qué ejercicio me toca?'))]);
      case Deshacer():
        return Mensaje.nieve(tr('Desde el chat no puedo deshacer jugadas. En la partida a ciegas sí: diga «deshacer».'));
      case NoEntiendo():
        final dicho = escrito ?? mensajes.last.texto, suyo = deAjedrez(simplificar(dicho));
        // Antes de rendirse, mira si el libro lo explica. Solo lo da por respuesta si el párrafo nombra todo lo preguntado.
        final consulta = Estudio.consulta(simplificar(dicho)) && !otraCosa(simplificar(dicho));
        if (!ingles && (consulta || suyo && mesa == null)) {
          final libro = await Estudio.cargar(), h = libro.buscar(dicho, cerca: _lugar?.edicion);
          if (h.pasajes.firstOrNull case final p?) {
            if (h.justo && libro.nombraTodo(p, dicho)) return _citar(libro, h);
            return Mensaje.nieve('No encuentro eso explicado en el libro, y prefiero no inventarlo. Si quiere, le leo lo más parecido.', fuente: 'Libro', propuestas: [Preguntar('Léame lo más parecido', '¿Qué dice el libro sobre ${Pasaje.palabras(dicho)}?'), IrAPagina('Ver la página ${p.pagina}: ${p.tema.split(': ').first}', p.pagina, edicion: p.edicion)]);
          }
        }
        return Mensaje.nieve(tr(suyo ? 'No tengo una respuesta segura para eso, y prefiero no inventarla. Si dice «ayuda», le cuento lo que puedo hacer.' : Charla.limite));
      case Saber(:final texto):
        return Mensaje.nieve(texto);
      case Charlar(:final tema):
        return Mensaje.nieve(tema == null ? tr(Charla.limite) : _charla.sobre(tema));
      case Soplar():
        return _responder(const MejorJugada());
      case PedirTablas() || Rendirse():
        return Mensaje.nieve(tr('Ahora no estamos jugando ninguna partida.'));

      case Definir(:final terminos):
        return Mensaje.nieve(
          terminos.map((t) => terminos.length == 1 ? tr(t.texto) : '${tr(t.nombre)}. ${tr(t.texto)}').join('\n\n'),
          fuente: tr('Glosario de CIS'),
          concepto: terminos.length == 1 ? terminos.single.nombre : null,
          propuestas: [
            for (final t in terminos)
              if (t.pagina case final n?) IrAPagina(terminos.length == 1 ? trf('Abrir la página {0}', [n]) : trf('{0}: página {1}', [tr(t.nombre), n]), n),
            if (terminos.length == 1) Preguntar(tr('¿Qué dice el libro?'), trf('¿Qué dice el libro sobre {0}?', [tr(terminos.single.nombre).toLowerCase()])),
          ],
        );
      case BuscarEnLibro(:final tema):
        return _libro(tema);
      case ResumirPagina(:final numero):
        return _resumir(numero);
      case TomarLeccion():
        return _tomarLeccion(q);

      case AbrirEjercicio(:final referencia):
        final e = await repo.buscarEjercicio(referencia);
        if (e == null) return Mensaje.nieve(tr('No encuentro ese ejercicio. Diga el volumen, el capítulo y el número, por ejemplo «volumen dos capítulo diecisiete ejercicio treinta y siete».'));
        final capituloE = int.parse(e.exerciseId.substring(4, 6));
        return Mensaje.nieve('${ingles ? 'Exercise ${e.number}' : e.title}: ${e.mateIn > 0 ? trf('mate en {0}, ', [e.mateIn]) : ''}${trf('página {0} del capítulo {1}.', [e.page, capituloE])}', fuente: tr('Libro'), orden: Hacer(tr('Abrir ejercicio'), (a) => a.abrirEjercicio(e.exerciseId)));
      case AbrirPagina(:final numero):
        final id = (await repo.lecturaActual())?.editionId ?? repo.edicionInicial, n = (await repo.edicion(id)).pages, capitulo = lugarIdioma(nombreEdicion(id));
        return numero < 1 || numero > n
            ? Mensaje.nieve(trf('{0} tiene {1} páginas.', [capitulo, n]), fuente: tr('Libro'), propuestas: [IrAPagina(tr('Abrir el capítulo'), 1, edicion: id)])
            : Mensaje.nieve(trf('Aquí tiene la página {0}. {1}.', [numero, capitulo]), fuente: tr('Libro'), propuestas: [IrAPagina(trf('Abrir la página {0}', [numero]), numero, edicion: id)]);
      case QueEstudiar():
        return _queEstudiar();
      case VerProgreso(:final dias):
        return _progreso(dias);
      case Anotar(:final contenido):
        if (contenido.isNotEmpty) return _proponerNota(contenido);
        esperaNota = true;
        return Mensaje.nieve(trf('Dígame qué anoto{0}.', [_enLugar(_lugar)]));

      case JugadaIlegal():
        return Mensaje.nieve(trf('No encuentro ninguna jugada legal de {0} que corresponda a eso. Compruebe la casilla o si la posición es la que usted quiere.', [bandoIdioma(p.turn)]), fuente: tr(_reglas), propuestas: [VerTablero(tr('Ver el tablero'))]);
      case ProponerJugada(:final opciones):
        usarAnalizador();
        if (opciones.length > 1) {
          return Mensaje.nieve(tr('Puede ser más de una jugada. ¿Cuál quiere hacer?'), fuente: tr(_reglas), propuestas: [for (final m in opciones) Jugar(describirIdioma(p, m), m, p.fen)]);
        }
        final m = opciones.single;
        return Mensaje.nieve('${trf('¿Hago {0} en {1}?', [sanIdioma(p, m), tr(mesa == null ? 'el analizador' : 'nuestra partida')])}\n\n${explicarJugadaIdioma(p, m)}', fuente: tr(_reglas), propuestas: [Jugar(tr('Sí, jugar'), m, p.fen), Preguntar(tr('¿Es buena?'), trf('¿Es buena {0}?', [sanIdioma(p, m)]))]);
      case ProbarJugada(:final opciones):
        usarAnalizador();
        if (opciones.length > 1) {
          return Mensaje.nieve(tr('Puede ser más de una jugada. ¿Cuál quiere probar?'), fuente: tr(_reglas), propuestas: [for (final m in opciones) Preguntar(describirIdioma(p, m), trf('¿Y si juego {0}?', [sanIdioma(p, m)]))]);
        }
        return _probar(p, opciones.single);

      case ExplicarUltima():
        final u = _partida.ultima;
        if (u == null) return _sinJugada();
        final antes = _antes();
        return Mensaje.nieve(explicarJugadaIdioma(antes, u), fuente: tr(_reglas), propuestas: [Preguntar(tr('¿Fue buena?'), tr('¿Fue buena esa jugada?'))]);
      case JuzgarUltima():
        final u = _partida.ultima;
        return u == null ? _sinJugada() : _probar(_antes(), u, hecha: true);
      case ExplicarLinea():
        return _linea();
      // «¿Y ahora qué hago?» sin nada en el tablero pregunta por el siguiente paso, no por una jugada.
      case MejorJugada() when !hayPosicion && RegExp(r'^(?:nieve )?(?:y )?(?:ahora )?que hago(?: ahora)?\W*$').hasMatch(simplificar(escrito ?? mensajes.last.texto)):
        return _queEstudiar();
      case QuienEstaMejor() || MejorJugada() || Amenazas() when !hayPosicion:
        _pendiente = q;
        return _enQuePosicion();
      case QuienEstaMejor():
        if (_final(p) case final f?) return Mensaje.nieve(f, fuente: tr(_reglas));
        final i = await _motor(p);
        return Mensaje.nieve(explicarValorIdioma(p, i.lineas.first.valor), fuente: _fuente(i), propuestas: [Preguntar(tr('¿Cuál es la mejor jugada?'), tr('¿Cuál es la mejor jugada?'))]);
      case MejorJugada():
        return _mejor(p);
      case Amenazas():
        return _amenazas(p);

      case PedirApertura(:final apertura):
        return apertura == null ? _queApertura() : _ponerApertura(apertura);
      case SaberApertura(:final apertura):
        return _apertura(apertura);
      case Ir(:final seccion):
        final nombre = ingles ? _secciones[seccion]! : seccion.texto;
        return Mensaje.nieve(trf('Abro {0}.', [nombre]), orden: Hacer(trf('Ir a {0}', [nombre]), (a) => a.irA(seccion)));
      case IrAZona(:final zona):
        return switch (zona) {
          Zona.camino => Mensaje.nieve(tr('Vamos al Camino.'), orden: Hacer(tr('Abrir el Camino'), (a) => a.abrirCamino())),
          Zona.calendario => Mensaje.nieve(tr('Abro el calendario.'), orden: Hacer(tr('Abrir el calendario'), (a) => a.abrirCalendario())),
          Zona.lecciones => Mensaje.nieve(tr('Vamos a las lecciones.'), orden: Hacer(tr('Abrir las lecciones'), (a) => a.abrirLecciones())),
          Zona.informe => Mensaje.nieve(tr('Abro su informe del mes.'), orden: Hacer(tr('Abrir el informe'), (a) => a.abrirInforme())),
          Zona.derrotas => Mensaje.nieve(tr('Aprendamos de sus derrotas.'), orden: Hacer(tr('Abrir mis derrotas'), (a) => a.abrirDerrotas())),
          Zona.certificados => Mensaje.nieve(tr('Abro sus certificados.'), orden: Hacer(tr('Abrir los certificados'), (a) => a.abrirCertificados())),
        };
      case JugarPartida(:final nivel, :final color, aCiegas: true):
        return Mensaje.nieve(tr('Juguemos a ciegas.'), orden: Hacer(tr('Jugar a ciegas'), (a) => a.aCiegas(nivel: nivel, color: color)));
      case JugarPartida(:final nivel, :final color):
        return Mensaje.nieve(tr('Preparo la partida.'), orden: Hacer(tr('Jugar'), (a) => a.jugar(nivel: nivel, color: color)));
      case AnalizarUltima():
        if (await ultimaPartida(repo) == null) return Mensaje.nieve(tr(sinPartidas));
        return Mensaje.nieve(tr('Abro su última partida.'), orden: Hacer(tr('Analizar mi última partida'), (a) => a.analizarUltimaPartida()));
      case Hoy(empezar: true):
        return Mensaje.nieve(tr('Empecemos.'), orden: Hacer(tr('Entrenar hoy'), (a) => a.entrenarHoy()));
      case Hoy():
        final m = await _queEstudiar();
        return Mensaje.nieve(m.texto, fuente: m.fuente, propuestas: [Hacer(tr('Entrenar hoy'), (a) => a.entrenarHoy())]);
      case Colgar():
        return Mensaje.nieve(tr('Hasta luego.'), cuelga: true);
    }
  }

  /// Conversación durante una partida. Nulo si se contesta como siempre.
  Future<Mensaje?> _enMesa(Mesa m, Intencion q) async {
    final p = m.partida.posicion;
    // Mientras Nieve piensa su jugada, el motor está ocupado.
    if (p.turn != m.persona && (q is QuienEstaMejor || q is MejorJugada || q is Amenazas || q is PedirTablas || q is ProbarJugada || q is Soplar || q is Charlar && (q.tema?.deLaPartida ?? true))) {
      return Mensaje.nieve(tr('Un momento, que estoy pensando mi jugada. Pregúnteme en cuanto mueva.'));
    }
    Future<double> suya(Position x) async {
      final v = probabilidad((await _motor(x)).lineas.first.valor);
      return m.persona == Side.white ? v : 100 - v;
    }

    switch (q) {
      case PedirTablas():
        final n = m.partida.jugadas.length;
        final (acepta, texto) = _charla.tablas(n < Juego.minimoTablas ? 50 : 100 - await suya(p), n);
        if (acepta && m.enJuego && m.partida.posicion.fen == p.fen) m.acordarTablas();
        return Mensaje.nieve(texto);
      case Rendirse():
        return Mensaje.nieve(tr('¿Seguro que quiere rendirse?'), propuestas: [Hacer(tr('Sí, me rindo'), (_) async {
          if (m.enJuego) m.rendirse();
          return tr('De acuerdo. Ha sido un placer. Ya puede repasar la partida.');
        })]);
      case QuienEstaMejor() || Charlar(tema: Tema.partida):
        return Mensaje.nieve('${_charla.marcha(Marcha.de(await suya(p)))} ${_materialDe(m)}');
      case Charlar(tema: final t?) when const {Tema.creeGanar, Tema.creePerder, Tema.creeIgual}.contains(t):
        return Mensaje.nieve('${_charla.acuerdo(t, Marcha.de(await suya(p)))} ${_materialDe(m)}');
      case Charlar(tema: Tema.jugadaPropia || Tema.error):
        final opinion = await _suJugada(m, suya);
        final error = q.tema == Tema.error ? '${_charla.sobre(Tema.error)} ' : '';
        return Mensaje.nieve(opinion == null ? '$error${tr('Haga una jugada y le digo qué me parece.')}' : '$error$opinion');
      case Charlar(tema: Tema.queTactica) || MejorJugada():
        return _pista(m, p);
      case Soplar():
        m.contarPista();
        return _mejor(p);
      case Charlar(tema: null):
        return Mensaje.nieve('${_charla.marcha(Marcha.de(await suya(p)))} ${tr('¿Qué está pensando jugar?')}');
      case ProbarJugada(opciones: [_]):
        m.contarPista();
        return null;
      default:
        return null;
    }
  }

  static String _materialDe(Mesa m) {
    final d = material(m.partida.posicion) * (m.persona == Side.white ? 1 : -1);
    if (d == 0) return tr('Tenemos el mismo material.');
    final cuanto = d.abs() == 1 ? tr('un peón') : trf('{0} peones', [d.abs()]);
    return trf(d > 0 ? 'Usted lleva el equivalente a {0} de más.' : 'Yo llevo el equivalente a {0} de más.', [cuanto]);
  }

  /// Qué le parece a Nieve la última jugada de la persona. Nulo si aún no ha movido.
  Future<String?> _suJugada(Mesa m, Future<double> Function(Position) suya) async {
    final l = m.partida.posiciones;
    final i = [for (var i = 0; i < m.partida.jugadas.length; i++) if (l[i].turn == m.persona) i].lastOrNull;
    if (i == null) return null;
    final antes = l[i], hecha = m.partida.jugadas[i];
    final informe = await _motor(antes);
    final mejor = leerLinea(antes, informe.lineas.first.jugadas).firstOrNull;
    if (mejor == null) return null;
    final v = probabilidad(informe.lineas.first.valor);
    final pierde = mejor == hecha || l[i + 1].isGameOver ? 0.0 : (m.persona == Side.white ? v : 100 - v) - await suya(l[i + 1]);
    return _charla.jugada(sanIdioma(antes, hecha), pierde, sanIdioma(antes, mejor));
  }

  /// Orienta sin dar la jugada, como haría un amigo.
  Future<Mensaje> _pista(Mesa m, Position p) async {
    final j = leerLinea(p, (await _motor(p)).lineas.first.jugadas).firstOrNull;
    if (j == null) return Mensaje.nieve(tr('Ahora mismo no veo nada claro.'));
    m.contarPista();
    final pieza = conArticuloIdioma(p.board.roleAt(j.from)!, j.from);
    final jaque = p.play(j).isCheck, captura = p.board.pieceAt(j.to) != null;
    return Mensaje.nieve(
      jaque
          ? trf('Hay algo ahí. Busque un jaque con {0}.', [pieza])
          : captura
          ? trf('Mire {0}: hay algo que puede capturar.', [pieza])
          : trf('No veo un golpe inmediato. Yo movería {0}. ¿A qué casilla?', [pieza]),
      propuestas: [Preguntar(tr('Dígame la jugada'), tr('Dígame la jugada'))],
    );
  }

  Mensaje _enQuePosicion([String antes = '']) => Mensaje.nieve(
    '$antes${tr('¿En qué posición?')}',
    propuestas: [
      if (_partida.jugadas.isNotEmpty || _partida.inicial.fen != Chess.initial.fen) ElegirPosicion(tr('La del analizador'), Origen.analizador),
      ElegirPosicion(tr('Mi última partida'), Origen.ultima),
      ElegirPosicion(tr('Poner una apertura'), Origen.apertura),
      ElegirPosicion(tr('Escribir jugadas'), Origen.escribir),
    ],
  );

  Future<Mensaje> _elegir(Origen o) async {
    switch (o) {
      case Origen.analizador:
        usarAnalizador();
        return _seguirCon('');
      case Origen.ultima:
        final p = await ultimaPartida(repo);
        if (p == null) return _enQuePosicion('${tr(sinPartidas)} ');
        p.ir(p.jugadas.length);
        return _colocar(p, trf('He puesto el final de su última partida, {0}.', [p.titulo]));
      case Origen.apertura:
        return _queApertura();
      case Origen.escribir:
        _esperaJugadas = true;
        return Mensaje.nieve(tr('Escriba las jugadas desde el principio, por ejemplo «e4 e5 Cf3».'));
    }
  }

  /// Qué es una apertura, qué se juega después y cómo acaban las partidas.
  Future<Mensaje> _apertura(Apertura? a) async {
    final e = _explorador!, p = a?.partida ?? _partida;
    if (p.indice == 0) return Mensaje.nieve(tr('Todavía no hay jugadas en el tablero. Haga las primeras y le digo qué apertura es.'));
    final n = e.aperturaDe(p), pos = p.posicion;
    final cabeza = a != null
        ? '${aperturaIdioma(a.nombre)}: ${_textos(p)}.'
        : n == null
        ? tr('Este comienzo no tiene nombre en mi lista.')
        : e.nombreDe(pos) != null
        ? trf('Es esta: {0}.', [aperturaIdioma(n.nombre)])
        : trf('La partida empezó con esta apertura: {0}.', [aperturaIdioma(n.nombre)]);
    final js = e.jugadas(pos), total = js.fold(0, (s, j) => s + j.total);
    String pct(int x) => ingles ? '${(100 * x / total).round()}%' : '${(100 * x / total).round()}\u00a0%';
    final String datos;
    if (js.isEmpty) {
      datos = tr('De esta posición no tengo bastantes partidas para darle cifras.');
    } else {
      final [primera, ...otras] = [for (final j in js.take(3)) '${sanIdioma(pos, j.jugada)} (${pct(j.total)})'];
      int suma(int Function(JugadaJugada) f) => js.fold(0, (s, j) => s + f(j));
      datos = '${trf('En {0} partidas ganaron las blancas el {1}, las negras el {2} y hubo tablas en el {3}.', [enMilesIdioma(total), pct(suma((j) => j.blancas)), pct(suma((j) => j.negras)), pct(suma((j) => j.tablas))])}\n\n'
          '${trf('Lo más jugado ahora es {0}', [primera])}${otras.isEmpty ? '' : trf('. Después, {0}', [otras.join(tr(' y '))])}.';
    }
    // En plena partida el motor está ocupado, y decir la mejor jugada sería una pista.
    final i = mesa != null || pos.isGameOver ? null : await _motor(pos);
    final mejor = i == null ? null : leerLinea(pos, i.lineas.first.jugadas).firstOrNull;
    return Mensaje.nieve(
      '$cabeza\n\n$datos${mejor == null ? '' : '\n\n${trf('Stockfish prefiere {0}.', [sanIdioma(pos, mejor)])}'}',
      fuente: [if (js.isNotEmpty) tr(Explorador.fuente), if (i != null) _fuente(i)].join('. '),
      propuestas: [
        if (a != null && mesa == null) PonerApertura(tr('Ponerla en el tablero'), a),
        if (a?.nombre ?? n?.nombre case final x?) Preguntar(tr('¿Qué dice el libro?'), trf('¿Qué dice el libro sobre {0}?', [aperturaIdioma(x).split(RegExp('[:,]')).first.toLowerCase()])),
      ],
    );
  }

  Mensaje _queApertura() => Mensaje.nieve(trf('¿Qué apertura? Puede decirme otra: conozco {0} aperturas y variantes.', [enMilesIdioma(_explorador?.nombres.length ?? aperturas.length)]), propuestas: [for (final a in aperturas) if (principales.contains(a.nombre)) PonerApertura(aperturaIdioma(a.nombre), a)]);

  /// Las jugadas de [p], con las letras del idioma.
  static String _textos(Partida p) {
    if (!ingles) return p.textos.join(' ');
    var x = p.inicial;
    final l = <String>[];
    for (final m in p.jugadas) {
      l.add(sanIdioma(x, m));
      x = x.play(m);
    }
    return l.join(' ');
  }

  Future<Mensaje> _ponerApertura(Apertura a) {
    final p = a.partida;
    return _colocar(p, '${aperturaIdioma(a.nombre)}: ${_textos(p)}.');
  }

  /// Pone [p] en el analizador y contesta lo que estuviera pendiente. Lo que había se puede recuperar.
  Future<Mensaje> _colocar(Partida p, String texto) {
    final antes = _partida;
    analizador.abrir(p);
    usarAnalizador();
    return _seguirCon(texto, antes: antes.jugadas.isEmpty && antes.inicial.fen == Chess.initial.fen ? null : antes);
  }

  Future<Mensaje> _seguirCon(String texto, {Partida? antes}) async {
    final q = _pendiente;
    _pendiente = null;
    final r = q == null ? null : await _responder(q);
    return Mensaje.nieve(
      [texto, ?r?.texto].where((s) => s.isNotEmpty).join('\n\n'),
      fuente: r?.fuente,
      propuestas: [...?r?.propuestas, if (q == null) Preguntar(tr('¿Quién está mejor?'), tr('¿Quién está mejor?')), if (antes != null) Recuperar(tr('Recuperar lo que había'), antes)],
      tablero: true,
    );
  }

  /// Nulo si no parecen jugadas: entonces se contesta como a cualquier otra frase.
  Future<Mensaje>? _leerJugadas(String t) {
    final p = Partida();
    const letras = {'rey': 'R', 'dama': 'D', 'reina': 'D', 'torre': 'T', 'alfil': 'A', 'caballo': 'C', 'peon': '', 'peón': ''};
    final limpio = casillasHabladas(t)
        .replaceAll(RegExp(r'\d+\s*\.+|[,;…]'), ' ')
        .replaceAll(RegExp(r'enroque corto', caseSensitive: false), '0-0')
        .replaceAll(RegExp(r'enroque largo', caseSensitive: false), '0-0-0')
        .replaceAllMapped(RegExp('\\b(${letras.keys.join('|')}) +(?:a +|por +)?(?=[a-h][1-8])', caseSensitive: false), (m) => letras[m[1]!.toLowerCase()]!);
    for (final s in limpio.trim().split(RegExp(r'\s+'))) {
      // Las letras inglesas también valen si solo encaja una jugada.
      // En inglés, «Rb1» es la torre: la notación inglesa va primero.
      final enIngles = ingles ? p.posicion.parseSan(s) : null;
      final m = enIngles is NormalMove ? p.posicion.normalizeMove(enIngles) as NormalMove : switch (leerJugada(p.posicion, s)) {
        LecturaUnica(:final jugada) => jugada,
        LecturaAmbigua() => null,
        LecturaIlegal() => switch (p.posicion.parseSan(s)) {
          final NormalMove m => p.posicion.normalizeMove(m) as NormalMove,
          _ => null,
        },
      };
      if (m == null) {
        if (p.jugadas.isEmpty) return null;
        _esperaJugadas = true;
        return Future.value(Mensaje.nieve(trf('Leí {0}, pero «{1}» no es una jugada clara ahí. Escríbalas otra vez desde el principio.', [_textos(p), s])));
      }
      p.jugar(m);
    }
    return _colocar(p, trf('He puesto {0}.', [_textos(p)]));
  }

  static List<Preguntar> get ejemplos => [
    Preguntar(tr('¿Quién está mejor?'), tr('¿Quién está mejor?')),
    Preguntar(tr('¿Cuál es la mejor jugada?'), tr('¿Cuál es la mejor jugada?')),
    Preguntar(tr('¿Qué amenaza el rival?'), tr('¿Qué amenaza el rival?')),
    Preguntar(tr('¿Qué es una clavada?'), tr('¿Qué es una clavada?')),
    Preguntar(tr('¿Qué ejercicio me toca?'), tr('¿Qué ejercicio me toca?')),
  ];

  Position _antes() {
    var p = _partida.inicial;
    for (final m in _partida.jugadas.take(_partida.indice - 1)) {
      p = p.play(m);
    }
    return p;
  }

  Mensaje _sinJugada() => Mensaje.nieve(tr('Todavía no hay ninguna jugada hecha en el analizador. Haga una y vuelva a preguntarme.'), propuestas: [VerTablero(tr('Ver el tablero'))]);

  String? _final(Position p) => p.isCheckmate
      ? '${trf('La partida ha terminado: es jaque mate y ganan {0}.', [bandoIdioma(p.turn.opposite)])} ${textoEncierroIdioma(p)}'
      : p.isStalemate
      ? trf('La partida ha terminado en tablas por ahogado: {0} no están en jaque, pero no tienen ninguna jugada legal.', [bandoIdioma(p.turn)])
      : p.isInsufficientMaterial
      ? tr('Son tablas: no quedan piezas suficientes para dar mate.')
      : null;

  Future<Mensaje> _mejor(Position p) async {
    if (_final(p) case final f?) return Mensaje.nieve(f, fuente: tr(_reglas));
    final i = await _motor(p);
    final l = i.lineas.first;
    final todas = leerLinea(p, l.jugadas);
    var linea = todas.take(5).toList();
    // No se corta antes de una recaptura: el balance saldría al revés.
    bool captura(int n) {
      var q = p;
      for (final x in todas.take(n)) {
        q = q.play(x);
      }
      return q.board.pieceAt(todas[n].to) != null;
    }
    var largo = linea.length;
    while (largo < todas.length && captura(largo)) {
      largo++;
    }
    linea = todas.take(largo).toList();
    if (linea.isEmpty) return Mensaje.nieve(tr('Stockfish no ha dado ninguna jugada. Pruebe a analizar otra vez.'));
    final m = linea.first;
    return Mensaje.nieve(
      [
        trf('Stockfish propone {0}.', [sanIdioma(p, m)]),
        explicarJugadaIdioma(p, m),
        if (linea.length > 1) '${trf('La continuación que calcula es {0}.', [(ingles ? numerarIdioma(p, linea) : numerar(p, linea)).join(' ')])} ${terminaEnCaptura(p, linea) ? '' : balanceIdioma(p, linea)}'.trim(),
        explicarValorIdioma(p, l.valor),
      ].join('\n\n'),
      fuente: _fuente(i),
      propuestas: [Jugar(trf('Hacer {0}', [sanIdioma(p, m)]), m, p.fen)],
    );
  }

  /// Si la línea acaba capturando, la cuenta de material puede salir al revés.
  static bool terminaEnCaptura(Position p, List<NormalMove> linea) {
    var q = p;
    for (final m in linea.take(linea.length - 1)) {
      q = q.play(m);
    }
    return q.board.pieceAt(linea.last.to) != null;
  }

  Future<Mensaje> _probar(Position p, NormalMove m, {bool hecha = false}) async {
    final q = p.play(m);
    final hecho = explicarJugadaIdioma(p, m);
    final accion = [if (!hecha) Jugar(trf('Hacer {0}', [sanIdioma(p, m)]), m, p.fen)];
    if (q.isGameOver) return Mensaje.nieve(hecho, fuente: tr(_reglas), propuestas: accion);
    final a = await _motor(p);
    final mejor = leerLinea(p, a.lineas.first.jugadas).firstOrNull;
    if (mejor == null) return Mensaje.nieve(hecho, fuente: tr(_reglas), propuestas: accion);
    if (mejor == m) return Mensaje.nieve('$hecho\n\n${tr('Es la primera opción de Stockfish.')} ${explicarValorIdioma(p, a.lineas.first.valor)}', fuente: _fuente(a), propuestas: accion);
    final b = await _motor(q);
    final l = b.lineas.first;
    final linea = leerLinea(q, l.jugadas).take(4).toList();
    return Mensaje.nieve(
      [
        hecho,
        compararJugadaIdioma(p: p, jugada: m, suya: l.valor, mejor: mejor, deLaMejor: a.lineas.first.valor),
        if (linea.isNotEmpty) '${trf('La respuesta que calcula es {0}.', [(ingles ? numerarIdioma(q, linea) : numerar(q, linea)).join(' ')])} ${balanceIdioma(p, [m, ...linea])}'.trim(),
      ].join('\n\n'),
      fuente: _fuente(b),
      propuestas: accion,
    );
  }

  /// Amenazas de quien no tiene el turno.
  Future<Mensaje> _amenazas(Position p) async {
    if (_final(p) case final f?) return Mensaje.nieve(f, fuente: tr(_reglas));
    final yo = bandoIdioma(p.turn), el = bandoIdioma(p.turn.opposite);
    if (p.isCheck) {
      final n = jugadasLegales(p).length;
      return Mensaje.nieve(trf('{0} están dando jaque. Primero hay que responder a eso: {1} tienen {2}.', [mayuscula(el), yo, n == 1 ? tr('una sola jugada legal') : trf('{0} jugadas legales', [n])]), fuente: tr(_reglas));
    }
    final q = pasar(p);
    if (q == null) return Mensaje.nieve(tr('En esta posición no puedo calcular la amenaza por separado. Pregúnteme por la mejor jugada.'), fuente: tr(_reglas));
    final mates = matesSiPasa(p);
    if (mates.isNotEmpty) return Mensaje.nieve(trf('Cuidado: si {0} no hacen nada, {1} dan mate con {2}.', [yo, el, sanIdioma(q, mates.first)]), fuente: tr(_reglas));
    final i = await _motor(q);
    final l = leerLinea(q, i.lineas.first.jugadas);
    if (l.isEmpty) return Mensaje.nieve(tr('No he podido calcular la amenaza.'));
    return Mensaje.nieve('${trf('Si pudieran jugar ahora, {0} elegirían {1}.', [el, sanIdioma(q, l.first)])}\n\n${explicarJugadaIdioma(q, l.first)}', fuente: trf('{0}, con el turno cambiado', [_fuente(i)]));
  }

  Mensaje _linea() {
    final p = _partida;
    final resto = p.jugadas.skip(p.indice).toList();
    final desde = p.posicion;
    if (resto.isEmpty) {
      if (p.jugadas.isEmpty) return _sinJugada();
      return _texto(p.inicial, p.jugadas);
    }
    return _texto(desde, resto);
  }

  Mensaje _texto(Position desde, List<NormalMove> l) {
    const tope = 10;
    return Mensaje.nieve(
      [
        ...explicarLineaIdioma(desde, l.take(tope)),
        if (l.length > tope) trf('He explicado las {0} primeras de {1} jugadas. Avance en el analizador y pregúnteme otra vez para seguir.', [tope, l.length]),
      ].join('\n\n'),
      fuente: tr(_reglas),
    );
  }

  static const _secciones = {
    Seccion.inicio: 'Home', Seccion.libro: 'Books', Seccion.entrenar: 'Training', Seccion.analizar: 'Analysis',
    Seccion.nieve: 'Nieve', Seccion.progreso: 'Progress', Seccion.notas: 'Notes', Seccion.ajustes: 'Settings',
  };

  /// Contesta con las palabras del libro y dice dónde están.
  Future<Mensaje> _libro(String tema) async {
    if (Pasaje.raices(tema).isEmpty) {
      // «¿Qué dice el libro de esto?» con un ejercicio abierto: lo que se explicó antes de proponerlo.
      if (_lugar?.ejercicio case final id?) {
        final e = await repo.buscarEjercicio(id), c = e == null ? null : (await repo.capitulos()).where((c) => c.clave == e.capitulo).firstOrNull;
        if (c != null) {
          final libro = await Estudio.cargar(), h = libro.buscar(e!.nombreBloque, solo: c.edicion.editionId);
          return h.pasajes.isNotEmpty ? _citar(libro, h) : Mensaje.nieve(trf('Este ejercicio es del capítulo {0}, «{1}».', [c.numero, c.titulo]), fuente: tr('Libro'), propuestas: [IrAPagina(tr('Abrir el capítulo'), 1, edicion: c.edicion.editionId)]);
        }
      }
      return Mensaje.nieve(tr('¿Qué busco en el libro? Diga, por ejemplo, «¿qué dice el libro sobre la clavada?».'));
    }
    final libro = await Estudio.cargar(), r = libro.buscar(tema, cerca: _lugar?.edicion);
    if (r.pasajes.isNotEmpty) return _citar(libro, r);
    return Mensaje.nieve(
      r.faltan.isEmpty ? tr('He buscado en los 49 capítulos y el libro no trata eso, al menos con esas palabras.') : trf('El libro no trata eso: «{0}» no aparece en ninguno de los 49 capítulos.', [r.faltan.first]),
      fuente: tr('Libro'),
      propuestas: [Hacer(tr('Ver las lecciones'), (a) => a.abrirLecciones())],
    );
  }

  static String _donde(Pasaje p) => lugarIdioma('${nombreEdicion(p.edicion)}, página ${p.pagina}');

  Mensaje _citar(Estudio e, Hallazgo h) {
    final l = h.pasajes, p = l.first;
    return Mensaje.nieve(
      '${ingles ? '${tr('El libro solo está en español.')} ' : ''}${tr(h.justo ? 'El libro dice' : 'No encuentro justo eso. Lo más cercano en el libro')}:\n\n«${e.cita(p)}»\n\n${trf('Está en «{0}».', [p.tema])}',
      fuente: _donde(p),
      propuestas: [
        IrAPagina(trf('Abrir la página {0}', [p.pagina]), p.pagina, edicion: p.edicion),
        for (final x in l.skip(1)) IrAPagina(trf('También en {0}, página {1}', [lugarIdioma(nombreEdicion(x.edicion).replaceFirst('Volumen', 'volumen').replaceFirst('Capítulo', 'capítulo')), x.pagina]), x.pagina, edicion: x.edicion),
        Preguntar(tr('Tómeme la lección'), trf('Tómame la lección del capítulo {0}', [_capituloDe(p.edicion)])),
      ],
    );
  }

  static int _capituloDe(String edicion) => int.parse(RegExp(r'\d+$').firstMatch(nombreEdicion(edicion))![0]!);

  /// Entradilla y apartados de una página, sin añadir nada.
  Future<Mensaje> _resumir(int? numero) async {
    final id = _lugar?.edicion ?? (await repo.lecturaActual())?.editionId, n = numero ?? _lugar?.pagina ?? (await repo.lecturaActual())?.lastPage;
    if (id == null || n == null) return Mensaje.nieve(tr('Abra primero una página del libro y pídamelo otra vez.'));
    final l = (await Estudio.cargar()).pagina(id, n);
    if (l.isEmpty) return Mensaje.nieve(trf('En la página {0} no hay texto que resumir: son diagramas, ejercicios o soluciones.', [n]), fuente: lugarIdioma(nombreEdicion(id)));
    final partes = {for (final p in l.skip(1)) if (p.tema.contains(': ')) p.tema.split(': ').last};
    return Mensaje.nieve(
      '${ingles ? '${tr('El libro solo está en español. Este es el texto:')}\n\n' : ''}«${l.first.tema.split(': ').first}»\n\n${Pasaje.cita(l.first.texto, 360)}${partes.isEmpty ? '' : '\n\n${trf('Lo explica en: {0}.', [partes.join('; ')])}'}',
      fuente: _donde(l.first),
      propuestas: [Preguntar(tr('Tómeme la lección'), trf('Tómame la lección del capítulo {0}', [_capituloDe(id)])), IrAPagina(trf('Abrir la página {0}', [n]), n, edicion: id)],
    );
  }

  Future<Mensaje> _tomarLeccion(TomarLeccion q) async {
    final caps = await repo.capitulos(), libro = await Estudio.cargar();
    String? id;
    if (q.capitulo case final n?) {
      id = caps.where((c) => c.numero == n).firstOrNull?.edicion.editionId;
      if (id == null) return Mensaje.nieve(trf('El libro tiene {0} capítulos. ¿De cuál le pregunto?', [caps.length]));
    } else if (q.tema.isNotEmpty) {
      id = libro.buscar(q.tema, cerca: _lugar?.edicion).pasajes.firstOrNull?.edicion;
      if (id == null) return Mensaje.nieve(trf('No encuentro ese tema en el libro. Dígame un capítulo, del 1 al {0}.', [caps.length]));
    }
    id ??= _lugar?.edicion ?? (await repo.lecturaActual())?.editionId ?? caps.first.edicion.editionId;
    final c = caps.firstWhere((c) => c.edicion.editionId == id), suyos = [for (final e in await repo.ejercicios().first) if (e.capitulo == c.clave) e];
    final l = [for (final e in suyos) if (e.kind == 'vf') e]..shuffle();
    if (l.isEmpty) {
      final e = suyos.first;
      return Mensaje.nieve(trf('El capítulo {0} no tiene preguntas de verdadero o falso. Puede practicarlo con sus ejercicios.', [c.numero]), fuente: tr('Libro'), propuestas: [IrAEjercicio(tr('Abrir el primero'), e.exerciseId)]);
    }
    _leccion = Leccion(c.clave, id, l.take(5).toList());
    final entrada = trf('Le tomo la lección del capítulo {0}, «{1}». Son {2} preguntas.', [c.numero, c.titulo, _leccion!.preguntas.length]);
    return _preguntaDe(ingles ? '$entrada ${tr('El libro y sus preguntas solo están en español.')}' : entrada);
  }

  Mensaje _preguntaDe(String antes) {
    final l = _leccion!;
    return Mensaje.nieve(
      '$antes\n\n${l.hechas + 1}. ${tr('¿Verdadero o falso?')} ${l.actual.datos['statement']}',
      fuente: lugarIdioma(l.actual.lugar),
      propuestas: [Preguntar(tr('Verdadero'), tr('Verdadero')), Preguntar(tr('Falso'), tr('Falso'))],
    );
  }

  /// Nulo si lo que se ha dicho no es una respuesta.
  FutureOr<Mensaje>? _responderLeccion(String t) {
    final l = _leccion!;
    if (ingles) t = const {'true': 'verdadero', 't': 'verdadero', 'yes': 'verdadero', 'false': 'falso', 'its true': 'verdadero', 'its false': 'falso', 'stop': 'parar', 'quit': 'parar', 'stop the quiz': 'parar'}[t] ?? t;
    if (RegExp(r'^(?:para|parar|basta|termina|terminar|ya no|dejalo|salir|fin)(?: la leccion)?$').hasMatch(t)) {
      _leccion = null;
      return Mensaje.nieve(trf('Lo dejamos aquí. Contestó {0} de {1}.', [l.hechas, l.preguntas.length]));
    }
    final no = RegExp(r'^(?:es |creo que (?:es )?|yo digo (?:que )?)?(?:falso|falsa|no|mentira|incorrecto|f)$').hasMatch(t);
    if (!no && !RegExp(r'^(?:es |creo que (?:es )?|yo digo (?:que )?)?(?:verdadero|verdadera|verdad|cierto|si|correcto|v)$').hasMatch(t)) return null;
    final e = l.actual, bien = e.datos['answer'] == !no;
    if (!bien) l.fallos.add(e);
    l.hechas++;
    final frase = '${tr(bien ? 'Correcto' : 'No')}. ${(e.datos['solution_text'] as String).trim()}';
    if (!l.terminada) return _preguntaDe(frase);
    _leccion = null;
    return _finDeLeccion(l, frase);
  }

  Future<Mensaje> _finDeLeccion(Leccion l, String frase) async {
    final libro = await Estudio.cargar(), n = _capituloDe(l.edicion);
    // Dónde se explica lo que falló.
    final repaso = <int>{for (final e in l.fallos) ?libro.buscar('${e.datos['statement']}', solo: l.edicion, cuantos: 1).pasajes.firstOrNull?.pagina}.take(2);
    final hechos = {for (final i in await repo.intentos().first) i.exerciseId};
    final suyos = [for (final e in await repo.ejercicios().first) if (e.capitulo == l.capitulo && e.kind != 'vf') e];
    final toca = suyos.where((e) => !hechos.contains(e.exerciseId)).firstOrNull ?? (suyos.isEmpty ? null : suyos[Random().nextInt(suyos.length)]);
    final aciertos = l.hechas - l.fallos.length;
    return Mensaje.nieve(
      '$frase\n\n${trf('Ha acertado {0} de {1}.', [aciertos, l.hechas])} ${l.fallos.isEmpty ? trf('Capítulo {0} bien aprendido.', [n]) : tr(repaso.isEmpty ? 'Repase el capítulo y lo intentamos otra vez.' : 'Repase lo que falló y lo intentamos otra vez.')}${toca == null ? '' : tr(' Ahora, a la práctica.')}',
      fuente: tr('Libro'),
      propuestas: [
        for (final p in repaso) IrAPagina(trf('Repasar la página {0}', [p]), p, edicion: l.edicion),
        if (toca != null) IrAEjercicio(ingles ? 'Do exercise ${toca.number}' : 'Hacer el ${toca.nombre.toLowerCase()}', toca.exerciseId),
        Preguntar(tr('Otras preguntas'), trf('Tómame la lección del capítulo {0}', [n])),
      ],
    );
  }

  Future<Mensaje> _queEstudiar() async {
    final todos = await repo.ejercicios().first;
    final r = Resumen(await repo.intentos().first, todos.length);
    final repetir = todos.where((e) => const {Estado.repetir, Estado.incorrecto}.contains(r.ultimo[e.exerciseId]?.status)).firstOrNull;
    final nuevo = todos.where((e) => !r.ultimo.containsKey(e.exerciseId)).firstOrNull;
    String n(int x) => x > 95 ? trf('la práctica P{0}', [x - 95]) : trf('el ejercicio {0}', [x]);
    final e = repetir ?? nuevo;
    if (e == null) return Mensaje.nieve(trf('Ya intentó los {0} ejercicios y no le queda ninguno por repetir.', [todos.length]), fuente: tr('Sus intentos'));
    return Mensaje.nieve(
      trf(repetir != null ? 'Le propongo repetir {0}, porque la última vez hubo errores.' : 'Le propongo {0}, el primero que aún no ha intentado.', [n(e.number)]),
      fuente: tr('Sus intentos'),
      propuestas: [IrAEjercicio(tr('Abrir ejercicio'), e.exerciseId), if (repetir != null && nuevo != null) IrAEjercicio(tr('Prefiero uno nuevo'), nuevo.exerciseId)],
    );
  }

  Future<Mensaje> _progreso(int? dias) async {
    final todos = await repo.ejercicios().first;
    final l = await repo.intentos().first;
    final r = Resumen(l, todos.length);
    final hoy = repo.ahora();
    if (dias != null) {
      final d = DateTime(hoy.year, hoy.month, hoy.day - dias), sig = DateTime(d.year, d.month, d.day + 1);
      final x = l.where((i) => !i.finishedAt.isBefore(d) && i.finishedAt.isBefore(sig)).toList();
      final cuando = tr(dias == 0 ? 'Hoy' : 'Ayer');
      if (x.isEmpty) return Mensaje.nieve(trf('{0} no hay ningún intento guardado.', [cuando]), fuente: tr('Sus intentos'));
      final bien = x.where((i) => i.status == Estado.aprobado).length;
      return Mensaje.nieve(trf('{0} hizo {1} y aprobó {2}.', [cuando, x.length == 1 ? tr('un intento') : trf('{0} intentos', [x.length]), bien]), fuente: tr('Sus intentos'));
    }
    if (l.isEmpty) return Mensaje.nieve(tr('Todavía no hay intentos guardados. ¿Empezamos?'), fuente: tr('Sus intentos'), propuestas: [Preguntar(tr('¿Qué ejercicio me toca?'), tr('¿Qué ejercicio me toca?'))]);
    final racha = r.racha(hoy);
    return Mensaje.nieve(
      trf('Ha intentado {0} de {1} ejercicios. Aprobados: {2}. Para repetir: {3}. Al primer intento aprobó el {4} %. Lleva {5} practicando.', [r.ultimo.length, todos.length, r.cuantos(Estado.aprobado), r.cuantos(Estado.repetir), r.precision, racha == 1 ? tr('1 día seguido') : trf('{0} días seguidos', [racha])]),
      fuente: tr('Sus intentos'),
    );
  }
}
