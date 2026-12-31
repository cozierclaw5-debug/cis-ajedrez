import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'ajedrez/analizador.dart';
import 'cuenta/cuenta.dart';
import 'cuenta/cupo.dart';
import 'datos/preferencias.dart';
import 'datos/repositorio.dart';
import 'mando.dart';
import 'nieve/asistente.dart';
import 'nieve/audiolibro.dart';
import 'nieve/estudio.dart';
import 'idioma/idioma.dart';
import 'pantallas/armazon.dart';
import 'pantallas/bienvenida.dart';
import 'pantallas/enlaces.dart';
import 'pantallas/llamada.dart';
import 'ui/recorrido.dart';
import 'ui/comunes.dart';
import 'ui/pixel.dart';
import 'ui/tema.dart';

final _capitulos = [for (var n = 1; n <= 49; n++) 'volumen-${n < 15 ? 1 : n < 26 ? 2 : n < 36 ? 3 : 4}-capitulo-${'$n'.padLeft(2, '0')}'];

/// Da acceso al repositorio y al cambio de sección desde cualquier pantalla.
class Ambito extends InheritedWidget {
  const Ambito({super.key, required this.repo, required this.analizador, required this.asistente, required this.preferencias, required this.mando, required this.cuentaPersona, this.cupoPersona, this.audio, required super.child});
  final Repositorio repo;
  final Analizador analizador;
  final Asistente asistente;
  final Preferencias preferencias;
  final Mando mando;
  final Cuenta cuentaPersona;
  final Cupo? cupoPersona;
  final Audiolibro? audio;
  static Audiolibro audiolibro(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.audio!;
  static Cupo cupo(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.cupoPersona!;
  static Cuenta cuenta(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.cuentaPersona;
  static Repositorio de(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.repo;
  static Analizador motor(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.analizador;
  static Preferencias prefs(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.preferencias;
  static Mando mandoDe(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.mando;
  static Asistente nieve(BuildContext c) => c.getInheritedWidgetOfExactType<Ambito>()!.asistente;
  @override
  bool updateShouldNotify(Ambito a) => a.repo != repo || a.analizador != analizador || a.asistente != asistente;
}

class Cis extends StatefulWidget {
  const Cis({super.key, required this.repositorio, this.tema, this.analizador, this.cuenta, this.bienvenida = false});
  final Repositorio repositorio;

  /// Si es nulo, manda el ajuste de la persona.
  final ThemeMode? tema;

  /// Las pruebas pasan uno con un motor simulado.
  final Analizador? analizador;

  /// Las pruebas pasan una con un servidor local.
  final Cuenta? cuenta;

  /// Muestra la bienvenida hasta que se haga o se salte.
  final bool bienvenida;
  @override
  State<Cis> createState() => _CisState();
}

class _CisState extends State<Cis> {
  late final _preferencias = Preferencias(widget.repositorio.db);
  final _mando = Mando();
  late final _cuenta = widget.cuenta ?? Cuenta(carpeta: getApplicationSupportDirectory);
  Set<int>? _volumenes;
  late Future<void> _carga = _cargar();
  late final _analizador = widget.analizador ?? Analizador();
  late final _cupo = Cupo(_cuenta, _preferencias, widget.repositorio.ahora);
  late final _asistente = Asistente(widget.repositorio, _analizador)..cupo = _cupo..audiolibro = _audiolibro..cuenta = _cuenta;
  late final _audiolibro = Audiolibro(widget.repositorio, _preferencias);
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _cuenta.addListener(_planCambiado);
    if (Platform.isAndroid) unawaited(_enlaces.empezar());
    _analizador.permiso = _cupo.pedirAnalisis;
    _ciclo = AppLifecycleListener(
      onHide: () {
        // En el teléfono no se gasta batería con la app en segundo plano.
        if (Theme.of(context).platform == TargetPlatform.android) _analizador.detener();
      },
    );
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _cuenta.removeListener(_planCambiado);
    if (Platform.isAndroid) _enlaces.cerrar();
    if (_audiolibro.abierto) unawaited(_audiolibro.parar());
    _audiolibro.dispose();
    _cupo.dispose();
    if (widget.cuenta == null) _cuenta.dispose();
    _asistente.dispose();
    _mando.dispose();
    _preferencias.dispose();
    _analizador.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    await _preferencias.cargar();
    await _cuenta.cargar();
    // La versión con planes solo lleva dentro el volumen I.
    for (final c in _capitulos.where((c) => !_cuenta.activa || c.startsWith('volumen-1'))) {
      final b = await rootBundle.load('assets/libro/$c.json');
      await widget.repositorio.cargarLibro(utf8.decode(b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes)));
    }
    if (_cuenta.activa) {
      await _abrirVolumenes();
      unawaited(_cuenta.actualizar().catchError((_) {})); // Sin conexión se sigue con lo que se sabía.
    }
  }

  /// Muestra los volúmenes del plan y oculta los demás.
  Future<void> _abrirVolumenes() async {
    final v = _cuenta.volumenes!;
    if (v.length > 1) {
      for (final n in _cuenta.capitulosBajados) {
        await widget.repositorio.cargarLibro(await _cuenta.archivo(n).readAsString());
      }
    }
    widget.repositorio.abiertos = v;
    Estudio.extra = (archivo) async => v.length > 1 ? _cuenta.archivo(archivo).readAsString() : null;
    if (mounted) setState(() => _volumenes = v);
  }

  /// Un código impreso puede llegar antes de que la app esté lista: se abre cuando ya hay pantalla.
  late final _enlaces = Enlaces((d) {
    unawaited(_carga.then((_) => WidgetsBinding.instance.endOfFrame).then((_) {
      final c = _mando.navegador.currentState?.overlay?.context;
      if (c != null && c.mounted && !(widget.bienvenida && !_preferencias.si('bienvenida'))) unawaited(abrirDestino(c, d));
    }));
  });

  void _planCambiado() {
    if (_volumenes != null && !setEquals(_volumenes, _cuenta.volumenes)) unawaited(_abrirVolumenes());
  }

  @override
  Widget build(BuildContext context) => Ambito(
    repo: widget.repositorio,
    analizador: _analizador,
    asistente: _asistente,
    preferencias: _preferencias,
    mando: _mando,
    cuentaPersona: _cuenta,
    cupoPersona: _cupo,
    audio: _audiolibro,
    child: ListenableBuilder(
      listenable: _preferencias,
      builder: (context, _) => MaterialApp(
        // Al cambiar de idioma se vuelven a construir todas las pantallas.
        key: ValueKey(ingles = _preferencias.leer('idioma') == 'en'),
        navigatorKey: _mando.navegador,
        // La persona puede pedir que CIS se mueva aunque el teléfono tenga quitadas las animaciones.
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: MediaQuery.disableAnimationsOf(context) && !_preferencias.si('animaciones.siempre')),
          child: CapaNieve(child: hijo!),
        ),
        title: tr('CIS: ajedrez con Nieve'),
        debugShowCheckedModeBanner: false,
        theme: tema(Brightness.light, _preferencias.estilo),
        darkTheme: tema(Brightness.dark, _preferencias.estilo),
        themeMode:
            widget.tema ??
            switch (_preferencias.luz) {
              Luz.dia => ThemeMode.light,
              Luz.noche => ThemeMode.dark,
              Luz.sistema => ThemeMode.system,
            },
        home: FutureBuilder(
          future: _carga,
          builder: (context, s) {
            if (s.hasError) {
              return Scaffold(
                body: Vacio(
                  estado: 'sin',
                  titulo: tr('No se pudo abrir la base de datos'),
                  texto: trf('Sus datos no se han borrado. Cierre otras ventanas de CIS y vuelva a intentarlo.\n\n{0}', [s.error]),
                  accion: FilledButton(onPressed: () => setState(() => _carga = _cargar()), child: Text(tr('Reintentar'))),
                ),
              );
            }
            if (s.connectionState != ConnectionState.done) return const _Portada();
            if (widget.bienvenida && !_preferencias.si('bienvenida')) return const PantallaBienvenida();
            // Las pruebas abren la app sin bienvenida; a ellas no se les cruza el recorrido.
            return KeyedSubtree(key: ValueKey(_volumenes?.length), child: widget.bienvenida ? const Recorrido(child: Armazon()) : const Armazon());
          },
        ),
      ),
    ),
  );
}

/// Lo primero que se ve, mientras se abre el libro.
class _Portada extends StatelessWidget {
  const _Portada();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: FondoPixel(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Pixel('nieve/sprite', tamano: 220, texto: 'Nieve'),
              Tarjeta(
                relleno: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text('CIS', style: Theme.of(context).textTheme.displaySmall), Text(tr('Ajedrez con Nieve'))],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
