import '../idioma/idioma.dart';
import '../ajedrez/sesion.dart';
import '../datos/base.dart';
import '../ui/comunes.dart' show meses;
import 'derrotas.dart';
import 'entreno.dart';
import 'libro.dart';

/// Lo entrenado en un mes y los errores que se repitieron. Solo cuenta datos guardados.
class InformeMes {
  InformeMes(this.e, List<PartidaGuardada> todas, DateTime mes) : mes = DateTime(mes.year, mes.month) {
    bool dentro(DateTime d) => d.year == this.mes.year && d.month == this.mes.month;
    for (final MapEntry(:key, :value) in e.dias.entries) {
      if (dentro(key)) _dias.add(value);
    }
    partidas = todas.where((g) => dentro(g.playedAt) && ladoDe(g) != null).toList();
    for (final f in e.derrotas.fallos.where((f) => dentro(f.fecha))) {
      (errores[f.tipo] ??= []).add(f);
    }
    for (final i in _dias.expand((d) => d.intentos)) {
      final x = e.porId[i.exerciseId];
      if (x != null && (i.status == Estado.incorrecto || i.status == Estado.repetir)) (_temas[x.bloque] ??= {})[x.exerciseId] = x;
    }
  }

  final Entreno e;
  final DateTime mes;
  final _dias = <DiaEntreno>[];
  late final List<PartidaGuardada> partidas;

  /// Errores de las derrotas del mes, por clase.
  final errores = <TipoError, List<Fallo>>{};
  final _temas = <String, Map<String, Ejercicio>>{};

  int get dias => _dias.length;
  Duration get tiempo => _dias.fold(Duration.zero, (s, d) => s + d.tiempo);
  int get ejercicios => _dias.expand((d) => d.intentos).map((i) => i.exerciseId).toSet().length;
  int get derrotas => partidas.where(esDerrota).length;
  int get tablas => partidas.where((g) => g.result == '1/2-1/2').length;
  int get victorias => partidas.length - derrotas - tablas;
  int get sinRevisar => e.derrotas.sinRevisar(partidas).length;
  bool get vacio => dias == 0 && partidas.isEmpty;
  bool get terminado => mes.isBefore(DateTime(e.hoy.year, e.hoy.month));
  String get nombre => ingles ? '${tr(meses[mes.month - 1])} ${mes.year}' : '${meses[mes.month - 1]} de ${mes.year}';

  /// Las clases que aparecen dos veces o más, primero las más frecuentes.
  late final repetidos = errores.entries.where((x) => x.value.length > 1).toList()..sort((a, b) => b.value.length - a.value.length);

  /// Temas del libro con dos ejercicios fallados o más.
  late final temas = _temas.values.where((t) => t.length > 1).map((t) => t.values.toList()).toList()..sort((a, b) => b.length - a.length);

  /// Lo primero que dice Nieve. Solo compara meses completos.
  String get resumen {
    if (vacio) return tr('No hay nada guardado de este mes.');
    String n(int x) => x == 1 ? tr('1 día') : trf('{0} días', [x]);
    final antes = e.diasDelMes(DateTime(mes.year, mes.month - 1));
    final comparado = !terminado || antes == 0
        ? '.'
        : dias == antes
        ? tr(', los mismos que el mes anterior.')
        : trf(dias > antes ? ', {0} más que el mes anterior.' : ', {0} menos que el mes anterior.', [n((dias - antes).abs())]);
    final foco = repetidos.isNotEmpty
        ? trf(' Lo que más se repitió: «{0}», {1} veces.', [repetidos.first.key.texto.toLowerCase(), repetidos.first.value.length])
        : temas.isNotEmpty
        ? trf(' El tema que más se resistió: {0}.', [temas.first.first.nombreBloque.toLowerCase()])
        : '';
    return trf(terminado ? 'Entrenó {0}{1}{2}' : 'Lleva {0} de práctica{1}{2}', [n(dias), comparado, foco]);
  }

  /// El mes anterior, si hay algo que contar y todavía no se ha abierto su informe.
  static DateTime? pendiente(Entreno e, String? visto) {
    final m = DateTime(e.hoy.year, e.hoy.month - 1);
    return e.diasDelMes(m) > 0 && visto != clave(m) ? m : null;
  }

  static String clave(DateTime m) => '${m.year}-${'${m.month}'.padLeft(2, '0')}';
}
