import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart';

import '../ajedrez/notacion.dart';
import '../datos/base.dart';
import '../datos/preferencias.dart';
import 'libro.dart';

/// Examen sorpresa del mes: 20 mates que no se han visto, sin ayudas.
/// Para que un mes se pueda comparar con otro, la mezcla es siempre la misma.
const mezclaExamen = {1: 8, 2: 8, 3: 4};

class Examen {
  Examen(this.ids, [this.aciertos = const [], this.segundos = 0]);
  final List<String> ids;

  /// Una entrada por posición ya contestada.
  final List<bool> aciertos;
  final int segundos;

  bool get terminado => aciertos.length >= ids.length;
  int get bien => aciertos.where((x) => x).length;

  Examen responder(bool acierto, int tardo) => Examen(ids, [...aciertos, acierto], segundos + tardo);

  Map<String, Object> aJson() => {'ids': ids, 'aciertos': aciertos, 'segundos': segundos};
  static Examen deJson(Map<String, dynamic> j) => Examen((j['ids'] as List).cast<String>(), (j['aciertos'] as List).cast<bool>(), j['segundos'] as int);

  static const _clave = 'examen';
  static String mes(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  /// Los exámenes hechos, por mes.
  static Map<String, Examen> leer(Preferencias p) {
    try {
      return {for (final e in (jsonDecode(p.leer(_clave)!) as Map<String, dynamic>).entries) e.key: deJson(e.value as Map<String, dynamic>)};
    } catch (_) {
      return {};
    }
  }

  Future<void> guardar(Preferencias p, String mes) => p.poner(_clave, jsonEncode({for (final e in {...leer(p), mes: this}.entries) e.key: e.value.aJson()}));

  /// Posiciones sin ningún intento y que no salieron en otro examen.
  static List<String> elegir(List<Ejercicio> ejercicios, List<Intento> intentos, Map<String, Examen> hechos, Random azar) {
    final vistos = {for (final i in intentos) i.exerciseId, for (final e in hechos.values) ...e.ids};
    return [
      for (final MapEntry(key: n, value: cuantos) in mezclaExamen.entries)
        ...([for (final e in ejercicios) if (e.esMate && e.mateIn == n && e.diagrama != null && !vistos.contains(e.exerciseId)) e.exerciseId]..shuffle(azar)).take(cuantos),
    ]..shuffle(azar);
  }

  /// En el mate en 1 vale cualquier mate; en los demás, la primera jugada del libro.
  static bool acierta(Ejercicio e, NormalMove m) {
    final p = e.diagrama!;
    if (!p.isLegal(m)) return false;
    if (e.mateIn == 1 && p.play(m).isCheckmate) return true;
    return leerUci(p, e.solutionData.split(' ').first) == p.normalizeMove(m);
  }
}
