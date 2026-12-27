import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../pantallas/a_ciegas.dart';
import '../pantallas/bienvenida.dart';
import '../pantallas/calendario.dart';
import '../pantallas/camino.dart';
import '../pantallas/certificados.dart';
import '../pantallas/derrotas.dart';
import '../pantallas/ejercicio.dart';
import '../pantallas/hoy.dart';
import '../pantallas/informe.dart';
import '../pantallas/jugar.dart';
import '../pantallas/lecciones.dart';
import '../pantallas/libro.dart';
import '../pantallas/partidas.dart';
import '../pantallas/plan.dart';
import '../pantallas/practica_colores.dart';
import '../pantallas/practica_teoremas.dart';
import 'entreno.dart';
import 'libro.dart';
import 'teoremas.dart';

/// Abre cada parte del entrenamiento. Sirve también a Nieve: el contexto puede ser `mando.contexto`.
///
/// Las prácticas proponen antes lo que queda de hoy, una sola vez al día.
abstract final class Puertas {
  static Future<void> _ir(BuildContext c, Widget p) => Navigator.push(c, MaterialPageRoute<void>(builder: (_) => p));

  /// Pregunta «Primero, lo de hoy» si hace falta y, si la persona sigue adelante, abre.
  static Future<void> _practica(BuildContext c, Area area, Future<void> Function() abrir) async {
    if (await primeroLoDeHoy(c, area: area) && c.mounted) await abrir();
  }

  // Sin práctica: no preguntan nada.
  static Future<void> entrenarConNieve(BuildContext c) => _ir(c, const PantallaConNieve());
  static Future<void> calendario(BuildContext c) => _ir(c, const PantallaCalendario());
  static Future<void> informe(BuildContext c, {DateTime? mes}) => _ir(c, PantallaInforme(mes: mes));
  static Future<void> derrotas(BuildContext c) => _ir(c, const PantallaDerrotas());
  static Future<void> certificados(BuildContext c) => _ir(c, const PantallaCertificados());
  static Future<void> plan(BuildContext c) => _ir(c, const PantallaPlan());
  static Future<void> bienvenida(BuildContext c) => _ir(c, const PantallaBienvenida());
  static Future<void> camino(BuildContext c) => _ir(c, const PantallaCamino());

  static Future<void> lecciones(BuildContext c) => _practica(c, Area.teoria, () => _ir(c, const PantallaLecciones()));
  static Future<void> colores(BuildContext c) => _practica(c, Area.calculo, () => _ir(c, const PantallaColores()));
  static Future<void> teoremas(BuildContext c, {Teorema? tema}) => _practica(c, Area.finales, () => _ir(c, PantallaTeoremas(tema: tema)));
  static Future<void> jugarACiegas(BuildContext c) => _practica(c, Area.calculo, () => _ir(c, const PantallaACiegas()));
  static Future<void> jugarPartida(BuildContext c) => _practica(c, Area.partida, () => _ir(c, const PantallaJugar()));
  static Future<void> partidas(BuildContext c) => _ir(c, const PantallaPartidas());

  /// Abre un ejercicio por su identificador, «V1-C04-T02-E0013». Falso si no existe.
  static Future<bool> ejercicio(BuildContext c, String id) async {
    final e = await Ambito.de(c).ejercicio(id.trim().toUpperCase());
    if (e == null || !c.mounted) return false;
    await _practica(c, e.area, () => abrirEjercicio(c, e));
    return true;
  }

  /// Abre el libro por una página. [edicion] es, por ejemplo, «v1-c02».
  static Future<void> libro(BuildContext c, {String? edicion, int? pagina}) => abrirLector(c, edicion: edicion, pagina: pagina);

  /// Hace una de las tareas de `planDeHoy`.
  static Future<void> tarea(BuildContext c, Tarea t) => switch (t.destino) {
    Destino.ejercicios => abrirSerie(c, t.ejercicios, titulo: t.titulo),
    Destino.derrotas => practicarDerrotas(c),
    Destino.camino => abrirSiguienteParada(c),
    Destino.teoremas => _ir(c, const PantallaTeoremas()),
    Destino.partida => _ir(c, const PantallaJugar()),
  };
}
