import '../idioma/idioma.dart';
import 'ingles.dart';
import 'package:dartchess/dartchess.dart' hide File;

import '../ajedrez/juego.dart';
import '../ajedrez/partida.dart';
import 'intencion.dart' show simplificar;

/// Partida que la persona está jugando con Nieve. Mientras hay una, se habla de ella y no del analizador.
abstract class Mesa {
  Partida get partida;
  Side get persona;

  /// Falso cuando la partida ha terminado.
  bool get enJuego;
  void jugar(NormalMove m);

  /// Nieve ha enseñado una jugada o la pieza que hay que mover.
  void contarPista();
  void acordarTablas();
  void rendirse();
}

/// De qué se habla. No se nombra ninguna jugada: eso va por otro lado.
enum Tema {
  creeGanar(r'\b(?:voy|vengo|estoy|sigo|siento que (?:voy|estoy)) (?:muy |bastante |claramente |un poco )?(?:ganando|mejor|arriba|bien)\b|\b(?:te|le) (?:estoy|voy) ganando\b|\btengo ventaja\b|\b(?:te|le) (?:voy a ganar|gano|tengo)\b|\b(?:voy a|puedo) ganar\b'),
  creePerder(r'\b(?:voy|vengo|estoy|sigo|siento que (?:voy|estoy)) (?:muy |bastante |claramente |un poco )?(?:perdiendo|peor|abajo|mal|perdid[oa])\b|\bme (?:estas|vas|va|esta) (?:ganando|a ganar)\b|\b(?:voy a perder|no tengo salida|ya perdi)\b'),
  creeIgual(r'\b(?:vamos|estamos|esta|va) (?:muy |casi |bastante )?(?:iguales|igualad[oa]s?|parej[oa]s?|empatad[oa]s?)\b'),
  partida(r'\bcomo (?:te |le )?(?:parece|ves|ve|va|vas|vamos|voy|esta|estoy)\b|\bque (?:te |le )?(?:parece|opinas|opina|piensas|piensa)\b|\b(?:tu|su) opinion\b'),
  jugadaPropia(r'\b(?:buen[ao]|gran|genial|excelente|bonit[ao]|lind[ao]|fuerte|perfect[ao]|mal[ao]|regular)\b.*\b(?:jugada|tactica|ataque|movimiento|idea|combinacion|sacrificio)\b|\b(?:jugada|tactica|ataque|movimiento|idea|combinacion|sacrificio)\b.*\b(?:buen[ao]|gran|genial|excelente|bonit[ao]|lind[ao]|fuerte|perfect[ao]|mal[ao]|regular|gusta|encanta)\b|\bjugue (?:bien|mal)\b'),
  queTactica(r'\b(?:que|cual|alguna|hay|dame|dime)\b.*\b(?:tacticas?|plan|estrategia|combinacion|pista|consejo|ideas?)\b|\bque (?:me )?(?:aconsejas|aconseja)\b|\bque (?:puedo|podria|deberia) (?:hacer|usar|intentar)\b|\bayudame\b|\bque hago(?: ahora)?\W*$|\bque (?:me )?conviene (?:jugar|mover|hacer)\b|^(?:nieve )?(?:una |dame una )?pista\W*$'),
  error(r'\b(?:me equivoque|la regue|que error|que tonto|que tonta|no vi|se me (?:paso|escapo|olvido)|me (?:deje|comiste|comio|quitaste)|meti la pata)\b'),
  elogio(r'\b(?:juegas|juega) (?:muy |bastante )?(?:bien|fuerte)\b|\beres (?:muy |tan |una )?(?:buena|fuerte|lista|inteligente|crack|genial)\b|\bbien jugado\b|\bbuena (?:jugada )?nieve\b'),
  tristeza(r'\b(?:(?:estoy|me siento|ando) (?:muy |un poco |algo )?(?:triste|mal de animo|deprimid[oa]|sol[oa])|tuve un mal dia)\b'),
  nervios(r'\b(?:nervios[oa]?|nervios|estres(?:ad[oa])?|presion|miedo|tens[oa])\b'),
  cansancio(r'\b(?:cansad[oa]|sueño|aburrid[oa]|agotad[oa])\b'),
  dificil(r'\b(?:dificil|complicad[oa]|no se que (?:hacer|jugar|mover)|estoy atascad[oa])\b'),
  animo(r'^(?:como estas|que tal(?: estas)?|todo bien|como te va|como te sientes)$'),
  favorita(r'\b(?:favorit[oa]s?|que pieza te gusta|te gusta (?:mas|el ajedrez))\b'),
  broma(r'\b(?:chiste|broma|hazme reir|algo gracioso)\b'),
  risa(r'^(?:(?:ja|je|ji)+|(?:ja|je|ji)+ .*|que risa.*)$'),
  asentir(r'^(?:ok|okey|vale|bien|bueno|ya|aja|claro|si|entiendo|interesante|ya veo|perfecto|listo|muy bien)$');

