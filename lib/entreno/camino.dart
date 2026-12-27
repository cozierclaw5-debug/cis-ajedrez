import '../idioma/idioma.dart';
import '../datos/base.dart';
import '../datos/repositorio.dart';
import 'libro.dart';

/// Una casilla del Camino: explicación del libro, ejercicios de sus bloques y reto final.
class Parada {
  const Parada(this.capitulo, this.orden, this._titulo, this.secciones, this.bloques);

  /// «V1-C01».
  final String capitulo;
  final int orden;
  final String _titulo;
  String get titulo => tr(_titulo);

  /// Secciones del índice que la explican.
  final List<String> secciones;

  /// Bloques de ejercicios, por su número en el capítulo.
  final List<int> bloques;
  String get id => 'camino/$capitulo-$orden';
  int get volumen => int.parse(capitulo[1]);
}

const _c1 = 'V1-C01', _c2 = 'V1-C02', _c3 = 'V1-C03', _c4 = 'V1-C04', _c5 = 'V1-C05', _c6 = 'V1-C06', _c7 = 'V1-C07', _c8 = 'V1-C08', _c9 = 'V1-C09', _c10 = 'V1-C10', _c11 = 'V1-C11', _c12 = 'V1-C12', _c13 = 'V1-C13', _c14 = 'V1-C14', _c15 = 'V2-C15', _c16 = 'V2-C16', _c17 = 'V2-C17', _c18 = 'V2-C18', _c19 = 'V2-C19', _c20 = 'V2-C20', _c21 = 'V2-C21', _c22 = 'V2-C22', _c23 = 'V2-C23', _c24 = 'V2-C24', _c25 = 'V2-C25', _c26 = 'V3-C26', _c27 = 'V3-C27', _c28 = 'V3-C28', _c29 = 'V3-C29', _c30 = 'V3-C30', _c31 = 'V3-C31', _c32 = 'V3-C32', _c33 = 'V3-C33', _c34 = 'V3-C34', _c35 = 'V3-C35', _c36 = 'V4-C36', _c37 = 'V4-C37', _c38 = 'V4-C38', _c39 = 'V4-C39', _c40 = 'V4-C40', _c41 = 'V4-C41', _c42 = 'V4-C42', _c43 = 'V4-C43', _c44 = 'V4-C44', _c45 = 'V4-C45', _c46 = 'V4-C46', _c47 = 'V4-C47', _c48 = 'V4-C48', _c49 = 'V4-C49';

