import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/juego.dart';
import '../app.dart';
import '../camara/lector.dart';
import '../camara/pantalla_despierta.dart';
import '../camara/partida_real.dart';
import '../camara/rastreo.dart';
import '../camara/yuv.dart';
import '../idioma/idioma.dart';
import '../nieve/ingles.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';
import 'analizar.dart';
import 'camara.dart';

/// Jugar contra Nieve en su propio tablero, con el celular fijo mirándolo.
class PantallaTableroReal extends StatefulWidget {
  const PantallaTableroReal({super.key});
  @override
  State<PantallaTableroReal> createState() => _PantallaTableroRealState();
}

class _PantallaTableroRealState extends State<PantallaTableroReal> with SingleTickerProviderStateMixin {
  late final _motor = Ambito.motor(context);
  late final _brillo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AppLifecycleListener _ciclo;
  var _color = Side.white;
  var _nivel = Nivel.siesta;
  CameraController? _camara;
  ModeloTflite? _modelo;
  Rastreador? _rastreador;
  PartidaReal? _juego;
  final _reloj = Stopwatch();
  var _ocupado = false, _abriendo = false, _ultimo = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onHide: _soltarCamara, onShow: () {
      if (_juego != null) _abrirCamara();
    });
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _soltarCamara();
    _juego = null;
    // Si hay un cuadro a medias, lo cierra quien lo está leyendo.
    if (!_ocupado) _cerrarLector();
    _brillo.dispose();
    super.dispose();
  }

  void _cerrarLector() {
    _rastreador?.cerrar();
    _rastreador = null;
    _modelo?.cerrar();
    _modelo = null;
  }

  void _soltarCamara() {
    final c = _camara;
    _camara = null;
    _brillo.stop();
    mantenerDespierta(false);
    c?.dispose();
  }

  Future<void> _empezar() async {
    try {
      _modelo = await ModeloTflite.abrir();
      if (!mounted) return _cerrarLector();
      final r = _rastreador = Rastreador(_modelo!, lado: _color == Side.white ? 0 : 1);
      _juego = PartidaReal(r, persona: _color, responder: (p) => _motor.responder(p, _nivel));
      _reloj.start();
      setState(() => _error = null);
      await _abrirCamara();
      await _juego?.moverNieve();
      if (mounted) setState(() {});
    } catch (e) {
      _juego = null;
      _cerrarLector();
      if (mounted) setState(() => _error = trf('No se pudo empezar. ({0})', [e]));
    }
  }

  Future<void> _abrirCamara() async {
    if (_abriendo || _camara != null) return;
    _abriendo = true;
    CameraController? nueva;
    try {
      final lista = await availableCameras();
      final detras = lista.firstWhere((x) => x.lensDirection == CameraLensDirection.back, orElse: () => lista.first);
      final c = nueva = CameraController(detras, ResolutionPreset.high, enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);
      await c.initialize();
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp);
      if (!mounted || _juego == null) return await c.dispose();
      await c.startImageStream((i) => _llega(i, detras.sensorOrientation));
      _camara = c;
      _brillo.repeat(reverse: true);
      mantenerDespierta(true);
      setState(() => _error = null);
    } catch (e) {
      await nueva?.dispose();
      if (mounted) setState(() => _error = trf('No se pudo abrir la cámara. Revise el permiso de cámara en los ajustes del celular. ({0})', [e]));
    } finally {
      _abriendo = false;
    }
  }

  /// Un cuadro cada medio segundo; los que llegan mientras se lee otro se descartan.
  Future<void> _llega(CameraImage i, int giro) async {
    final juego = _juego, ahora = _reloj.elapsedMilliseconds;
    if (juego == null || _ocupado || ahora - _ultimo < 500 || i.planes.length < 3) return;
    _ocupado = true;
    _ultimo = ahora;
    try {
      final [y, u, v] = i.planes;
      final f = yuvARgba(ancho: i.width, alto: i.height, y: y.bytes, u: u.bytes, v: v.bytes, filaY: y.bytesPerRow, filaUv: u.bytesPerRow, pasoUv: u.bytesPerPixel ?? 1, giro: giro);
      final lista = Completer<ui.Image>();
      ui.decodeImageFromPixels(f.rgba, f.ancho, f.alto, ui.PixelFormat.rgba8888, lista.complete);
      final imagen = await lista.future;
      await juego.cuadro(imagen, Duration(milliseconds: ahora));
      imagen.dispose();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = trf('No se pudo leer el tablero. ({0})', [e]));
    } finally {
      _ocupado = false;
      if (!mounted) _cerrarLector();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), j = _juego, c = _camara;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Jugar en su tablero'))),
      body: Pagina(
        ancho: 620,
        hijos: [
          if (j == null) ..._antes(t) else ..._durante(t, j, c),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: TextStyle(color: t.colorScheme.error))),
        ],
      ),
    );
  }

  List<Widget> _antes(ThemeData t) => [
    Text(avisoTrampas, style: t.textTheme.bodySmall),
    const SizedBox(height: 8),
    Text(tr('Arme la posición inicial y fije el celular mirando el tablero entero, desde arriba y algo de lado. Usted mueve sus piezas; la flecha le indica qué mover por Nieve.')),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in Side.values) ChoiceChip(label: Text(tr(s == Side.white ? 'Juego con blancas' : 'Juego con negras')), selected: _color == s, onSelected: (_) => setState(() => _color = s)),
      ],
    ),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final n in Nivel.values) ChoiceChip(label: Text(n.texto), selected: _nivel == n, onSelected: (_) => setState(() => _nivel = n)),
      ],
    ),
    const SizedBox(height: 12),
    FilledButton.icon(onPressed: _empezar, icon: const Icon(Icons.videocam_outlined), label: Text(tr('Empezar'))),
  ];

  List<Widget> _durante(ThemeData t, PartidaReal j, CameraController? c) {
    final p = j.partida.posicion, m = j.porMover, d = j.rastreador.desajuste, esquinas = j.rastreador.esquinas;
    final antes = m == null ? null : j.partida.posiciones[j.partida.jugadas.length - 1];
    final texto = m != null
        ? trf('Juego {0}. Mueva mi pieza en el tablero.', [sanIdioma(antes!, m)])
        : p.isGameOver
        ? tr('La partida ha terminado.')
        : esquinas == null
        ? tr('Buscando el tablero…')
        : j.leToca
        ? tr('Le toca. Mueva en su tablero.')
        : tr('Pensando…');
    return [
      Semantics(liveRegion: true, child: Text(texto, style: t.textTheme.titleLarge)),
      if (d != null) Text(trf('El tablero no coincide con la partida: revise {0}.', [d.casillas.join(', ')]), style: TextStyle(color: t.colorScheme.error)),
      const SizedBox(height: 8),
      if (c != null)
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .45),
            child: CameraPreview(
              c,
              child: LayoutBuilder(builder: (context, caja) => CustomPaint(size: caja.biggest, painter: Holograma(esquinas ?? const [], m, _brillo))),
            ),
          ),
        ),
      const SizedBox(height: 8),
      Text(tr('Compruebe aquí que anoté bien su jugada.')),
      Align(alignment: Alignment.centerLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: Tablero(posicion: p, ultima: j.partida.ultima, girado: _color == Side.black, mudo: true))),
      Text(j.partida.textos.join(' ')),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(onPressed: j.partida.jugadas.isEmpty ? null : () => setState(j.deshacer), icon: const Icon(Icons.undo), label: Text(tr('Leyó mal: deshacer'))),
          OutlinedButton.icon(onPressed: j.partida.jugadas.isEmpty ? null : () => abrirAnalisis(context, j.partida.copia(indice: 0), repasar: true), icon: const Icon(Icons.analytics_outlined), label: Text(tr('Terminar y analizar'))),
        ],
      ),
    ];
  }
}

/// La pantalla solo sirve donde hay cámara y lector.
bool get hayTableroReal => Platform.isAndroid;
