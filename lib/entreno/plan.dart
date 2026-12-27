import '../idioma/idioma.dart';
import 'dart:convert';

import 'libro.dart';

/// Personalidad ajedrecística. Es una orientación para repartir la semana, no un diagnóstico.
enum Perfil {
  tactico('Táctico', Area.tactica, 'Le atraen las combinaciones y los golpes directos.'),
  estratega('Estratega', Area.estrategia, 'Prefiere mejorar sus piezas poco a poco y elegir bien el plan.'),
  teorico('Teórico', Area.teoria, 'Le gusta entender el porqué y conocer bien las reglas y los comienzos.'),
  calculador('Calculador', Area.calculo, 'Disfruta siguiendo jugadas de cabeza hasta el final.'),
  finalista('Finalista', Area.finales, 'Se siente cómodo con pocas piezas y busca la precisión.');

  const Perfil(this._texto, this.area, this._descripcion);
  final String _texto, _descripcion;
  String get texto => tr(_texto);
  String get descripcion => tr(_descripcion);
  final Area area;
}

/// Cada pregunta tiene una respuesta por perfil, en el orden de [Perfil.values].
List<(String, List<String>)> get preguntasPerfil => [
  for (final (p, r) in _preguntas) (tr(p), [for (final x in r) tr(x)]),
];

const _preguntas = [
  ('¿Qué parte de una partida espera con más ganas?', ['El momento del ataque', 'Preparar un buen plan', 'Los primeros movimientos', 'Una posición complicada', 'Cuando quedan pocas piezas']),
  ('Tiene tiempo para una sola cosa. ¿Cuál elige?', ['Resolver combinaciones', 'Estudiar una partida tranquila', 'Leer un capítulo', 'Resolver un problema largo sin tablero', 'Practicar un final']),
  ('Le toca mover y no ve nada claro. ¿Qué hace?', ['Busco un jaque o una captura', 'Mejoro mi peor pieza', 'Recuerdo un principio que sirva', 'Calculo dos o tres jugadas de cada opción', 'Pienso qué cambios me convienen']),
  ('¿Qué victoria le daría más satisfacción?', ['Un mate con sacrificio', 'Dejar al rival sin buenas jugadas', 'Conocer la posición mejor que él', 'Ver más lejos que él', 'Ganar con un peón de más']),
  ('¿Qué derrota le molesta más?', ['No ver un golpe sencillo', 'Quedarme sin un plan', 'Salir mal de la apertura', 'Calcular bien y fallar al final', 'No saber ganar una posición ganada']),
  ('¿Cómo prefiere aprender?', ['Con muchos ejercicios cortos', 'Comparando ideas', 'Leyendo la explicación primero', 'Con retos que exigen concentración', 'Repitiendo hasta que salga solo']),
  ('Si pudiera elegir, ¿qué pieza movería siempre?', ['La dama', 'El alfil', 'Un peón del centro', 'El caballo', 'El rey']),
  ('El rival le ofrece cambiar las damas. ¿Qué piensa?', ['Mejor que no: quiero atacar', 'Depende de quién quede mejor colocado', 'Miro si es lo habitual en esa posición', 'Calculo lo que pasa después', 'Encantado: me gustan los finales']),
];

class ResultadoPerfil {
  const ResultadoPerfil(this.perfil, this.debil, this.puntos, this.explicacion);
  final Perfil perfil, debil;
  final Map<Perfil, int> puntos;

  /// Cómo se ha decidido, también si hubo empate.
  final String explicacion;
}

/// En caso de empate gana, entre los empatados, el que se eligió en la respuesta más reciente.
/// El punto débil es lo menos elegido; si hay varios, se empieza por los finales y el cálculo, que sirven en toda partida.
ResultadoPerfil valorar(List<Perfil> respuestas) {
  final puntos = {for (final p in Perfil.values) p: respuestas.where((r) => r == p).length};
  final tope = puntos.values.reduce((a, b) => a > b ? a : b);
  final empatados = {for (final MapEntry(:key, :value) in puntos.entries) if (value == tope) key};
  final perfil = respuestas.lastWhere(empatados.contains);
  final minimo = puntos.values.reduce((a, b) => a < b ? a : b);
  final debil = const [Perfil.finalista, Perfil.calculador, Perfil.tactico, Perfil.estratega, Perfil.teorico].firstWhere((p) => puntos[p] == minimo && p != perfil);
  return ResultadoPerfil(
    perfil,
    debil,
    puntos,
    empatados.length == 1
        ? trf('Es lo que eligió más veces: {0} de {1}.', [tope, respuestas.length])
        : trf('Hubo empate entre {0}, con {1} respuestas cada uno. Decide la más reciente de esas respuestas.', [[for (final p in Perfil.values) if (empatados.contains(p)) p.texto.toLowerCase()].join(tr(' y ')), tope]),
  );
}

