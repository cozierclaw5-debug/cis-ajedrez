import '../idioma/idioma.dart';
import 'dart:convert';

import 'package:dartchess/dartchess.dart' hide File;

import '../datos/base.dart';
import '../datos/repositorio.dart';

const romanos = ['', 'I', 'II', 'III', 'IV'];

/// Títulos elegidos para las portadas.
List<String> get titulosVolumen => ['', tr('El ajedrez, sus inicios y aperturas'), tr('Cómo ser un estratega táctico en ajedrez'), tr('El cálculo aplicado con matemáticas al ajedrez'), tr('Los secretos de la perfección en ajedrez')];

/// Lo que se puede entrenar.
enum Area {
  tactica('Táctica'),
  estrategia('Estrategia'),
  teoria('Teoría y reglas'),
  calculo('Cálculo'),
  finales('Finales'),
  partida('Partida');

  const Area(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

/// Lee los datos propios de cada tipo de ejercicio.
extension DatosEjercicio on Ejercicio {
  Map<String, dynamic> get datos => jsonDecode(data) as Map<String, dynamic>;

  /// «V1-C04».
  String get capitulo => exerciseId.substring(0, exerciseId.indexOf('-T'));

  /// «V1-C04-T02»: el bloque dentro del capítulo.
  String get bloque => exerciseId.substring(0, exerciseId.indexOf('-E'));
  int get volumen => int.parse(RegExp(r'\d+').firstMatch(exerciseId)![0]!);
  int get numeroCapitulo => int.parse(RegExp(r'C(\d+)').firstMatch(exerciseId)![1]!);

  /// Nombre del bloque: el título sin el número de ejercicio.
  String get nombreBloque => title.substring(0, title.lastIndexOf(', '));

  /// Trae un diagrama propio. Si además hay [positionFen], es la del final de una línea que se sigue con la mente.
  bool get desdeLejos => data.contains('"diagram_fen":"');

  /// Mates que se juegan hasta el final. En los más largos comprobar cada jugada tardaría demasiado: se pide solo la primera, que es única.
  bool get esMate => kind == 'mate' && !desdeLejos && mateIn <= 3;

  /// Nombre corto. En la práctica del capítulo 17 no se revela el patrón.
  String get nombre => capitulo == 'V2-C17' && number > 95 ? trf('Práctica P{0}', [number - 95]) : trf('Ejercicio {0}', [number]);
  String get lugar => trf('Volumen {0}, capítulo {1}, página {2}', [romanos[volumen], numeroCapitulo, page]);
  String get resumen => esMate ? trf('Mate en {0}, página {1}', [mateIn, page]) : trf('Página {0}', [page]);

  /// Posición del diagrama, sin exigir que sea legal: hay ejercicios que preguntan justo eso.
  Position? get diagrama {
    if (positionFen.isEmpty && !desdeLejos) return null;
    final s = Setup.parseFen(desdeLejos ? datos['diagram_fen'] as String : positionFen);
    return Chess(board: s.board, turn: s.turn, castles: Castles.fromSetup(s), epSquare: s.epSquare, halfmoves: s.halfmoves, fullmoves: s.fullmoves);
  }

  /// Área que se entrena con este ejercicio. Cada uno cuenta en una sola.
  Area get area {
    final b = nombreBloque;
    if (volumen == 3) {
      return switch (numeroCapitulo) {
        _ when kind == 'vf' => Area.teoria,
        >= 32 => Area.finales,
        31 when kind == 'evaluar' || kind == 'mejor_jugada' => Area.estrategia,
        30 || 31 => Area.teoria,
        _ => Area.calculo,
      };
    }
    if (volumen == 4) {
      return switch (kind) {
        'mate' when mateIn > 3 => Area.calculo,
        'ciegas' || 'reconstruir' => Area.calculo,
        _ when numeroCapitulo == 41 && positionFen.isNotEmpty && kind != 'final' => Area.calculo,
        'mate' || 'tactica' || 'defensa' => Area.tactica,
        'final' || 'jugada_unica' || 'resultado' => Area.finales,
        _ when positionFen.isNotEmpty && kind != 'termino' && kind != 'concepto' => Area.estrategia,
        'decision' => Area.estrategia,
        _ => Area.teoria,
      };
    }
    return switch (kind) {
      'seguir' || 'viaje' || 'alcance' || 'ruta' || 'ruta_caballo' || 'combinacion' || 'refutacion' || 'corregir' => Area.calculo,
      'contar' || 'opcion' when capitulo == 'V2-C18' => Area.calculo,
      'mejor_jugada' when capitulo == 'V2-C23' => Area.tactica,
      'estructura' || 'respuesta' || 'clasificar' when volumen == 2 => Area.estrategia,
      'evaluar' || 'factor' || 'valorar' || 'comparar' || 'recuento' || 'duracion' || 'escala' || 'inventario' || 'mejor_jugada' || 'recaptura' || 'casillas' || 'golpe_centro' => Area.estrategia,
      'opcion' || 'cambio' || 'amenaza' || 'castigo' || 'plan' || 'centro' || 'desarrollo' || 'excepcion' || 'peones_debiles' || 'cambio_damas' || 'damas' || 'alfil' || 'transformar' => Area.estrategia,
      'elegir' || 'ahogar' || 'material' || 'unica' || 'cuadrado' || 'ahogado' || 'salvar' || 'entrar' || 'resultado_final' => Area.finales,
      // En el capítulo 1 pregunta por las reglas; con posición, por el final.
      'resultado' when positionFen.isNotEmpty => Area.finales,
      'capturar' || 'capturas' || 'golpe' || 'entrega' || 'defensor' || 'respuesta' || 'tactica' || 'contar' || 'sacrificio' || 'defensa' || 'clasificar_defensa' || 'elegir_defensa' || 'tablas' || 'contraataque' || 'iniciativa' || 'jugada_intermedia' || 'defender_o_contraatacar' || 'desesperado' => Area.tactica,
      'decision' => capitulo == 'V1-C07' ? Area.finales : Area.estrategia,
      'mate' when b == 'Corone con mate' || capitulo == 'V1-C07' => Area.finales,
      'mate' when b.contains('sin diagrama') || mateIn > 2 => Area.calculo,
      'mate' => Area.tactica,
      _ => Area.teoria,
    };
  }
}

/// «Volumen I, capítulo 2», a partir del identificador de la edición.
String nombreEdicion(String? id) {
  final m = RegExp(r'^v(\d+)-c(\d+)$').firstMatch(id ?? '');
  return m == null ? trf('Volumen {0}, capítulo {1}', ['II', 17]) : trf('Volumen {0}, capítulo {1}', [romanos[int.parse(m[1]!)], int.parse(m[2]!)]);
}

extension NombreCapitulo on Capitulo {
  String get nombre => trf('Capítulo {0}. {1}', [numero, titulo]);
}
