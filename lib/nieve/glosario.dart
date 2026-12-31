/// Definiciones revisadas. Nieve las muestra tal cual: no las redacta un modelo.
class Termino {
  const Termino(this.nombre, this.claves, this.texto, {this.pagina});
  final String nombre;

  /// Formas de nombrarlo, en minúsculas y sin tildes.
  final List<String> claves;
  final String texto;

  /// Página de la edición piloto donde se explica.
  final int? pagina;
}

const glosario = [
  Termino('Mate del pasillo', ['mate del pasillo', 'mate de pasillo', 'pasillo'], 'Es el mate que da una torre o una dama en la última fila cuando los propios peones del rey le impiden escapar hacia delante. Para que funcione, nadie debe poder capturar a la atacante ni interponerse.', pagina: 3),
  Termino('Mate de la escalera', ['mate de la escalera', 'escalera'], 'Dos torres, o dama y torre, empujan al rey hacia la banda fila a fila. Una domina la fila contigua y la otra da jaque en la fila del rey. El rey propio no hace falta.', pagina: 2),
  Termino('Mate de Anastasia', ['mate de anastasia', 'anastasia'], 'El caballo cierra dos casillas a distancia, un peón del propio rey cierra la tercera y la torre da mate por la columna de la banda.', pagina: 5),
  Termino('Mate árabe', ['mate arabe', 'arabe'], 'Una torre da mate junto al rey arrinconado. El caballo protege a la torre y, a la vez, le quita al rey la otra salida.', pagina: 6),
  Termino('Mate de Boden', ['mate de boden', 'boden'], 'Dos alfiles se cruzan sobre el rey desde diagonales distintas, y las propias piezas del rey tapan las demás casillas.', pagina: 8),
  Termino('Mate de Morphy', ['mate de morphy', 'morphy'], 'Un alfil da mate por la diagonal al rey arrinconado, mientras una torre le quita la columna vecina.', pagina: 11),
  Termino('Red de mate', ['red de mate', 'redes de mate'], 'Es una posición en la que el rey ya casi no tiene casillas. La jugada clave no siempre es un jaque: a menudo basta con quitar la última salida.', pagina: 13),
  Termino('Mate de la coz', ['mate de la coz', 'mate ahogado', 'coz'], 'El caballo da mate a un rey rodeado por completo por sus propias piezas. En inglés se llama «smothered mate».'),
  Termino('Jaque mate', ['jaque mate', 'mate'], 'El rey está en jaque y no hay ninguna jugada legal que lo evite: ni moverlo, ni capturar a la pieza que lo ataca, ni interponer otra. La partida termina y gana quien da el mate.'),
  Termino('Ahogado', ['ahogado', 'rey ahogado'], 'Quien tiene el turno no está en jaque, pero no puede hacer ninguna jugada legal. La partida termina en tablas.'),
  Termino('Jaque doble', ['jaque doble'], 'Dos piezas dan jaque a la vez. No se puede capturar a las dos ni tapar los dos jaques en una jugada, así que el rey está obligado a moverse.'),
  Termino('Jaque a la descubierta', ['jaque a la descubierta', 'jaque descubierto', 'descubierta'], 'Una pieza se aparta y deja paso al jaque de otra que estaba detrás. La pieza que se mueve puede aprovechar para atacar otra cosa.'),
  Termino('Jaque', ['jaque'], 'El rey está atacado. Hay que responder en esa misma jugada: moviendo el rey, capturando a la pieza que ataca o interponiendo otra.'),
  Termino('Clavada', ['clavada', 'clavada absoluta', 'clavada relativa', 'clavar', 'clava'], 'Una pieza no puede o no debe moverse porque dejaría al descubierto otra más valiosa que está detrás. Si detrás está el rey, la clavada es absoluta y las reglas prohíben salir de la línea. Si es otra pieza, es relativa: moverse es legal, pero cuesta material.'),
  Termino('Enfilada', ['enfilada', 'rayos x'], 'Una dama, torre o alfil ataca a una pieza valiosa que, al apartarse, deja a tiro otra que está detrás. Es como una clavada al revés: delante está la más valiosa.'),
  Termino('Horquilla', ['horquilla', 'ataque doble', 'doble ataque', 'tenedor'], 'Una sola pieza ataca dos o más objetivos a la vez. El rival normalmente solo puede salvar uno.'),
  Termino('Desviación', ['desviacion', 'desviar'], 'Se obliga a una pieza defensora a abandonar la casilla, fila o diagonal que protege.', pagina: 3),
  Termino('Sobrecarga', ['sobrecarga', 'sobrecargar', 'pieza sobrecargada'], 'Una misma pieza defiende dos cosas a la vez. Si se la obliga a ocuparse de una, falla en la otra.', pagina: 4),
  Termino('Sacrificio', ['sacrificio', 'sacrificar'], 'Entregar material a propósito para conseguir algo más valioso, como un ataque, un mate o una ventaja de posición.'),
  Termino('Enroque', ['enroque', 'enrocar', 'enroca', 'enrocan', 'enrocarme', 'enrocarse'], 'El rey avanza dos casillas hacia una torre y la torre pasa al otro lado. Solo se puede si ninguno de los dos se ha movido, no hay piezas entre ellos, el rey no está en jaque, y no pasa por una casilla atacada ni termina en una. La torre sí puede estar atacada.'),
  Termino('Captura al paso', ['captura al paso', 'al paso', 'comer al paso', 'en passant'], 'Si un peón avanza dos casillas y queda junto a un peón rival, este puede capturarlo como si hubiera avanzado una sola. Solo vale en la jugada inmediatamente siguiente.'),
  Termino('Coronación', ['coronacion', 'coronar', 'promocion', 'corona'], 'Cuando un peón llega a la última fila se cambia en esa misma jugada por dama, torre, alfil o caballo, a elección de quien lo mueve.'),
  Termino('Tablas', ['tablas', 'empate'], 'La partida termina sin ganador. Ocurre por ahogado, por falta de piezas para dar mate, por acuerdo, por triple repetición de la posición o por la regla de las cincuenta jugadas.'),
  Termino('Oposición', ['oposicion'], 'Los dos reyes están frente a frente con un número impar de casillas entre ellos. Tiene la oposición quien no está obligado a mover, y el otro rey debe ceder el paso.'),
  Termino('Peón pasado', ['peon pasado', 'peones pasados'], 'Es un peón que ya no tiene peones rivales delante, ni en su columna ni en las dos vecinas, que puedan frenarlo.'),
  Termino('Caballo', ['caballo'], 'Se mueve en forma de L: dos casillas en línea recta y una hacia un lado. Puede saltar por encima de otras piezas y siempre cambia de color de casilla.'),
  Termino('Alfil', ['alfil'], 'Se mueve en diagonal cuantas casillas quiera, sin saltar piezas. Nunca cambia de color de casilla.'),
  Termino('Torre', ['torre'], 'Se mueve en línea recta por filas y columnas, cuantas casillas quiera, sin saltar piezas. También participa en el enroque.'),
  Termino('Dama', ['dama', 'reina'], 'Se mueve en línea recta o en diagonal, cuantas casillas quiera, sin saltar piezas.'),
  Termino('Rey', ['rey'], 'Se mueve una casilla en cualquier dirección, nunca a una casilla atacada. También puede enrocar.'),
  Termino('Peón', ['peon'], 'Avanza una casilla, o dos si está en su casilla inicial. Captura en diagonal, una casilla hacia delante. Al llegar a la última fila corona.'),
  Termino('Apertura', ['apertura', 'aperturas'], 'Son las primeras jugadas de la partida. En ellas se sacan los caballos y alfiles, se pelea por el centro y se enroca para proteger al rey.'),
  Termino('Medio juego', ['medio juego', 'mediojuego'], 'Es la parte que sigue a la apertura, con las piezas ya fuera. Es cuando se hacen planes, se ataca y se busca ganar material.'),
  Termino('Desarrollo', ['desarrollo', 'desarrollar'], 'Es sacar las piezas de su casilla inicial a lugares donde ayuden, sobre todo caballos y alfiles, al empezar la partida.'),
  Termino('Gambito', ['gambito', 'gambitos'], 'Es una apertura en la que se entrega un peón, o a veces una pieza, para sacar las piezas antes o ganar el centro.'),
  Termino('Notación', ['notacion', 'algebraica'], 'Cada jugada se escribe con la letra de la pieza y la casilla de llegada: R rey, D dama, T torre, A alfil y C caballo. El peón no lleva letra. La x indica captura, + jaque, # mate y 0-0 enroque corto.', pagina: 1),
  Termino('Stockfish', ['stockfish', 'motor'], 'Es el programa que calcula las jugadas en esta app. Da una cifra en puntos: con +1,00 las blancas están mejor más o menos en un peón. El signo − favorece a las negras.'),
];