/// Lo previsto para un día de la semana.
class DiaPlan {
  const DiaPlan(this.area, this.minutos, {this.descanso = false});
  final Area area;
  final int minutos;
  final bool descanso;
  DiaPlan con({int? minutos, bool? descanso}) => DiaPlan(area, (minutos ?? this.minutos).clamp(minimo, maximo), descanso: descanso ?? this.descanso);
  static const minimo = 5, maximo = 120, paso = 5;
}

List<String> get diasSemana => [for (final d in const ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo']) tr(d)];

/// Semana de entrenamiento, de lunes a domingo.
class PlanSemana {
  PlanSemana(this.dias, {required this.debil, this.perfil}) : assert(dias.length == 7);

  /// Reparte la semana según el perfil. [entrena] son los días elegidos, de 0 (lunes) a 6.
  factory PlanSemana.crear({Perfil? perfil, required Area debil, required Set<int> entrena, required int minutos}) {
    final principal = perfil?.area ?? Area.tactica;
    final orden = {principal, Area.partida, debil, Area.tactica, Area.teoria, Area.calculo, Area.estrategia, Area.finales}.toList();
    var i = 0;
    return PlanSemana([
      for (var d = 0; d < 7; d++) DiaPlan(orden[entrena.contains(d) ? i++ % orden.length : 0], minutos.clamp(DiaPlan.minimo, DiaPlan.maximo), descanso: !entrena.contains(d)),
    ], debil: debil, perfil: perfil);
  }

  /// Plan sencillo para quien se salta la bienvenida.
  factory PlanSemana.inicial() => PlanSemana.crear(debil: Area.finales, entrena: const {0, 1, 2, 3, 4, 5}, minutos: 15);

  final List<DiaPlan> dias;

  /// Área que recibe una parte de cada día de práctica.
  final Area debil;
  final Perfil? perfil;

  /// Lleva lo del día [de] al lugar [a]; los demás se corren.
  PlanSemana mover(int de, int a) {
    final l = [...dias];
    l.insert(a, l.removeAt(de));
    return PlanSemana(l, debil: debil, perfil: perfil);
  }

  PlanSemana cambiar(int dia, DiaPlan nuevo) => PlanSemana([for (final (i, d) in dias.indexed) i == dia ? nuevo : d], debil: debil, perfil: perfil);

  /// Reparto del día: el tema principal y siempre algo para el punto débil, una quinta parte y al menos 3 minutos.
  List<(Area, int)> reparto(int dia) {
    final d = dias[dia];
    if (d.descanso) return const [];
    if (d.area == debil) return [(d.area, d.minutos)];
    final extra = d.minutos ~/ 5 < 3 ? 3 : d.minutos ~/ 5;
    // En un día muy corto, no más de la mitad.
    final parte = extra > d.minutos ~/ 2 ? d.minutos ~/ 2 : extra;
    return [(d.area, d.minutos - parte), (debil, parte)];
  }

  String aJson() => jsonEncode({
    'version': 1,
    'perfil': perfil?.name,
    'debil': debil.name,
    'dias': [for (final d in dias) {'area': d.area.name, 'minutos': d.minutos, 'descanso': d.descanso}],
  });

  /// Nulo si no hay plan o no se entiende.
  static PlanSemana? leer(String? json) {
    if (json == null) return null;
    try {
      final j = jsonDecode(json) as Map<String, dynamic>;
      final dias = [
        for (final d in (j['dias'] as List).cast<Map<String, dynamic>>())
          DiaPlan(Area.values.byName(d['area'] as String), (d['minutos'] as int).clamp(DiaPlan.minimo, DiaPlan.maximo), descanso: d['descanso'] as bool),
      ];
      if (dias.length != 7) return null;
      return PlanSemana(dias, debil: Area.values.byName(j['debil'] as String), perfil: Perfil.values.where((p) => p.name == j['perfil']).firstOrNull);
    } catch (_) {
      return null;
    }
  }
}
