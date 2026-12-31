import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/base.dart';
import '../entreno/derrotas.dart';
import '../entreno/entreno.dart' hide Material;
import '../entreno/informe.dart';
import '../entreno/plan.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import 'armazon.dart';
import 'cuenta.dart' show AvisoNovedad;
import 'hoy.dart';
import '../idioma/idioma.dart';

/// Escucha todo lo que cuenta como entrenamiento y lo da junto.
class ConEntreno extends StatefulWidget {
  const ConEntreno({super.key, required this.construir});
  final Widget Function(BuildContext, Entreno) construir;
  @override
  State<ConEntreno> createState() => _ConEntrenoState();
}

class _ConEntrenoState extends State<ConEntreno> {
  late final _repo = Ambito.de(context);
  late final _prefs = Ambito.prefs(context);
  final _escuchas = <StreamSubscription<void>>[];
  List<Ejercicio>? _ejercicios;
  List<Intento>? _intentos;
  List<Practica>? _practicas;
  List<Paso>? _pasos;
  Entreno? _entreno;

  @override
  void initState() {
    super.initState();
    _escuchas.addAll([
      _repo.ejercicios().listen((l) => _cambio(() => _ejercicios = l)),
      _repo.intentos().listen((l) => _cambio(() => _intentos = l)),
      _repo.practicas().listen((l) => _cambio(() => _practicas = l)),
      _repo.pasos().listen((l) => _cambio(() => _pasos = l)),
    ]);
    _prefs.addListener(_calcular);
  }

  void _cambio(void Function() f) {
    f();
    _calcular();
  }

  void _calcular() {
    if ((_ejercicios, _intentos, _practicas, _pasos) case (final e?, final i?, final p?, final s?)) {
      setState(() => _entreno = Entreno(ejercicios: e, intentos: i, practicas: p, pasos: s, ahora: _repo.ahora(), plan: PlanSemana.leer(_prefs.leer('plan')), valoracion: int.tryParse(_prefs.leer('valoracion') ?? ''), derrotas: Derrotas.leer(_prefs)));
    }
  }

  @override
  void dispose() {
    for (final s in _escuchas) {
      s.cancel();
    }
    _prefs.removeListener(_calcular);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _entreno == null ? const SizedBox() : widget.construir(context, _entreno!);
}

/// La pieza de la persona y lo que falta para la siguiente.
class SuPieza extends StatelessWidget {
  const SuPieza(this.e, {super.key, this.tamano = 44});
  final Entreno e;
  final double tamano;
  @override
  Widget build(BuildContext context) {
    final n = e.dias.length, s = e.rango.siguiente;
    String dias(int n) => n == 1 ? tr('1 día') : trf('{0} días', [n]);
    return Row(
      children: [
        Pixel(e.dibujoPieza, tamano: tamano),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trf('Su pieza: {0} de {1}', [tr(e.rango.texto).toLowerCase(), tr(e.material.texto)]), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              Text('${trf('{0} de práctica en total.', [dias(n)])}${s == null ? '' : ' ${trf('Con {0} más será {1}.', [dias(s.dias - n), tr(s.texto).toLowerCase()])}'}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// Recuerda la copia de seguridad como mucho una vez al mes.
class _AvisoCopia extends StatelessWidget {
  const _AvisoCopia();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Tarjeta(
      relleno: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(child: Text(tr('Hace un mes que no guarda una copia de sus datos.'), style: Theme.of(context).textTheme.bodySmall)),
          TextButton(onPressed: () => Armazon.ir(context, Seccion.ajustes), child: Text(tr('Hacerla'))),
          IconButton(tooltip: tr('Recordar dentro de un mes'), onPressed: () => Ambito.prefs(context).poner('copia.aviso', Ambito.de(context).ahora().toIso8601String()), icon: const Icon(Icons.close)),
        ],
      ),
    ),
  );
}

/// El teléfono pide quitar las animaciones: se dice una vez y se ofrece verlas en CIS.
class _AvisoAnimaciones extends StatelessWidget {
  const _AvisoAnimaciones();
  @override
  Widget build(BuildContext context) {
    final prefs = Ambito.prefs(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Tarjeta(
        relleno: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('Su teléfono tiene quitadas las animaciones, quizá por ahorro de batería. En CIS puede verlas igual.')),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(onPressed: () => prefs.ponerSi('animaciones.aviso', true), child: Text(tr('Ahora no'))),
                TextButton(onPressed: () => prefs.ponerSi('animaciones.siempre', true), child: Text(tr('Mostrarlas'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Fondo de tablero, Nieve y las cuatro puertas de la app.
class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    Widget puerta(String texto, String icono, Seccion s, {bool principal = false}) {
      final hijo = Row(mainAxisAlignment: MainAxisAlignment.center, children: [Pixel('iconos/$icono', tamano: principal ? 34 : 28), const SizedBox(width: 12), Flexible(child: Text(texto, style: TextStyle(fontSize: principal ? 19 : 16)))]);
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: principal ? FilledButton(onPressed: () => Armazon.ir(context, s), child: hijo) : OutlinedButton(onPressed: () => Armazon.ir(context, s), child: hijo),
      );
    }

    final prefs = Ambito.prefs(context);
    return FondoPixel(
      child: Pagina(
        ancho: 460,
        centrada: true,
        hijos: [
          const SizedBox(height: 12),
          const Center(child: Nieve('disponible', tamano: 170)),
          if (MediaQueryData.fromView(View.of(context)).disableAnimations && !prefs.si('animaciones.siempre') && !prefs.si('animaciones.aviso')) const _AvisoAnimaciones(),
          const AvisoNovedad(),
          puerta(tr('Hola, Nieve'), 'hablar', Seccion.nieve, principal: true),
          puerta(tr('Entrenar'), 'entrenar', Seccion.entrenar),
          puerta(tr('Analizar'), 'analizar', Seccion.analizar),
          puerta(tr('Libros'), 'libros', Seccion.libro),
          const SizedBox(height: 8),
          ConEntreno(
            construir: (context, e) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (InformeMes.pendiente(e, prefs.leer('informe.visto')) case final m?) ...[
                  Tarjeta(
                    relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Fila(trf('Su informe de {0} está listo', [meses[m.month - 1]]), sub: tr('Qué se repitió y cómo corregirlo'), alPulsar: () => Puertas.informe(context, mes: m)),
                  ),
                  const SizedBox(height: 12),
                ],
                // Un solo punto de partida para quien empieza, hasta que lleve tres paradas.
                if (prefs.si('empieza') && e.superadas.length < 3)
                  Tarjeta(
                    relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Fila(tr('Empiece aquí: El Camino'), sub: tr('Desde el tablero y sus casillas, paso a paso'), alPulsar: () => Puertas.camino(context)),
                  )
                else
                  TarjetaHoy(e),
                const SizedBox(height: 12),
                Tarjeta(relleno: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), alPulsar: () => Armazon.ir(context, Seccion.progreso), child: SuPieza(e)),
                if (e.tocaCopia(ultima: prefs.leer('copia.ultima'), aviso: prefs.leer('copia.aviso'))) const _AvisoCopia(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