/// Todo el recorrido, de los cuatro volúmenes.
const camino = [
  Parada(_c1, 1, 'El tablero y sus casillas', ['El tablero', 'Las coordenadas'], [1, 2]),
  Parada(_c1, 2, 'Las piezas en su sitio', ['Qué es el ajedrez', 'Las piezas y su colocación'], [3]),
  Parada(_c1, 3, 'El objetivo: jaque y mate', ['Tres piezas para empezar', 'El objetivo: jaque y mate'], [5, 7]),
  Parada(_c1, 4, 'Ganar, perder y empatar', ['Cómo transcurre la partida', 'Ganar y perder', 'Las tablas'], [9, 10]),
  Parada(_c1, 5, 'Jaque, mate o ahogado', ['Jaque, mate o ahogado'], [4, 6, 8]),
  Parada(_c2, 1, 'Torre, alfil y dama', ['Reglas comunes', 'Torre, alfil y dama'], [1, 2]),
  Parada(_c2, 2, 'El caballo', ['El caballo'], [5, 6]),
  Parada(_c2, 3, 'El peón y la coronación', ['El peón', 'La coronación'], [8, 4]),
  Parada(_c2, 4, 'La captura al paso', ['La captura al paso'], [7]),
  Parada(_c2, 5, 'El rey y el enroque', ['El rey', 'El enroque'], [3, 9]),
  Parada(_c2, 6, 'El valor de las piezas', ['Cuánto vale cada pieza', 'Cómo se escriben las jugadas'], [10, 11]),
  Parada(_c3, 1, 'Responder a un jaque', ['Responder a un jaque', 'Jaque a la descubierta y jaque doble'], [2]),
  Parada(_c3, 2, 'El mate con todas las piezas', ['El mate con todas las piezas'], [3, 5]),
  Parada(_c3, 3, 'El ahogado', ['El ahogado'], [1, 6]),
  Parada(_c3, 4, 'Las otras tablas', ['La repetición', 'Las 50 y las 75 jugadas', 'Material insuficiente'], [9, 10]),
  Parada(_c3, 5, 'Posiciones ilegales', ['Posiciones ilegales'], [4]),
  Parada(_c3, 6, 'La notación completa', ['La notación completa'], [7, 8]),
  Parada(_c3, 7, 'Pieza tocada y reloj', ['Pieza tocada, pieza jugada', 'El reloj'], [11, 12]),
  Parada(_c4, 1, 'Las tres tareas del comienzo', ['Las tres tareas del comienzo', 'Un comienzo explicado'], [5, 8]),
  Parada(_c4, 2, 'Las amenazas', ['Las amenazas', 'Un método para cada jugada'], [3]),
  Parada(_c4, 3, 'Contar atacantes y defensores', ['Contar atacantes y defensores', 'Errores elementales'], [2]),
  Parada(_c4, 4, 'Proteger al rey', ['La protección del rey', 'El mate del pastor', 'Mates aún más rápidos'], [1, 4]),
  Parada(_c4, 5, 'Castigar un error', ['Cuando la clavada engaña', 'La partida de la Ópera'], [6, 7]),
  Parada(_c5, 1, 'Contar el desarrollo', ['Los cinco criterios', 'Contar el desarrollo'], [2, 6]),
  Parada(_c5, 2, 'Las clases de centro', ['Las cuatro clases de centro', 'El centro móvil', 'El centro en tensión'], [1]),
  Parada(_c5, 3, 'El plan según el centro', ['El centro abierto', 'El centro cerrado', 'Dónde enrocar'], [4]),
  Parada(_c5, 4, 'Castigar un descuido', ['Ganar y perder tiempos', 'El espacio'], [3]),
  Parada(_c5, 5, 'Cuándo romper las reglas', ['Cuándo es correcto un gambito', 'Cuándo romper las reglas'], [5]),
  Parada(_c5, 6, 'El final de la apertura', ['El final de la apertura', 'Una apertura leída'], [7]),
  Parada(_c6, 1, 'Un plan sencillo', ['Qué mirar al salir de la apertura', 'Un plan sencillo'], [5, 8]),
  Parada(_c6, 2, 'Mejorar las piezas', ['Mejorar la peor pieza', 'Puestos avanzados'], [2]),
  Parada(_c6, 3, 'Los peones débiles', ['Peones débiles'], [1]),
  Parada(_c6, 4, 'Alfiles y cambios', ['El alfil bueno y el malo', 'Cuándo cambiar piezas'], [3, 6]),
  Parada(_c6, 5, 'Atacar donde se es más fuerte', ['Columnas abiertas y torres', 'Mantener o resolver la tensión', 'Atacar donde se es más fuerte'], [4]),
  Parada(_c6, 6, 'Cuando no hay un plan', ['Cuando no se encuentra un plan'], [7]),
  Parada(_c7, 1, 'Dar mate con poco', ['El mate con dos torres', 'El mate con la dama', 'El mate con la torre'], [1, 2]),
  Parada(_c7, 2, 'El cuadrado del peón', ['El peón pasado y su cuadrado'], [5]),
  Parada(_c7, 3, 'La oposición', ['El rey activo', 'La oposición'], [4]),
  Parada(_c7, 4, 'Las casillas clave', ['Las casillas clave', 'Rey y peón: un ejemplo completo'], [3]),
  Parada(_c7, 5, 'Tablas que conviene conocer', ['Tablas que conviene conocer'], [6, 7]),
  Parada(_c7, 6, 'Convertir la ventaja', ['La torre y el peón pasado', 'Convertir la ventaja'], [8, 9]),
  Parada(_c8, 1, 'Contar antes de simplificar', ['Contar antes de simplificar', 'Simplificar a un final ganado', 'Los cambios que estropean'], [1]),
  Parada(_c8, 2, 'Cambiar la pieza que defiende', ['Cambiar la pieza que defiende'], [2]),
  Parada(_c8, 3, 'Entregar para ganar', ['La calidad por un peón pasado'], [3]),
  Parada(_c8, 4, 'Damas fuera o salvarse', ['Cuándo cambiar las damas', 'Cambios con desventaja'], [4, 5]),
  Parada(_c8, 5, 'Entrar en el final', ['Evaluar el final antes de entrar'], [6]),
  Parada(_c8, 6, 'Transformar una ventaja', ['De la apertura al medio juego', 'Cambios con ventaja', 'Transformar una ventaja'], [7, 8, 9]),
  Parada(_c9, 1, 'Las cinco familias', ['Las cinco familias', 'El árbol de las primeras jugadas'], [5]),
  Parada(_c9, 2, 'La jugada que da el nombre', ['Aperturas abiertas', 'Aperturas semiabiertas', 'Aperturas cerradas'], [3]),
  Parada(_c9, 3, 'De las jugadas al nombre', ['Semicerradas y defensas indias', 'Aperturas de flanco', 'De dónde vienen los nombres'], [4]),
  Parada(_c9, 4, 'El sistema ECO', ['El sistema ECO'], [6]),
  Parada(_c9, 5, 'Las transposiciones', ['Transposiciones', 'Transposiciones útiles y falsas'], [7, 8]),
  Parada(_c9, 6, 'Reconocer una apertura', ['Reconocer una apertura por la posición'], [1, 2]),
  Parada(_c9, 7, 'Un primer repertorio', ['Un primer repertorio'], [9]),
  Parada(_c10, 1, 'El método en doce preguntas', ['El método en doce preguntas'], [7, 8, 10]),
  Parada(_c10, 2, 'La línea principal', ['3. La línea principal', '10. Transposiciones'], [5, 6]),
  Parada(_c10, 3, 'Los errores frecuentes', ['6. Errores frecuentes'], [1]),
  Parada(_c10, 4, 'Responder a un sacrificio', ['4. Variantes blancas', '5. Respuestas de las negras'], [3, 9]),
  Parada(_c10, 5, 'Los planes', ['7. El plan de las blancas', '8. El plan de las negras', '9. Estructuras de peones'], [2, 4]),
  Parada(_c11, 1, 'La italiana', ['El mapa de las abiertas', 'Italiana y Giuoco Piano', 'Gambito Evans'], [1]),
  Parada(_c11, 2, 'Los dos caballos', ['Defensa de los dos caballos', 'Ataque Fegatello'], [2]),
  Parada(_c11, 3, 'La española', ['Apertura española'], [4]),
  Parada(_c11, 4, 'Escocesa, gambito de rey y vienesa', ['Apertura escocesa', 'Gambito de rey', 'Apertura vienesa'], [5]),
  Parada(_c11, 5, 'Cuatro caballos, Petrov y Philidor', ['Cuatro caballos', 'Petrov y Philidor'], [6, 7]),
  Parada(_c11, 6, 'Elegir su apertura abierta', ['Una partida modelo', 'Qué elegir'], [3, 8]),
  Parada(_c12, 1, 'La siciliana', ['El mapa de las semiabiertas', 'Defensa siciliana'], [1]),
  Parada(_c12, 2, 'Las familias de la siciliana', ['Panorama de la siciliana', 'Najdorf y Dragón', 'Alapin y siciliana cerrada'], [4]),
  Parada(_c12, 3, 'Francesa y Caro-Kann', ['Defensa francesa', 'Defensa Caro-Kann'], [2]),
  Parada(_c12, 4, 'Escandinava, Pirc y moderna', ['Defensa escandinava', 'Defensa Pirc', 'Defensa moderna'], [5]),
  Parada(_c12, 5, 'Alekhine y Nimzowitsch', ['Defensa Alekhine', 'Defensa Nimzowitsch'], [6, 7]),
  Parada(_c12, 6, 'Elegir su defensa contra 1.e4', ['Una partida modelo', 'Qué elegir'], [3, 8]),
  Parada(_c13, 1, 'El gambito de dama', ['El mapa de 1.d4', 'Gambito de dama aceptado', 'Gambito de dama rehusado'], [1]),
  Parada(_c13, 2, 'Tarrasch, eslava y semieslava', ['Defensa Tarrasch', 'Defensa eslava', 'Defensa semieslava'], [2]),
  Parada(_c13, 3, 'India de rey y Grünfeld', ['India de rey', 'Defensa Grünfeld'], [4]),
  Parada(_c13, 4, 'Nimzoindia, india de dama y holandesa', ['Defensa nimzoindia', 'India de dama', 'Defensa holandesa'], [5, 6]),
  Parada(_c13, 5, 'Elegir su defensa contra 1.d4', ['Partida modelo', 'Qué elegir'], [3, 7]),
  Parada(_c14, 1, 'Londres y Colle', ['Sistemas y flancos', 'Sistema Londres', 'Sistema Colle'], [1]),
  Parada(_c14, 2, 'Réti, inglesa y catalana', ['Apertura Réti', 'Apertura inglesa', 'Apertura catalana'], [2]),
  Parada(_c14, 3, 'El ataque indio de rey', ['Ataque indio de rey', 'El ataque, paso a paso'], [4, 6]),
  Parada(_c14, 4, 'Con negras contra los sistemas', ['Apertura Bird', 'Con negras contra los sistemas'], [3, 5]),
  Parada(_c14, 5, 'Su repertorio', ['Repertorios sencillos', 'Guía para elegir'], [7]),
  Parada(_c15, 1, 'Piezas indefensas', ['Fundamentos tácticos', 'Piezas indefensas'], [1, 2]),
  Parada(_c15, 2, 'Contar bien y la horquilla', ['Contar bien', 'Una amenaza y dos', 'La horquilla de caballo'], [3, 4]),
  Parada(_c15, 3, 'Más horquillas', ['Horquillas de peón y de dama', 'Torre, alfil y rey'], [5, 6, 7]),
  Parada(_c15, 4, 'Quitar o sobrecargar al defensor', ['Eliminar al defensor', 'Sobrecarga'], [8, 9]),
  Parada(_c15, 5, 'Interferencia y jugada intermedia', ['Interferencia', 'La jugada intermedia'], [10, 11]),
  Parada(_c15, 6, 'Escanear la posición', ['Escanear la posición'], [12, 13, 14]),
  Parada(_c16, 1, 'La clavada', ['La clavada', 'Aprovechar una clavada', 'Librarse de una clavada'], [1, 2]),
  Parada(_c16, 2, 'La descubierta', ['El ataque a la descubierta', 'Jaque doble y molinillo'], [3, 4]),
  Parada(_c16, 3, 'Enfilada, desviación y atracción', ['Enfilada y rayos X', 'Desviación y atracción'], [5, 6, 7]),
  Parada(_c16, 4, 'Despeje y bloqueo', ['Despeje y bloqueo'], [8, 9]),
  Parada(_c16, 5, 'Los sacrificios', ['Combinaciones', 'Los sacrificios', 'De tema a combinación'], [10, 13]),
  Parada(_c16, 6, 'Un detalle lo cambia todo', ['Un detalle lo cambia todo'], [11, 12]),
  Parada(_c17, 1, 'La escalera', ['Patrones de mate', 'Escalera'], [1]),
  Parada(_c17, 2, 'El pasillo', ['Pasillo'], [2]),
  Parada(_c17, 3, 'El mate de Anastasia', ['Anastasia'], [3]),
  Parada(_c17, 4, 'El mate árabe', ['Árabe'], [4]),
  Parada(_c17, 5, 'El mate de Boden', ['Boden'], [5]),
  Parada(_c17, 6, 'El mate de Morphy', ['Morphy'], [6]),
  Parada(_c17, 7, 'Redes de mate', ['Redes de mate'], [7]),
  Parada(_c17, 8, 'Reconocer el patrón', ['Cuadro de los patrones'], [8, 9]),
  Parada(_c18, 1, 'Jugadas forzadas', ['Cálculo táctico', 'Jugadas forzadas'], [1]),
  Parada(_c18, 2, 'Las candidatas', ['Jugadas candidatas', 'El orden de examen'], [2]),
  Parada(_c18, 3, 'Los recursos del rival', ['Los recursos del rival'], [3]),
  Parada(_c18, 4, 'El árbol de variantes', ['El árbol de variantes', 'Cuándo parar'], [4, 5]),
  Parada(_c18, 5, 'Calcular el mate', ['Jugadas silenciosas', 'Tres ejemplos completos'], [6, 7]),
  Parada(_c18, 6, 'Errores de cálculo', ['Tres errores de cálculo', 'El método, por escrito'], [8, 9, 10]),
  Parada(_c19, 1, 'Quién está mejor', ['Evaluación posicional', 'El procedimiento, en orden'], [1]),
  Parada(_c19, 2, 'El factor que manda', ['Actividad y coordinación', 'Estructura de peones y espacio'], [2]),
  Parada(_c19, 3, 'Material y desequilibrios', ['El material y sus límites', 'Desequilibrios: la calidad', 'Dama, torres y pareja de alfiles'], [3, 5]),
  Parada(_c19, 4, 'El rey y el tiempo', ['La seguridad del rey', 'Desarrollo e iniciativa', 'Ventajas temporales y duraderas'], [4, 6]),
  Parada(_c19, 5, 'De la cifra a la decisión', ['Palabras y números', 'La ficha de evaluación', 'Tres fichas frente al motor'], [7, 8, 9]),
  Parada(_c20, 1, 'El esqueleto de la posición', ['Estructuras de peones', 'El esqueleto de la posición', 'Tres peones débiles, tres casos'], [1]),
  Parada(_c20, 2, 'Reconocer la estructura', ['El peón de dama aislado', 'Los peones colgantes', 'Carlsbad y ataque de minorías', 'Maróczy y erizo'], [2]),
  Parada(_c20, 3, 'El peón decide', ['Pasado protegido y pasado alejado', 'Mayorías', 'Rupturas y casillas que dejan'], [3]),
  Parada(_c20, 4, 'Con qué retomar', ['Cadenas de peones', 'Las sicilianas abiertas'], [4]),
  Parada(_c20, 5, 'Una estructura, un plan', ['Mapa de estructuras', 'Una partida: dos peones frenados'], [5, 6, 7]),
  Parada(_c21, 1, 'Contar guardianes', ['Casillas, columnas y diagonales', 'Contar guardianes'], [1]),
  Parada(_c21, 2, 'Llegar al puesto avanzado', ['Llegar al puesto avanzado', 'El bloqueo'], [2]),
  Parada(_c21, 3, 'Torres en acción', ['Columnas abiertas', 'Columnas semiabiertas', 'La séptima fila'], [3]),
  Parada(_c21, 4, 'Diagonales y guardianes', ['Cambiar al guardián', 'Complejos de color', 'Diagonales y batería'], [4]),
  Parada(_c21, 5, 'El alfil malo y la casilla d5', ['El alfil malo, puesto a prueba', 'Una partida: la casilla d5'], [5, 6, 7]),
  Parada(_c22, 1, 'De la evaluación al plan', ['Planificación', 'De la evaluación al plan', 'Una estructura, tres planes'], [1]),
  Parada(_c22, 2, 'La profilaxis', ['La profilaxis'], [2]),
  Parada(_c22, 3, 'La peor pieza', ['La peor pieza', 'La maniobra'], [3]),
  Parada(_c22, 4, 'Restringir', ['Restringir', 'Una partida: quitar el aire'], [4]),
  Parada(_c22, 5, 'Cambiar de plan', ['Las dos debilidades', 'Planes cortos', 'Cambiar de plan', 'Cuándo esperar'], [5, 6, 7]),
  Parada(_c23, 1, 'Cuándo se puede atacar', ['Ataque al rey', 'Cuándo se puede atacar', 'El rey en el centro', 'La respuesta en el centro'], [6, 7]),
  Parada(_c23, 2, 'El sacrificio en h7', ['El sacrificio en h7', 'Las tres huidas del rey', 'Cuándo falla en h7'], [1]),
  Parada(_c23, 3, 'Otros sacrificios', ['Sacrificios en g7 y h6', 'Sacrificios en e6 y f7'], [2]),
  Parada(_c23, 4, 'Seguir el ataque', ['Enroques opuestos', 'Enroques del mismo lado', 'Peones que abren líneas'], [3]),
  Parada(_c23, 5, 'Rematar el ataque', ['Leer el enroque', 'Una partida: los dos alfiles', 'Dirigir el ataque'], [4, 5]),
  Parada(_c24, 1, 'Detectar la amenaza', ['Defensa', 'Detectar la amenaza'], [1]),
  Parada(_c24, 2, 'La única defensa', ['Economía y jugada única'], [2]),
  Parada(_c24, 3, 'Capturar, cubrir, huir o contraatacar', ['El orden de las respuestas'], [3]),
  Parada(_c24, 4, 'Salvar las tablas', ['Jaque perpetuo y ahogado', 'Fortalezas sencillas'], [4, 6]),
  Parada(_c24, 5, 'Defensa activa o pasiva', ['Defensa activa y defensa pasiva', 'Cambios que alivian', 'Bloquear y devolver'], [5, 7]),
  Parada(_c24, 6, 'Defender una posición peor', ['Defender una posición peor', 'Partida modelo'], [8, 9, 10]),
  Parada(_c25, 1, 'La iniciativa', ['Qué es la iniciativa', 'Medirla en amenazas', 'Mantenerla'], [2]),
  Parada(_c25, 2, 'El contraataque', ['Contraataque e iniciativa', 'De la defensa al ataque'], [1, 4]),
  Parada(_c25, 3, 'El golpe en el centro', ['El contraataque en el centro', 'Pagar por la iniciativa'], [5, 8]),
  Parada(_c25, 4, 'Jaques previos y desesperados', ['Amenazas indirectas', 'Jaques previos y desesperados'], [3, 6]),
  Parada(_c25, 5, 'Repaso del volumen II', ['Resumen del capítulo', 'El volumen II, en dos páginas'], [7, 9, 10]),
  Parada(_c26, 1, 'Encontrar una jugada', ['Tres formas de encontrar una jugada', 'Cuándo calcular', 'Candidatas con disciplina'], [1]),
  Parada(_c26, 2, 'Dónde parar', ['La variante y su final', 'Dónde parar'], [4]),
  Parada(_c26, 3, 'No recupera', ['Lo que halló De Groot', 'Un ejemplo completo'], [3]),
  Parada(_c26, 4, 'Comparar finales de línea', ['Comparar finales de línea'], [2, 7]),
  Parada(_c26, 5, 'Eliminar y contar carreras', ['Calcular por eliminación', 'Contar en una carrera'], [5, 6]),
  Parada(_c26, 6, 'El reloj y el registro', ['El reloj', 'El registro de cálculo'], [8, 9]),
  Parada(_c27, 1, 'El árbol en números', ['El árbol en números', 'Profundidad y amplitud'], [3, 7]),
  Parada(_c27, 2, 'Podar y ordenar', ['Por qué se puede podar', 'El orden de las jugadas'], [6, 10]),
  Parada(_c27, 3, 'Seleccionar, calcular, verificar', ['Seleccionar, calcular, verificar', 'Transposiciones'], [5, 9]),
  Parada(_c27, 4, 'Líneas largas', ['La jugada silenciosa', 'Líneas de cinco a ocho jugadas', 'Cerrar una línea larga'], [4, 11]),
  Parada(_c27, 5, 'Mate en 3 y en 4', ['Qué significa «mate en N»'], [1, 2]),
  Parada(_c27, 6, 'Mates largos con tabla', ['Mates largos con tabla', 'Un estudio: la posición Saavedra'], [8, 12]),
  Parada(_c28, 1, 'El color de cada casilla', ['El tablero mental', 'El color de cada casilla'], [4]),
  Parada(_c28, 2, 'Las diagonales', ['Las diagonales'], [5, 10]),
  Parada(_c28, 3, 'Las rutas del caballo', ['Las rutas del caballo'], [6, 9]),
  Parada(_c28, 4, 'Reconstruir una posición', ['Qué se sabe de la memoria', 'Agrupar las piezas', 'Reconstruir una posición'], [3, 8]),
  Parada(_c28, 5, 'Ver una jugada', ['Ver una jugada'], [7]),
  Parada(_c28, 6, 'Ver más lejos', ['Ver dos y tres jugadas', 'Ver más lejos'], [1]),
  Parada(_c28, 7, 'Su programa', ['Cuatro fallos de la imagen', 'Programa de ocho semanas', 'Cómo medirse'], [2, 11]),
  Parada(_c29, 1, 'Oír y decir casillas', ['Qué es jugar a ciegas', 'Oír y decir casillas'], [2]),
  Parada(_c29, 2, 'Posiciones parciales', ['Posiciones parciales'], [3]),
  Parada(_c29, 3, 'Movimientos mentales', ['Movimientos mentales'], [6]),
  Parada(_c29, 4, 'Reconstruir de memoria', ['Reconstruir de memoria', 'Una partida corta'], [1, 7, 8]),
  Parada(_c29, 5, 'Mates a ciegas', ['Finales con pocas piezas'], [4, 5]),
  Parada(_c29, 6, 'Rey y peón a ciegas', ['Rey y peón a ciegas'], [9, 10]),
  Parada(_c29, 7, 'La partida completa', ['Los récords', 'Esfuerzo y descanso', 'La partida completa'], [12, 11]),
  Parada(_c30, 1, 'El tablero como plano', ['El tablero como plano', 'Desplazamientos y vectores'], [4]),
  Parada(_c30, 2, 'Paridad y restos', ['Paridad y restos', 'El caballo y el tiempo'], [3, 5]),
  Parada(_c30, 3, 'Medir distancias', ['Tres maneras de medir', 'La regla del cuadrado'], [2, 6]),
  Parada(_c30, 4, 'Cuántas casillas', ['Cuántas casillas ataca cada pieza', 'La distancia del caballo'], [1, 7]),
  Parada(_c30, 5, 'Grafos y tableros de bits', ['Grafos', 'Matrices y caminos', 'Números binarios', 'Tableros de bits'], [8, 9]),
  Parada(_c30, 6, 'Contar e información', ['Contar sin enumerar', 'Información y grupos'], [10, 11]),
  Parada(_c30, 7, 'Demostrar', ['El rey sí puede perder un tiempo', 'Simetría', 'El recorrido del caballo'], [12, 13, 14]),
  Parada(_c31, 1, 'Qué es un motor', ['Qué es un motor y qué no es', 'Mirar y calcular'], [1, 2]),
  Parada(_c31, 2, 'Leer la cifra', ['Qué mide un centipeón', 'El signo y la línea de análisis', 'Cifra, probabilidades y mate'], [3, 5]),
  Parada(_c31, 3, 'Leer la salida', ['Profundidad, nodos y tiempo', 'Por qué cambia la mejor jugada'], [4, 11]),
  Parada(_c31, 4, 'Cómo valora', ['Más que material', 'La red que valora'], [6, 9]),
  Parada(_c31, 5, 'La poda con números', ['La poda alfa-beta, con números', 'El efecto horizonte'], [7, 8]),
  Parada(_c31, 6, 'Primero usted, luego el motor', ['Hábitos que se pueden copiar', 'Primero usted, luego el motor', 'Dos maneras de pensar'], [10, 12]),
  Parada(_c32, 1, 'Leer un final de peones', ['Cómo se lee un final de peones'], [1]),
  Parada(_c32, 2, 'La oposición', ['Las tres formas de la oposición', 'Para qué sirve la oposición'], [2, 6]),
  Parada(_c32, 3, 'Las casillas clave', ['Casillas clave según el peón'], [7]),
  Parada(_c32, 4, 'El cuadrado y la idea de Réti', ['El cuadrado y sus excepciones', 'La idea de Réti'], [3, 8]),
  Parada(_c32, 5, 'Rupturas y tiempos', ['Zugzwang y casillas minadas', 'Triangulación', 'Tiempos de reserva', 'Rupturas'], [4]),
  Parada(_c32, 6, 'Carreras de peones', ['Carreras de peones'], [9]),
  Parada(_c32, 7, 'Con más peones', ['Pasado protegido y pasado alejado', 'Peones bloqueados', 'La mayoría en un flanco', 'Errores típicos'], [5, 10, 11]),
  Parada(_c33, 1, 'Qué dicen las tablas', ['Finales de torres', 'Qué dicen las tablas'], [1]),
  Parada(_c33, 2, 'Torre activa y rey cortado', ['Torre activa y rey activo', 'El rey cortado y la defensa frontal'], [6]),
  Parada(_c33, 3, 'El puente de Lucena', ['El puente: la posición de Lucena'], [2, 8]),
  Parada(_c33, 4, 'La defensa de Philidor', ['La tercera fila: la defensa de Philidor', 'Por la espalda y en la última fila', 'La defensa lateral: lado corto y lado largo'], [3]),
  Parada(_c33, 5, 'El peón de torre', ['El peón de torre', 'La posición de Vancura'], [7, 9]),
  Parada(_c33, 6, 'Torre contra peón', ['Torre contra peón'], [4]),
  Parada(_c33, 7, 'Con varios peones', ['Peones en un solo flanco', 'Peones en los dos flancos', 'La séptima fila', 'Errores típicos'], [5, 10]),
  Parada(_c34, 1, 'Alfil o caballo', ['Dos piezas menores muy distintas', 'Pieza y peón contra rey'], [1]),
  Parada(_c34, 2, 'El alfil contra los peones', ['El alfil contra los peones', 'Una pieza y un peón contra otra pieza'], [2]),
  Parada(_c34, 3, 'El caballo contra los peones', ['El caballo contra los peones', 'Caballo contra caballo'], [3]),
  Parada(_c34, 4, 'La dominación', ['La dominación', 'Alfiles del mismo color'], [4, 8]),
  Parada(_c34, 5, 'Qué pieza conviene', ['Alfil contra caballo', 'El alfil malo'], [6]),
  Parada(_c34, 6, 'Alfiles de distinto color', ['Alfiles de distinto color', 'Distinto color: peones separados'], [9, 10]),
  Parada(_c34, 7, 'Mate con dos piezas menores', ['La pareja de alfiles', 'Mate con dos alfiles', 'Mate con alfil y caballo'], [5, 7]),
  Parada(_c35, 1, 'Dama contra peón', ['Dama contra peón en séptima', 'La zona ganadora'], [2]),
  Parada(_c35, 2, 'Ganar o empatar', ['Dama y peón contra dama', 'Finales de damas con más peones'], [1]),
  Parada(_c35, 3, 'Dama contra torre', ['Dama contra torre: la posición clave', 'Dama contra torre: el método'], [3, 7]),
  Parada(_c35, 4, 'Torre contra pieza menor', ['Torre contra alfil', 'Torre contra caballo', 'Dos caballos contra rey'], [4]),
  Parada(_c35, 5, 'Promoción y ahogado', ['Promoción menor', 'El ahogado'], [5]),
  Parada(_c35, 6, 'Fortalezas y tablas', ['Fortalezas contra la dama', 'La muralla cerrada', 'Qué son las tablas de finales'], [6]),
  Parada(_c35, 7, 'La regla de las 50 jugadas', ['La regla de las 50 jugadas', 'El volumen III, en dos páginas'], [8, 9, 10]),
  Parada(_c36, 1, 'Un repertorio que se mantiene', ['Un repertorio que se pueda mantener', 'El mapa del repertorio', 'La ficha de víspera'], [1, 2]),
  Parada(_c36, 2, 'Torneos y ritmos', ['Los tipos de torneo', 'Los ritmos y sus normas', 'Qué llevar y qué preguntar'], [4, 3]),
  Parada(_c36, 3, 'La víspera y el día', ['Estudiar al adversario', 'La víspera', 'El día de la partida', 'Objetivos de proceso'], [5, 6, 7]),
  Parada(_c37, 1, 'El momento crítico', ['Una rutina para cada jugada', 'Reconocer el momento crítico', 'Decidir cuando no está claro'], [1, 2]),
  Parada(_c37, 2, 'El plan del reloj', ['El plan del reloj', 'El apuro de tiempo'], [3, 6]),
  Parada(_c37, 3, 'Normas de la partida', ['Ofrecer y responder tablas', 'Reclamar tablas', 'Anotar la partida', 'Conducta y árbitro'], [4]),
  Parada(_c37, 4, 'Presión y errores', ['La presión', 'Después de un error', 'El cansancio'], [5]),
  Parada(_c38, 1, 'Clasificar los errores', ['Cinco capas', 'Los primeros diez minutos', 'Clasificar los errores'], [3, 1]),
  Parada(_c38, 2, 'Preguntar al motor', ['El análisis propio', 'Preguntar al motor'], [4, 7]),
  Parada(_c38, 3, 'De un error a un ejercicio', ['De un error a un ejercicio', 'El registro de errores', 'Del registro al entrenamiento', 'Victorias, tablas y rápidas'], [5, 2, 6, 8]),
  Parada(_c39, 1, 'Serie A: una idea', ['Qué es reconocer un patrón', 'De ejercicio a patrón'], [1]),
  Parada(_c39, 2, 'Serie B: dos jugadas', ['Sesiones de 10, 20 y 40 minutos', 'Los ciclos'], [2]),
  Parada(_c39, 3, 'Serie C: mate o material', ['Primero precisión, después velocidad'], [3]),
  Parada(_c39, 4, 'Serie D: ¿lo jugaría?', ['Las series de esta obra', 'Tres mezclas preparadas'], [4]),
  Parada(_c39, 5, 'La caja de fallos', ['Repasar espaciado, probarse y mezclar', 'La caja de fallos', 'El registro de táctica'], [8, 5, 6, 7]),
  Parada(_c40, 1, 'Adivinar la jugada', ['Estudiar una partida modelo', 'Adivinar la jugada', 'Una partida para adivinar'], [1]),
  Parada(_c40, 2, 'Un mes, una estructura', ['Un mes, una estructura', 'Jugar posiciones temáticas'], [2]),
  Parada(_c40, 3, 'Comparar con el motor', ['Qué entrena quien entrena estrategia', 'Comparar con el motor', 'Programa de cuatro semanas'], [6, 3, 5, 4]),
  Parada(_c41, 1, 'El cálculo escrito', ['Una sola cadena', 'El cálculo escrito'], [1]),
  Parada(_c41, 2, 'Resolver finales', ['Resolver finales'], [2]),
  Parada(_c41, 3, 'A ciegas y de memoria', ['Ciegas por tramos', 'Reconstruir con sentido'], [3, 4]),
  Parada(_c41, 4, 'Series con reloj', ['Series cronometradas', 'Programa de ocho semanas', 'Llevarlo a la partida'], [7, 5, 6]),
  Parada(_c42, 1, 'Control de entrada', ['Los dos controles'], [1]),
  Parada(_c42, 2, 'Medir sin engañarse', ['La lista corta de errores', 'Medir sin engañarse'], [3, 4]),
  Parada(_c42, 3, 'Organizar la semana', ['Cuánto tiempo tiene', 'La semana tipo', 'El equilibrio', 'Descansar', 'Cuando no se avanza'], [5, 6]),
  Parada(_c42, 4, 'Control de salida', ['Planes de cuatro semanas'], [2]),
  Parada(_c43, 1, 'De la dama nueva a Steinitz', ['La dama nueva', 'Philidor y los peones', 'Londres 1851 y el romanticismo', 'Steinitz y la escuela posicional'], [1, 4]),
  Parada(_c43, 2, 'Del siglo XX al XXI', ['Los hipermodernos', 'La escuela soviética', 'La era de los ordenadores', 'El ajedrez en línea'], [2, 7]),
  Parada(_c43, 3, 'Las campeonas', ['Las campeonas', 'De Gaprindashvili a las Polgár'], [5]),
  Parada(_c43, 4, 'Cómo cambiaron las ideas', ['Tarrasch, el maestro de los maestros', 'La FIDE, el reloj y el Elo', 'Cómo cambiaron las ideas'], [3, 6]),
  Parada(_c44, 1, 'De Steinitz a Euwe', ['Steinitz y Lasker', 'Capablanca y Alekhine', 'Euwe y Botvínnik'], [1, 8]),
  Parada(_c44, 2, 'De Smyslov a Spasski', ['Smyslov y Tal', 'Petrosián y Spasski'], [2, 7]),
  Parada(_c44, 3, 'De Fischer a Carlsen', ['Fischer y Karpov', 'Kaspárov y Krámnik', 'Anand y Carlsen'], [3, 5]),
  Parada(_c44, 4, 'La sucesión', ['Cuadro de sucesión', 'Cómo se gana el título', 'Ding y Gukesh', 'Sindarov y los campeones de la FIDE'], [6]),
  Parada(_c44, 5, 'Lo que enseñan juntos', ['Lo que enseñan juntos'], [4]),
  Parada(_c45, 1, 'Atacar y rematar', ['Cómo leer estas partidas', 'Steinitz-Chigorin, 1892', 'Spielmann-Rubinstein, 1909'], [1, 5]),
  Parada(_c45, 2, 'El castigo', ['Torre-Lasker, 1925', 'Averbaj-Kotov, 1953', 'Fischer-Petrosián, 1971'], [2, 6]),
  Parada(_c45, 3, 'Explicar el plan', ['Short-Timman, 1991', 'Carlsen-Anand, 2014', 'Hou Yifan-Caruana, 2017', 'Las nueve, en un cuadro'], [4, 3, 7]),
  Parada(_c46, 1, 'El término y su dibujo', ['Cómo se usa', 'El tablero: motivos', 'El tablero: peones', 'El tablero: planes y finales'], [2, 1]),
  Parada(_c46, 2, 'Buscar y traducir', ['Varias palabras, una idea', 'Notación en dos idiomas', 'Del inglés al español'], [3, 4, 5]),
  Parada(_c47, 1, 'Consultar las tablas', ['Valor de las piezas', 'Casillas que ataca cada pieza', '¿Gana o tablas?', 'Casillas clave y reglas'], [1, 2]),
  Parada(_c47, 2, 'Signos, leyes e índices', ['Símbolos de comentario', 'Escala de valoración', 'Leyes de la FIDE', 'Índice de partidas'], [3, 4, 5, 6]),
  Parada(_c48, 1, 'Banco: mates cortos', ['Banco general de ejercicios', 'De la descripción al tablero'], [1, 2, 5]),
  Parada(_c48, 2, 'Banco: ganar material', ['Los diecisiete bloques'], [3, 10, 11]),
  Parada(_c48, 3, 'Banco: defender', ['Los diecisiete bloques'], [4, 13]),
  Parada(_c48, 4, 'Banco: mates largos', ['Los diecisiete bloques'], [6, 7, 8, 9]),
  Parada(_c48, 5, 'Banco: material, avanzado', ['Los diecisiete bloques'], [12]),
  Parada(_c48, 6, 'Banco: continuar y evaluar', ['Los diecisiete bloques'], [14, 15]),
  Parada(_c48, 7, 'Banco: finales', ['Tabla de progreso'], [16, 17]),
  Parada(_c49, 1, 'Prueba del volumen I', ['Cómo hacer las pruebas', 'Prueba del volumen I'], [2, 1]),
  Parada(_c49, 2, 'Prueba del volumen II', ['Prueba del volumen II'], [4, 3]),
  Parada(_c49, 3, 'Prueba del volumen III', ['Prueba del volumen III'], [6, 5]),
  Parada(_c49, 4, 'Prueba del volumen IV', ['Prueba del volumen IV'], [8, 7]),
  Parada(_c49, 5, 'Prueba final de la obra', ['Prueba final de la obra', 'Leer el resultado', 'Para seguir'], [10, 9]),
];