  const Tema(this._patron);
  final String _patron;

  /// Solo tienen sentido con una partida delante.
  bool get deLaPartida => index <= queTactica.index || this == error;

  /// [t], simplificado. Nulo si no habla de ninguno.
  static Tema? de(String t, {required bool enMesa}) {
    for (final x in const [animo, favorita, broma, risa, asentir, creePerder, creeGanar, creeIgual, error, elogio, jugadaPropia, queTactica, tristeza, nervios, cansancio, dificil, partida]) {
      if ((enMesa || !x.deLaPartida) && RegExp(x._patron).hasMatch(t)) return x;
    }
    return null;
  }
}

final _pideTablas = RegExp(r'^(?:nieve )?(?:tablas|empate|empatamos)$|\b(?:ofrezco|propongo|pido|quiero|acepta(?:s|ria|rias)?|dame|firmamos|hacemos|acordamos|damos)\b.*\b(?:tablas|empate)\b|\b(?:tablas|empate) (?:si|te parece|le parece|de acuerdo)\b');
final _seRinde = RegExp(r'\b(?:me rindo|abandono|quiero rendirme)\b');
bool pideTablas(String t) => _pideTablas.hasMatch(t);
bool seRinde(String t) => _seRinde.hasMatch(t);

final _ajedrez = RegExp(r'\b(?:ajedrez|ajedrecistas?|partidas?|jugadas?|juego|jugar|tableros?|piezas?|peon(?:es)?|caballos?|alfil(?:es)?|torres?|damas?|reinas?|rey(?:es)?|jaques?|mates?|tablas|enroques?|enrocar|aperturas?|defensas?|gambitos?|finales?|tacticas?|estrategia|ataques?|atacar|centro|columnas?|diagonal(?:es)?|casillas?|blancas|negras|reloj|elo|torneos?|rival|gan[aoé]\w*|perd\w*)\b');
final _otraCosa = RegExp(r'\b(?:receta|futbol|partido|clima|lluvia|politica|president[ea]|noticias?|correo|pelicula|cancion|musica|dinero|bitcoin|medic[oa]|matematicas|tarea|capital de|hora es|chisme|novi[oa]|cocina|comida)\b');
bool otraCosa(String t) => _otraCosa.hasMatch(t);
bool deAjedrez(String t) => _ajedrez.hasMatch(t) && !_otraCosa.hasMatch(t) || ingles && deAjedrezEnIngles(t);

/// Una frase suelta durante la partida, como «uf, ahí viene». Las preguntas sobre otras cosas no lo son.
bool comentario(String t) => !_otraCosa.hasMatch(t) && (deAjedrez(t) || !RegExp(r'^(?:que|quien|cual|cuando|donde|cuant[oa]s?|como|por que|para que|dame|dime|haz|hazme|escrib\w*|cuentame|hablame)\b').hasMatch(t));

/// Cómo va la partida para la persona. [p], su probabilidad de ganar, de 0 a 100.
enum Marcha {
  gana, mejor, algoMejor, igual, algoPeor, peor, pierde;

  static Marcha de(double p) => switch (p) {
    >= 90 => gana,
    >= 70 => mejor,
    > 57 => algoMejor,
    >= 43 => igual,
    > 30 => algoPeor,
    > 10 => peor,
    _ => pierde,
  };
}

/// Frases de Nieve. Cada tema tiene varias y se turnan, para no repetirse.
class Charla {
  final _usadas = <String, int>{};
  String _una(String clave, List<String> l) => tr(l[(_usadas.update(clave, (n) => n + 1, ifAbsent: () => 0)) % l.length]);

