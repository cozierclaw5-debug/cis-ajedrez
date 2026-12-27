/// La app se escribe en español; aquí se cambia al inglés. El texto en español es la clave.
/// Si falta una traducción, se ve en español.
library;

import 'en_cuenta.dart';
import 'en_entrenamiento.dart';
import 'en_general.dart';
import 'en_nieve.dart';
import 'en_partidas.dart';

/// Lo fija la app según el ajuste «idioma».
bool ingles = false;

final Map<String, String> enIngles = {...enGeneral, ...enPartidas, ...enEntrenamiento, ...enNieve, ...enCuenta};

/// Un texto fijo.
String tr(String es) => ingles ? enIngles[es] ?? es : es;

/// Un texto con huecos: trf('Acertó {0} de {1}.', [bien, total]).
String trf(String es, List<Object?> v) => tr(es).replaceAllMapped(RegExp(r'\{(\d+)\}'), (m) => '${v[int.parse(m[1]!)]}');
