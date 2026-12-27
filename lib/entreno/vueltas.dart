import 'dart:convert';

import '../datos/base.dart';
import 'libro.dart';
import '../datos/preferencias.dart';

/// Vueltas de Nieve: la misma serie de ejercicios, cada vuelta en menos tiempo.
/// Se cierra con posiciones nuevas para comprobar que no es memoria.
const tamanoSerie = 100, tamanoNuevas = 10, porTanda = 10;

/// Una vuelta terminada.
typedef Vuelta = ({int aciertos, int total, int segundos});

class Vueltas {
  Vueltas({this.serie = const [], this.historial = const [], this.hechos = 0, this.aciertos = 0, this.segundos = 0, this.nuevas});

  /// Identificadores de la serie, fijos desde la primera vuelta.
  final List<String> serie;
  final List<Vuelta> historial;

  /// Lo que se lleva de la vuelta en curso.
  final int hechos, aciertos, segundos;

  /// Resultado de las posiciones nuevas, cuando ya se han hecho.
  final Vuelta? nuevas;

  static const _clave = 'vueltas';

  static Vueltas leer(Preferencias p) {
    try {
      final j = jsonDecode(p.leer(_clave)!) as Map<String, dynamic>;
      Vuelta v(List<dynamic> x) => (aciertos: x[0] as int, total: x[1] as int, segundos: x[2] as int);
      return Vueltas(
        serie: (j['serie'] as List).cast<String>(),
        historial: [for (final x in j['historial'] as List) v(x as List)],
        hechos: j['hechos'] as int,
        aciertos: j['aciertos'] as int,
        segundos: j['segundos'] as int,
        nuevas: j['nuevas'] == null ? null : v(j['nuevas'] as List),
      );
    } catch (_) {
      return Vueltas();
    }
  }

  Future<void> guardar(Preferencias p) {
    List<int> v(Vuelta x) => [x.aciertos, x.total, x.segundos];
    return p.poner(_clave, jsonEncode({'serie': serie, 'historial': [for (final x in historial) v(x)], 'hechos': hechos, 'aciertos': aciertos, 'segundos': segundos, 'nuevas': nuevas == null ? null : v(nuevas!)}));
  }

  /// Los mates más cortos del libro, repartidos entre los capítulos.
  static List<String> elegir(List<Ejercicio> ejercicios, {int cuantos = tamanoSerie, Set<String> sin = const {}}) {
    final l = [for (final e in ejercicios) if (e.esMate && !sin.contains(e.exerciseId)) e]..sort((a, b) => a.mateIn != b.mateIn ? a.mateIn.compareTo(b.mateIn) : a.exerciseId.compareTo(b.exerciseId));
    final grupo = l.take(cuantos * 3).toList();
    if (grupo.length <= cuantos) return [for (final e in grupo) e.exerciseId];
    return [for (var i = 0; i < cuantos; i++) grupo[i * grupo.length ~/ cuantos].exerciseId];
  }

  /// Añade una tanda de la vuelta en curso y la cierra si ya está completa.
  Vueltas avanzar(int hechas, int bien, int tiempo) {
    final h = hechos + hechas, a = aciertos + bien, s = segundos + tiempo;
    return h < serie.length
        ? Vueltas(serie: serie, historial: historial, hechos: h, aciertos: a, segundos: s)
        : Vueltas(serie: serie, historial: [...historial, (aciertos: a, total: h, segundos: s)]);
  }
}