  String marcha(Marcha m) => switch (m) {
    Marcha.gana => _una('gana', const ['Va ganando usted, y con claridad.', 'Esta la tiene casi ganada. Todavía tiene que rematarla.', 'Me tiene contra las cuerdas.']),
    Marcha.mejor => _una('mejor', const ['Está mejor usted. Yo no estoy nada cómoda.', 'La ventaja es suya. Ahora toca cuidarla.']),
    Marcha.algoMejor => _una('algoMejor', const ['Está un poquito mejor usted, pero queda mucha partida.', 'Le doy una ventaja pequeña. Aún puedo darle guerra.']),
    Marcha.igual => _una('igual', const ['Está muy igualada. Cualquiera de los dos puede ganar.', 'Vamos parejos. Me está gustando esta partida.']),
    Marcha.algoPeor => _una('algoPeor', const ['Estoy un poquito mejor yo, pero no es nada decisivo.', 'Le llevo una ventaja pequeña. Tiene partida de sobra.']),
    Marcha.peor => _una('peor', const ['Estoy mejor yo. Busque complicar las cosas.', 'Ahora mismo la ventaja es mía, pero no se rinda.']),
    Marcha.pierde => _una('pierde', const ['Voy ganando yo, y con claridad. Aun así, puedo equivocarme.', 'La tengo casi ganada. Haga que me cueste.']),
  };

  /// Contesta a «creo que voy ganando» con lo que dice el motor.
  String acuerdo(Tema cree, Marcha m) {
    final suya = m.index < Marcha.igual.index, mia = m.index > Marcha.igual.index;
    final acierta = switch (cree) {
      Tema.creeGanar => suya,
      Tema.creePerder => mia,
      _ => m == Marcha.igual,
    };
    final antes = acierta
        ? _una('si', const ['Sí, tiene razón.', 'Yo también lo veo así.', 'Buen ojo.'])
        : cree == Tema.creePerder
        ? _una('noPierde', const ['¡Qué va! No lo vea tan negro.', 'Yo no diría eso.'])
        : _una('no', const ['Mmm, yo no lo veo así.', 'Yo no me confiaría.']);
    return '$antes ${marcha(m)}';
  }

  /// Decisión sobre las tablas y lo que dice. [aFavor], la probabilidad de ganar de Nieve.
  (bool, String) tablas(double aFavor, int jugadas) {
    if (jugadas < Juego.minimoTablas) return (false, _una('pronto', const ['¿Tablas ya? Si acabamos de empezar. Juguemos un poco más.', 'Todavía es pronto para tablas. Sigamos.']));
    return switch (aFavor) {
      > 70 => (false, tr('Estoy ganando, así que no le voy a dar las tablas.')),
      > 53 => (false, tr('Estoy un poco mejor. Prefiero seguir jugando.')),
      >= 47 => (true, tr('Estamos casi iguales. Acepto las tablas. ¡Buena partida!')),
      _ => (true, tr('Estoy peor, así que me vienen muy bien. Acepto las tablas.')),
    };
  }

  /// Opinión sobre la última jugada de la persona. [pierde], en puntos de probabilidad.
  String jugada(String san, double pierde, String mejor) => switch (pierde) {
    < 2 => _una('buena', const ['Me gusta {0}. Es de lo mejor que había.', 'Sí, {0} es muy buena. Me ha puesto a pensar.']).replaceAll('{0}', san),
    < 5 => trf('{0} está bien. Es una jugada sana.', [san]),
    < 10 => trf('{0} se puede jugar, aunque a mí me gustaba más {1}.', [san, mejor]),
    < 20 => trf('{0} no me convence del todo. Con {1} estaba mejor.', [san, mejor]),
    _ => trf('Siendo sincera, {0} le ha costado cara. Mejor era {1}. A todos nos pasa.', [san, mejor]),
  };

