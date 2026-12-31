import '../idioma/idioma.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/puertas.dart';
import '../mando.dart';
import '../pantallas/a_ciegas.dart';
import '../pantallas/armazon.dart';
import '../pantallas/cuenta.dart' show abrirCuenta;
import '../pantallas/jugar.dart';
import 'asistente.dart';

/// Lo que Nieve puede hacer en la app. Cada método termina en cuanto la pantalla está abierta, sin esperar a que se cierre.
/// Devuelve nulo si lo hizo; si no, lo que Nieve debe decir.
abstract class Acciones {
  Future<String?> irA(Seccion s);

  /// Identificador completo, número o «volumen 1, capítulo 4, ejercicio 357».
  Future<String?> abrirEjercicio(String referencia);
  Future<String?> abrirPagina(int pagina, {String? edicion});
  Future<String?> entrenarHoy();
  Future<String?> analizarUltimaPartida();
  Future<String?> jugar({int? nivel, Side? color});
  Future<String?> aCiegas({int? nivel, Side? color});
  Future<String?> abrirCamino();
  Future<String?> abrirCalendario();
  Future<String?> abrirLecciones();
  Future<String?> abrirInforme();
  Future<String?> abrirDerrotas();
  Future<String?> abrirCertificados();
  Future<String?> verPlanes();
}

/// Las cumple en la app real.
class AccionesMando implements Acciones {
  AccionesMando(this.mando);
  final Mando mando;
  BuildContext get _c => mando.contexto!;
  Future<String?> _abrir(Future<void> Function(BuildContext) puerta) async {
    puerta(_c).ignore();
    return null;
  }


  @override
  Future<String?> irA(Seccion s) async {
    mando.ir(s);
    return null;
  }

  @override
  Future<String?> abrirEjercicio(String referencia) async {
    final e = await Ambito.de(_c).buscarEjercicio(referencia);
    if (e == null) return tr('No encuentro ese ejercicio.');
    final c = _c;
    if (c.mounted) Puertas.ejercicio(c, e.exerciseId).ignore();
    return null;
  }

  @override
  Future<String?> abrirPagina(int pagina, {String? edicion}) async {
    Puertas.libro(_c, edicion: edicion, pagina: pagina).ignore();
    return null;
  }

  @override
  Future<String?> entrenarHoy() => _abrir(Puertas.entrenarConNieve);

  @override
  Future<String?> analizarUltimaPartida() async {
    final p = await ultimaPartida(Ambito.de(_c));
    if (p == null) return tr(sinPartidas);
    final c = _c;
    if (c.mounted) Ambito.motor(c).abrir(p);
    return irA(Seccion.analizar);
  }

  @override
  Future<String?> jugar({int? nivel, Side? color}) async {
    mando.abrir<void>(PantallaJugar(nivel: nivel, color: color)).ignore();
    return null;
  }

  @override
  Future<String?> aCiegas({int? nivel, Side? color}) async {
    mando.abrir<void>(PantallaACiegas(nivel: nivel, color: color)).ignore();
    return null;
  }

  @override
  Future<String?> abrirCamino() => _abrir(Puertas.camino);
  @override
  Future<String?> abrirCalendario() => _abrir(Puertas.calendario);
  @override
  Future<String?> abrirLecciones() => _abrir(Puertas.lecciones);
  @override
  Future<String?> abrirInforme() => _abrir(Puertas.informe);
  @override
  Future<String?> abrirDerrotas() => _abrir(Puertas.derrotas);
  @override
  Future<String?> abrirCertificados() => _abrir(Puertas.certificados);
  @override
  Future<String?> verPlanes() => _abrir(abrirCuenta);
}