const ejerciciosPorTramo = 5;

/// Los primeros ejercicios de cada bloque son la práctica y los últimos, el reto. No se repiten.
({List<Ejercicio> practica, List<Ejercicio> reto}) ejerciciosDe(Parada p, List<Ejercicio> todos) {
  final bloques = [
    for (final b in p.bloques) todos.where((e) => e.bloque == '${p.capitulo}-T${'$b'.padLeft(2, '0')}').toList(),
  ];
  List<Ejercicio> tomar(Iterable<Iterable<Ejercicio>> l) {
    final it = [for (final x in l) x.iterator], r = <Ejercicio>[];
    while (r.length < ejerciciosPorTramo) {
      final antes = r.length;
      for (final i in it) {
        if (r.length < ejerciciosPorTramo && i.moveNext()) r.add(i.current);
      }
      if (r.length == antes) break;
    }
    return r..sort((a, b) => a.exerciseId.compareTo(b.exerciseId));
  }

  return (practica: tomar(bloques), reto: tomar([for (final b in bloques) b.reversed]));
}

/// Estrellas del reto: 3 sin errores, 2 con uno y 1 con dos. Con más, cero: se puede repetir cuando quiera.
/// La prueba para saltar una parada solo admite un error.
int estrellas(int errores, {bool salto = false}) => errores > (salto ? 1 : 2) ? 0 : 3 - errores;

/// Una parada se abre al superar la anterior. La primera de cada volumen está siempre abierta.
bool abierta(Parada p, Set<String> superadas) {
  final i = camino.indexOf(p);
  return i == 0 || camino[i - 1].volumen != p.volumen || superadas.contains(camino[i - 1].id) || superadas.contains(p.id);
}

Parada? siguienteParada(Set<String> superadas) => camino.where((p) => !superadas.contains(p.id)).firstOrNull;

/// Secciones del libro que explican la parada.
List<Ubicacion> seccionesDe(Parada p, List<Capitulo> capitulos) => [
  for (final c in capitulos)
    if (c.clave == p.capitulo)
      for (final s in c.secciones)
        if (p.secciones.contains(s.topic)) s,
];