  /// Temas que no necesitan mirar la posición.
  String sobre(Tema t) => switch (t) {
    Tema.elogio => _una('elogio', const ['¡Gracias! Usted tampoco me lo pone fácil.', 'Gracias. Se me da bien vigilar casillas: soy una gata.']),
    Tema.tristeza => _una('tristeza', const ['Siento que esté así. Aquí me quedo un rato con usted. Si le apetece, jugamos algo tranquilo, sin reloj ni notas; y si le pesa mucho, hable con alguien de confianza.', 'Vaya, lo siento. No hace falta rendir hoy. Podemos mover unas piezas despacio, o dejarlo para otro día. Contárselo a alguien cercano también ayuda.']),
    Tema.nervios => _una('nervios', const ['Respire. Antes de mover, mire solo tres cosas: jaques, capturas y amenazas.', 'Es normal. Aquí nadie le juzga: tómese su tiempo.']),
    Tema.cansancio => _una('cansancio', const ['Entonces no hace falta seguir. La partida se guarda y la acabamos otro día.', 'Descanse si lo necesita. Con sueño se escapan las piezas.']),
    Tema.dificil => _una('dificil', const ['Vamos por partes. ¿Hay algún jaque? ¿Alguna captura? ¿Qué amenaza el rival?', 'Cuando no sé qué hacer, busco mi pieza peor colocada y la mejoro.']),
    Tema.animo => _una('animo', const ['Muy bien, con ganas de ajedrez. ¿Y usted?', 'De maravilla. He estado mirando el tablero desde la ventana.']),
    Tema.favorita => _una('favorita', const ['El caballo: salta por encima de todos, como yo.', 'Me gustan los finales de peones. Parecen sencillos y no lo son.']),
    Tema.broma => _una('broma', const ['¿Por qué el alfil nunca se pierde? Porque siempre va por su diagonal.', 'Me comí un peón y no me quitó el hambre.', 'El rey es el único que corre de casilla en casilla y nunca llega tarde.']),
    Tema.risa => _una('risa', const ['Me alegra hacerle reír. ¿Seguimos?', 'Así da gusto jugar.']),
    Tema.asentir => _una('asentir', const ['Aquí sigo.', 'Muy bien.', 'Cuando quiera.']),
    Tema.error => _una('error', const ['A todos nos pasa. Lo importante es la jugada siguiente.', 'Tranquilidad: una jugada mala no pierde la partida, la segunda seguida sí.']),
    _ => _una('otro', const ['Cuénteme más.', 'Le escucho.']),
  };

  static const limite = 'De eso no sé: lo mío es el ajedrez. Pregúnteme por la partida, por una táctica o por lo que quiera del tablero.';
}

