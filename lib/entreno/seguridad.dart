import '../idioma/idioma.dart';
import 'dart:convert';

import '../ajedrez/sesion.dart';
import '../datos/base.dart';
import '../datos/preferencias.dart';
import 'entreno.dart' show dia, masDias;

/// «¿Segura, Nieve?»: cuánto se fiaba la persona de su respuesta antes de ver la solución.
enum Seguridad {
  seguro('Seguro'),
  dudo('Dudo'),
  adivino('Adivino');

  const Seguridad(this._texto);
  final String _texto;
  String get texto => tr(_texto);
}

/// Una respuesta con la seguridad que se declaró.
typedef Marca = ({String ejercicio, Seguridad seguridad, bool bien, DateTime fecha});

const _clave = 'segura.marcas';

/// Se pregunta en uno de cada tres ejercicios, y se puede apagar en Ajustes.
bool preguntaSeguridad(Preferencias p, Ejercicio e) => p.si('segura', defecto: true) && e.number % 3 == 0;

List<Marca> leerMarcas(Preferencias p) {
  try {
    return [
      for (final x in jsonDecode(p.leer(_clave) ?? '[]') as List)
        (ejercicio: x[0] as String, seguridad: Seguridad.values.byName(x[1] as String), bien: x[2] == 1, fecha: DateTime.parse(x[3] as String)),
    ];
  } catch (_) {
    return [];
  }
}

/// Guarda las últimas 500.
Future<void> anotarMarca(Preferencias p, String ejercicio, Seguridad s, bool bien, DateTime fecha) {
  final l = [...leerMarcas(p), (ejercicio: ejercicio, seguridad: s, bien: bien, fecha: fecha)];
  return p.poner(_clave, jsonEncode([for (final m in l.skip(l.length > 500 ? l.length - 500 : 0)) [m.ejercicio, m.seguridad.name, m.bien ? 1 : 0, m.fecha.toIso8601String()]]));
}

/// Ejercicios fallados esta semana diciendo «seguro» y todavía sin acertar después.
Set<String> falladosSeguro(List<Marca> marcas, List<Intento> intentos, DateTime hoy) {
  final desde = masDias(dia(hoy), -6), r = <String>{};
  for (final m in marcas) {
    if (m.seguridad != Seguridad.seguro || m.bien || m.fecha.isBefore(desde)) continue;
    final despues = intentos.any((i) => i.exerciseId == m.ejercicio && i.finishedAt.isAfter(m.fecha) && (i.status == Estado.aprobado || i.status == Estado.conAyuda));
    if (!despues) r.add(m.ejercicio);
  }
  return r;
}
