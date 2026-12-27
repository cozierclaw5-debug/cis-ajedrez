import '../idioma/idioma.dart';
import 'seguridad.dart';
import '../ajedrez/sesion.dart';
import '../datos/base.dart';
import '../datos/preferencias.dart';
import '../datos/repositorio.dart';
import 'camino.dart';
import 'derrotas.dart';
import 'libro.dart';
import 'plan.dart';

DateTime dia(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime masDias(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
int _entre(DateTime a, DateTime b) => (DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inHours / 24).round();

/// Nombre y área de cada práctica que no es un ejercicio del libro.
const _practicas = {
  'lectura': ('Lectura del libro', Area.teoria),
  'colores': ('Colores de casillas', Area.calculo),
  'teoremas': ('Teoremas matemáticos', Area.finales),
  'derrotas': ('Errores de sus partidas', Area.tactica),
  'ciegas': ('A ciegas', Area.calculo),
  'partida': ('Partida', Area.partida),
};
(String, Area?) datosPractica(String tipo) => _practicas.entries.where((e) => tipo.startsWith(e.key)).map((e) => (tr(e.value.$1), e.value.$2)).firstOrNull ?? (tr('Otra práctica'), null);

/// Todo lo hecho en un día.
class DiaEntreno {
  final intentos = <Intento>[];
  final practicas = <Practica>[];
  final pasos = <Paso>[];
  Duration get tiempo => Duration(seconds: intentos.fold(0, (s, i) => s + i.seconds) + practicas.fold(0, (s, p) => s + p.seconds));

  /// De 1 a 3: menos de 10 minutos, menos de 25, o más.
  int get intensidad => switch (tiempo.inMinutes) { < 10 => 1, < 25 => 2, _ => 3 };
}

/// Días hasta el siguiente repaso de un ejercicio fallado.
const intervalos = [1, 3, 7, 16];

/// Fecha en la que toca repetir cada ejercicio fallado.
/// Un fallo lo pone para el día siguiente. Cada acierto a su tiempo alarga la espera; tras el cuarto, sale del repaso.
/// Repasar antes de la fecha no la cambia, y resolver con ayuda mantiene la misma espera.
Map<String, DateTime> repasos(List<Intento> intentos) {
  final nivel = <String, int>{}, toca = <String, DateTime>{};
  for (final i in [...intentos]..sort((a, b) => a.finishedAt.compareTo(b.finishedAt))) {
    final e = i.exerciseId, d = dia(i.finishedAt);
    final n = nivel[e];
    switch (i.status) {
      case Estado.repetir || Estado.incorrecto:
        nivel[e] = 0;
        toca[e] = masDias(d, intervalos.first);
      case Estado.aprobado when n != null && !d.isBefore(toca[e]!):
        if (n + 1 == intervalos.length) {
          nivel.remove(e);
          toca.remove(e);
        } else {
          nivel[e] = n + 1;
          toca[e] = masDias(d, intervalos[n + 1]);
        }
      case Estado.conAyuda when n != null && !d.isBefore(toca[e]!):
        toca[e] = masDias(d, intervalos[n]);
      default:
    }
  }
  return toca;
}

/// La pieza de la persona sube con los días entrenados en total, así que nunca baja.
enum Rango {
  peon('Peón', 'p', 0),
  caballo('Caballo', 'n', 7),
  alfil('Alfil', 'b', 21),
  torre('Torre', 'r', 45),
  dama('Dama', 'q', 90),
  rey('Rey', 'k', 180);

  const Rango(this.enEspanol, this.letra, this.dias);
  final String enEspanol, letra;
  String get texto => tr(enEspanol);

  /// Días entrenados que hacen falta.
  final int dias;
  static Rango de(int dias) => values.lastWhere((r) => dias >= r.dias);
  Rango? get siguiente => this == rey ? null : values[index + 1];
}

/// El material sale de la valoración opcional. Sin ella es madera.
enum Material {
  madera('madera', 0),
  bronce('bronce', 1000),
  plata('plata', 1400),
  oro('oro', 1800);

  const Material(this.enEspanol, this.desde);
  final String enEspanol;
  String get texto => tr(enEspanol);
  final int desde;
  static Material de(int? valoracion) => valoracion == null ? madera : values.lastWhere((m) => valoracion >= m.desde, orElse: () => madera);
}

enum Destino { ejercicios, derrotas, camino, teoremas, partida }

/// Algo de lo que toca hoy.
class Tarea {
  const Tarea({required this.titulo, required this.detalle, required this.destino, required this.hecha, this.minutos = 0, this.area, this.ejercicios = const []});
  final String titulo, detalle;
  final Destino destino;
  final bool hecha;
  final int minutos;

  /// Nula en el repaso, que mezcla áreas.
  final Area? area;

  /// Los que faltan, si se hace con ejercicios del libro.
  final List<Ejercicio> ejercicios;
}

/// Foto de lo entrenado, con el plan y el día de hoy. No conoce la interfaz.
class Entreno {
  Entreno({required this.ejercicios, required this.intentos, required this.practicas, required this.pasos, required DateTime ahora, PlanSemana? plan, this.valoracion, this.derrotas = const Derrotas(), this.marcas = const []})
    : hoy = dia(ahora),
      plan = plan ?? PlanSemana.inicial(),
      material = Material.de(valoracion) {
    for (final i in intentos) {
      (dias[dia(i.finishedAt)] ??= DiaEntreno()).intentos.add(i);
    }
    for (final p in practicas) {
      (dias[dia(p.finishedAt)] ??= DiaEntreno()).practicas.add(p);
    }
    for (final p in pasos) {
      (dias[dia(p.completedAt)] ??= DiaEntreno()).pasos.add(p);
    }
  }

  final List<Ejercicio> ejercicios;
  final List<Intento> intentos;
  final List<Practica> practicas;
  final List<Paso> pasos;
  final DateTime hoy;
  final PlanSemana plan;
  final Material material;

  /// La de Chess.com, si se ha conectado la cuenta.
  final int? valoracion;
  final Derrotas derrotas;
  final List<Marca> marcas;
  late final seguros = falladosSeguro(marcas, intentos, hoy);
  final dias = <DateTime, DiaEntreno>{};

  late final porId = {for (final e in ejercicios) e.exerciseId: e};
  late final resumen = Resumen(intentos, ejercicios.length);
  late final superadas = {for (final p in pasos) p.stepId};
  Rango get rango => Rango.de(dias.length);
  String get dibujoPieza => 'rango/${material.name}_${rango.letra}';
  int diasDelMes(DateTime m) => dias.keys.where((d) => d.year == m.year && d.month == m.month).length;

  /// Ejercicios fallados que ya toca repetir, los más atrasados primero.
  late final paraRepasar = () {
    final l = repasos(intentos).entries.where((x) => !x.value.isAfter(hoy) && porId.containsKey(x.key)).toList()..sort((a, b) => a.value.compareTo(b.value));
    // Primero lo fallado diciendo «seguro».
    return [for (final x in l) if (seguros.contains(x.key)) porId[x.key]!, for (final x in l) if (!seguros.contains(x.key)) porId[x.key]!];
  }();

  int _segundosHoy(Area a) {
    final d = dias[hoy];
    if (d == null) return 0;
    return d.intentos.where((i) => porId[i.exerciseId]?.area == a).fold<int>(0, (s, i) => s + i.seconds) + d.practicas.where((p) => datosPractica(p.kind).$2 == a).fold<int>(0, (s, p) => s + p.seconds);
  }

  /// Lo que toca hoy según el plan: primero el repaso pendiente, después el tema del día y el punto débil.
  late final List<Tarea> tareas = [
    if (paraRepasar.isNotEmpty)
      Tarea(
        titulo: tr('Repaso'),
        detalle: _avisoSeguro ?? (paraRepasar.length == 1 ? tr('1 ejercicio que conviene repetir') : trf('{0} ejercicios que conviene repetir', [paraRepasar.length])),
        destino: Destino.ejercicios,
        hecha: false,
        ejercicios: paraRepasar.take(5).toList(),
      ),
    if (derrotas.para(hoy) case final l when l.isNotEmpty) Tarea(titulo: tr('Sus derrotas'), detalle: l.length == 1 ? tr('1 error de sus partidas') : trf('{0} errores de sus partidas', [l.length]), destino: Destino.derrotas, hecha: false),
    for (final (area, minutos) in plan.reparto(hoy.weekday - 1)) _tarea(area, minutos),
  ];

  /// «Esta semana falló 3 de Clavadas diciendo “seguro”».
  String? get _avisoSeguro {
    final temas = <String, int>{};
    for (final e in paraRepasar.where((e) => seguros.contains(e.exerciseId))) {
      temas[e.nombreBloque] = (temas[e.nombreBloque] ?? 0) + 1;
    }
    if (temas.isEmpty) return null;
    final t = temas.entries.reduce((a, b) => b.value > a.value ? b : a);
    return trf('Esta semana falló {0} de «{1}» diciendo «seguro»; empezamos por ahí', [t.value, t.key]);
  }

  Tarea _tarea(Area area, int minutos) {
    final tiempo = _segundosHoy(area) >= minutos * 60;
    if (area == Area.partida) return Tarea(titulo: area.texto, detalle: tr('Juegue con Nieve'), destino: Destino.partida, minutos: minutos, area: area, hecha: tiempo);
    if (area == Area.teoria) {
      final p = siguienteParada(superadas);
      if (p != null || tiempo) {
        return Tarea(titulo: area.texto, detalle: p == null ? tr('Ha terminado El Camino escrito') : trf('El Camino: {0}', [p.titulo]), destino: Destino.camino, minutos: minutos, area: area, hecha: tiempo || (dias[hoy]?.pasos.any((x) => x.stepId.startsWith('camino/')) ?? false));
      }
    }
    // Unos dos minutos por ejercicio.
    final cuantos = (minutos / 2).ceil().clamp(1, 10);
    final hechos = dias[hoy]?.intentos.where((i) => porId[i.exerciseId]?.area == area).map((i) => i.exerciseId).toSet() ?? const <String>{};
    final candidatos = ejercicios.where((e) => e.area == area && !hechos.contains(e.exerciseId)).toList();
    final nuevos = candidatos.where((e) => !resumen.ultimo.containsKey(e.exerciseId)).toList();
    if (nuevos.isEmpty) {
      if (area == Area.finales) return Tarea(titulo: area.texto, detalle: tr('Teoremas del tablero: la oposición y el cuadrado'), destino: Destino.teoremas, minutos: minutos, area: area, hecha: tiempo);
      // Ya se han hecho todos: vuelven los más antiguos.
      candidatos.sort((a, b) => resumen.ultimo[a.exerciseId]!.finishedAt.compareTo(resumen.ultimo[b.exerciseId]!.finishedAt));
    }
    final hecha = tiempo || hechos.length >= cuantos;
    final faltan = (nuevos.isEmpty ? candidatos : nuevos).take(hecha ? 0 : cuantos - hechos.length).toList();
    return Tarea(
      titulo: area.texto,
      detalle: hecha
          ? (hechos.length == 1 ? tr('1 ejercicio hecho hoy') : trf('{0} ejercicios hechos hoy', [hechos.length]))
          : faltan.length == 1
          ? trf('1 ejercicio, desde {0}', [faltan.first.nombreBloque])
          : trf('{0} ejercicios, desde {1}', [faltan.length, faltan.firstOrNull?.nombreBloque ?? tr('el libro')]),
      destino: Destino.ejercicios,
      minutos: minutos,
      area: area,
      hecha: hecha,
      ejercicios: faltan,
    );
  }

  bool get descanso => plan.dias[hoy.weekday - 1].descanso;
  Tarea? get pendiente => tareas.where((t) => !t.hecha).firstOrNull;

  /// Lo que diría Nieve al empezar.
  String get saludo => switch (pendiente) {
    final t? when t.area == null => trf('Primero, un repaso: {0}.', [t.detalle]),
    final t? => trf('Hoy toca {0}, unos {1} minutos.', [t.titulo.toLowerCase(), t.minutos]),
    null when descanso => tr('Hoy es día de descanso. Si le apetece, elija algo de abajo.'),
    null => tr('Ya ha hecho lo de hoy. ¡Buen trabajo!'),
  };

  /// ¿Conviene recordar la copia de seguridad? Una vez al mes, desde el primer día de práctica.
  bool tocaCopia({String? ultima, String? aviso}) {
    if (dias.isEmpty) return false;
    final fechas = [dias.keys.reduce((a, b) => a.isBefore(b) ? a : b), ?DateTime.tryParse(ultima ?? ''), ?DateTime.tryParse(aviso ?? '')];
    return _entre(fechas.reduce((a, b) => a.isAfter(b) ? a : b), hoy) >= 30;
  }

  static Future<Entreno> leer(Repositorio r, Preferencias p) async => Entreno(
    ejercicios: await r.todosLosEjercicios(),
    intentos: await r.db.select(r.db.trainingAttempts).get(),
    practicas: await r.db.select(r.db.practiceLogs).get(),
    pasos: await r.db.select(r.db.stepProgress).get(),
    ahora: r.ahora(),
    plan: PlanSemana.leer(p.leer('plan')),
    valoracion: int.tryParse(p.leer('valoracion') ?? ''),
    derrotas: Derrotas.leer(p),
    marcas: leerMarcas(p),
  );
}

/// Lo que toca hoy, para Nieve y para cualquier pantalla.
Future<List<Tarea>> planDeHoy(Repositorio r, Preferencias p) async => (await Entreno.leer(r, p)).tareas;