/// Preguntas generales de ajedrez con una respuesta revisada.
const _saberes = <(String, String)>[
  (r'\bpeon(?:es)?\b.*\b(?:llega al final|llega al otro lado|ultima fila)\b', 'Cuando un peón llega a la última fila se cambia en esa misma jugada por dama, torre, alfil o caballo, a elegir. Se llama coronar.'),
  (r'\bpeon(?:es)?\b.*\b(?:atras|retroced\w*)\b', 'El peón avanza solo hacia delante: nunca retrocede.'),
  (r'\bcomo (?:se )?(?:come|comen|captura|capturan)\b(?! (?:al paso|el peon))(?: (?:una |las |la )?piezas?)?\W*$', 'Para capturar, lleve su pieza a la casilla de la pieza rival y retírela del tablero. El peón es el único que captura distinto: en diagonal, una casilla hacia delante.'),
  (r'\bquien (?:empieza|mueve primero|sale primero)\b|\bcomo se (?:pone|arma|coloca)n? (?:el tablero|las piezas)\b', 'Empiezan las blancas. Ponga el tablero con una casilla clara a la derecha de cada jugador. En la primera fila: torres en las esquinas, luego caballos y alfiles, la dama en la casilla de su color y el rey en la otra. Delante van los ocho peones.'),
  (r'\btoco una pieza\b|\bpieza tocada\b', 'Si toca a propósito una pieza suya que puede moverse, tiene que moverla; si toca una del rival que puede capturar, tiene que capturarla. Si solo quiere acomodarla, avise antes diciendo «compongo». Un roce sin querer no obliga.'),
  (r'\b(?:posicion|la) de philidor\b', 'La posición de Philidor enseña a hacer tablas con rey y torre contra rey, torre y peón. El que defiende pone su rey delante del peón y su torre en la tercera fila propia. Cuando el peón avanza a esa fila, lleva la torre al otro extremo y da jaques desde atrás.'),
  (r'\bme aburro\b|\b(?:estoy|ando) aburrid[oa]\b', 'Probemos algo distinto: en Entrenar tiene la sesión mezclada, corta y variada. O dígame «vamos a jugar».'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?peon(?:es)?$', 'El peón avanza una casilla hacia delante; en su primera jugada puede avanzar dos. Captura en diagonal, una casilla hacia delante, y nunca retrocede. Al llegar a la última fila se convierte en dama, torre, alfil o caballo.'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?caballos?$', 'El caballo se mueve en forma de L: dos casillas en una dirección y una hacia el lado. Es la única pieza que puede saltar por encima de otras.'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?(?:alfil|alfiles)$', 'El alfil se mueve en diagonal, todas las casillas libres que quiera. Siempre se queda en casillas del mismo color.'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?torres?$', 'La torre se mueve en línea recta, por filas y columnas, todas las casillas libres que quiera.'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?(?:dama|damas|reina|reinas)$', 'La dama se mueve en línea recta y en diagonal, todas las casillas libres que quiera. Es la pieza más fuerte.'),
  (r'\b(?:como (?:se )?(?:mueven?|camina|avanzan?)|como (?:puede|puedo) mover|que hacen?) (?:el |la |los |las |un |una |mi )?rey(?:es)?$', 'El rey se mueve una casilla en cualquier dirección, sin entrar en una casilla atacada. Una vez por partida puede enrocar con una torre.'),
  (r'\bcomo gano\W*$|\bcomo se (?:gana|puede ganar)\b(?:.*\bpartida\b|.*\bajedrez\b|$)', 'Se gana dando jaque mate: el rey contrario está atacado y no tiene forma de salvarse. También gana usted si el rival se rinde o se le acaba el tiempo.'),
  (r'\bcuantas casillas\b.*\btablero\b|\bcuantas casillas (?:hay|tiene el ajedrez)\b', 'El tablero tiene 64 casillas, en 8 filas y 8 columnas. La casilla de la esquina derecha, delante de cada jugador, es blanca.'),
  (r'\btriple repeticion\b|\b(?:tablas|empate) por repeticion\b|\bcuantas veces\b.*\brepet', 'Si la misma posición aparece tres veces, con el mismo jugador al turno y las mismas opciones, se pueden pedir tablas.'),
  (r'\brey y torre contra rey\b|\bmate con (?:la )?torre\b|\bmate de (?:la )?torre\b', 'Sí se gana. La torre corta al rey contrario, su rey se acerca, y entre los dos lo llevan a la orilla del tablero para dar mate. Lo practica en el volumen I, capítulo 7.'),
  (r'\bque (?:juego|hago|respondo|contesto)\b.*\b(?:con|contra|ante) (?:1 ?)?e4\b', 'Contra 1.e4 las respuestas más usadas son …e5, …c5 (siciliana), …e6 (francesa) y …c6 (Caro-Kann). Para empezar, …e5 enseña bien los principios: centro, piezas y enroque.'),
  (r'\bquien (?:fue|es) capablanca\b', 'José Raúl Capablanca, de Cuba, fue campeón del mundo de 1921 a 1927. Se le admira por la claridad de su juego y sus finales.'),
  (r'\bquien (?:fue|es) (?:bobby )?fischer\b', 'Bobby Fischer, de Estados Unidos, fue campeón del mundo desde 1972 hasta 1975.'),
  (r'\bquien (?:fue|es) (?:magnus )?carlsen\b', 'Magnus Carlsen, de Noruega, fue campeón del mundo de 2013 a 2023. Dejó el título por decisión propia.'),
  (r'\bno entiendo nada\b|\bquiero aprender\W*$|\bensename a jugar\b|\bpara empezar\b.*\brecomiend|\brecomiend\w* para empezar\b|\bno se (?:como )?(?:jugar|juega)\b|\bpor donde (?:empiezo|comienzo|empezar)\b|\b(?:soy )?(?:principiante|nuev[oa] en (?:esto|el ajedrez))\b|\bnunca (?:he )?jugado\b|\bcomo (?:empiezo\b|se juega(?: (?:al|el) ajedrez)?$)|\b(?:ensename|enseñame) a jugar\b', 'Empecemos paso a paso: en Entrenar abra El Camino y haga la primera parada. Cuando quiera leer con calma, el capítulo 2 del volumen I, «Piezas y movimientos», explica cada pieza. No hace falta correr.'),
  (r'\bpeones? doblad|\bdoblar (?:los )?peones|\bdoblar un peon', 'Dos peones doblados no se defienden entre sí, y el de atrás queda frenado por el de delante. A cambio, abren una columna para la torre. Por eso a veces compensa.'),
  (r'\bpeon(?:es)? aislad', 'Un peón aislado no tiene otro peón al lado que lo defienda, así que lo tienen que cuidar las piezas. A cambio, suele dar espacio y columnas abiertas a sus lados.'),
  (r'\benroc\w* largo|\benroque largo', 'El enroque largo pone la torre en el centro enseguida, pero el rey queda un poco más expuesto. Suele ir bien cuando quiere atacar por el otro lado y el flanco de su rey está firme.'),
  (r'\bcuando (?:conviene|debo|es bueno|hay que)\b.*\benroc|\bdebo enrocar|\bconviene enrocar|\bpor que\b.*\benroc', 'Casi siempre conviene enrocar pronto, sobre todo si el centro puede abrirse. El rey queda a salvo y la torre entra en juego.'),
  (r'\bcomo (?:puedo )?(?:mejor\w*|aprend\w*|subir|progres\w*)|\bsubir (?:de nivel|mi elo|elo)', 'Lo que más ayuda es la constancia: algo de táctica cada día, jugar partidas con tiempo para pensar y repasar sus errores. Su semana de entrenamiento está hecha para eso.'),
  (r'\bque apertura\b.*\b(?:recom|jueg|empez|estudi|aconsej|gusta)|\bmejor apertura\b', 'No hay una mejor apertura para todos. Para empezar, la italiana con blancas enseña mucho: sale el caballo, sale el alfil y se enroca pronto. ¿Quiere verla?'),
  (r'\b(?:alfil|caballo) o (?:el )?(?:alfil|caballo)|\bmejor (?:el )?(?:alfil|caballo)\b|\bvale mas\b.*\b(?:alfil|caballo)', 'Depende de los peones. Con la posición abierta suele mandar el alfil; con ella cerrada, el caballo.'),
  (r'\bcuanto vale|\bvalor de (?:las piezas|la|el)', 'Como orientación: peón 1, caballo 3, alfil 3, torre 5 y dama 9. El rey no tiene precio.'),
  (r'\bpor que\b.*\bcentro\b|\bimporta\w*\b.*\bcentro\b|\bcontrolar el centro', 'Desde el centro, las piezas llegan antes a cualquier lado. Un caballo en el centro ataca ocho casillas; en una esquina, solo dos.'),
  (r'\bcuando\b.*\bcambi\w+ (?:las )?(?:piezas|damas)|\bconviene cambiar', 'Si tiene más material, cambiar piezas suele acercarle a un final ganado. Si está peor, mejor conservarlas para complicar.'),
  (r'\b(?:apuro|falta|quedo sin|poco) (?:de )?tiempo\b|\badministrar el (?:tiempo|reloj)', 'Gaste el tiempo en los momentos difíciles y juegue más rápido lo que ya conoce. Con poco reloj, busque jugadas seguras y evite dejar piezas sueltas.'),
  (r'\bcuantas (?:partidas|jugadas) (?:hay|existen|posibles)', 'Tantas que nadie las ha contado con exactitud. Ya en la primera jugada las blancas tienen veinte opciones, y las negras otras veinte.'),
  (r'\bel ajedrez es (?:dificil|un deporte|aburrido)|\bes (?:dificil|bueno) el ajedrez', 'Las reglas se aprenden en una tarde y jugar bien lleva años. Eso es lo que lo hace divertido.'),
];

/// Nulo si no hay una respuesta preparada.
String? saberDe(String t) {
  if (ingles) {
    if (saberEnIngles(llanoIngles(t)) case final s?) return tr(s);
  }
  for (final (r, texto) in _saberes) {
    if (RegExp(r).hasMatch(simplificar(t))) return tr(texto);
  }
  return null;
}

/// La respuesta preparada que empieza así.
String saberQueEmpieza(String principio) => _saberes.firstWhere((x) => x.$2.startsWith(principio)).$2;
