import 'dart:math';

import '../datos/base.dart';
import 'libro.dart';

/// Sesión mezclada: unos 15 minutos de ejercicios de capítulos distintos, sin decir el tema.
/// Sale de los capítulos ya practicados; si son pocos, se completa con los primeros del libro.
List<Ejercicio> sesionMezclada(List<Ejercicio> ejercicios, List<Intento> intentos, {required Random azar, int cuantos = 8}) {
  final porCapitulo = <String, List<Ejercicio>>{};
  for (final e in ejercicios) {
    (porCapitulo[e.capitulo] ??= []).add(e);
  }
  final hechos = {for (final i in intentos) i.exerciseId};
  final vistos = [for (final c in porCapitulo.entries) if (c.value.any((e) => hechos.contains(e.exerciseId))) c.key]..shuffle(azar);
  final capitulos = [...vistos, ...porCapitulo.keys.where((c) => !vistos.contains(c))].take(cuantos);
  return [
    for (final c in capitulos)
      () {
        final nuevos = porCapitulo[c]!.where((e) => !hechos.contains(e.exerciseId)).toList();
        final l = nuevos.isEmpty ? porCapitulo[c]! : nuevos;
        return l[azar.nextInt(l.length)];
      }(),
  ]..shuffle(azar);
}
