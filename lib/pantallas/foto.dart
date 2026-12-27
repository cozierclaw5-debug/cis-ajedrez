import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ajedrez/explicacion.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../camara/lector.dart';
import '../idioma/idioma.dart';
import '../nieve/ingles.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';
import 'armazon.dart';
import 'camara.dart';

/// Foto del tablero → posición, que la persona revisa → la jugada de Stockfish.
class PantallaFoto extends StatefulWidget {
  const PantallaFoto({super.key, this.inicial});

  /// Para las pruebas: empieza con una lectura ya hecha.
  final LecturaFoto? inicial;
  @override
  State<PantallaFoto> createState() => _PantallaFotoState();
}

class _PantallaFotoState extends State<PantallaFoto> {
  late final _motor = Ambito.motor(context);
  late var _lectura = widget.inicial;
  var _blancas = true, _ocupada = false, _consulta = 0;
  String? _aviso;
  NormalMove? _mejor;
  /// La última foto leída, por si la persona quiere guardarla como ejemplo.
  Uint8List? _bytes;

  @override
  void dispose() {
    _consulta++;
    super.dispose();
  }

  /// Cualquier cambio en la posición borra la jugada anterior.
  void _cambiar(VoidCallback f) => setState(() {
    f();
    _consulta++;
    _mejor = null;
    _aviso = null;
    _ocupada = false;
  });

  Future<void> _leer(Future<String?> Function() elegir, {bool borrar = false}) async {
    String? ruta;
    try {
      ruta = await elegir();
    } catch (e) {
      if (mounted) setState(() => _aviso = trf('No se pudo abrir la foto. ({0})', [e]));
      return;
    }
    if (ruta == null || !mounted) return;
    _cambiar(() => _lectura = null);
    setState(() => _ocupada = true);
    ModeloTablero? modelo;
    try {
      final archivo = File(ruta);
      final bytes = await archivo.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final foto = (await codec.getNextFrame()).image;
      // La foto recién hecha no se guarda; las de la galería no se tocan.
      if (borrar) await archivo.delete();
      // Deja pintar la rueda antes de ocupar el procesador.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      modelo = await ModeloTflite.abrir();
      final l = await leerFoto(foto, modelo);
      foto.dispose();
      if (!mounted) return;
      setState(() {
        _lectura = l;
        _bytes = l == null ? null : bytes;
        _aviso = l == null ? tr('No encuentro el tablero. Haga la foto con el tablero entero, desde arriba y algo de lado, con buena luz.') : null;
      });
    } catch (e) {
      if (mounted) setState(() => _aviso = trf('No se pudo leer la foto. ({0})', [e]));
    } finally {
      modelo?.cerrar();
      if (mounted) setState(() => _ocupada = false);
    }
  }

  /// El nombre del archivo lleva la posición: así sirve para entrenar un lector propio.
  Future<void> _guardarEjemplo() async {
    final nombre = 'tablero_${fenDe(_lectura!.casillas, blancas: _blancas).split(' ').first.replaceAll('/', '-')}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    try {
      await FilePicker.saveFile(fileName: nombre, bytes: _bytes!, mimeType: 'image/jpeg');
    } catch (e) {
      if (mounted) setState(() => _aviso = trf('No se pudo guardar la foto. ({0})', [e]));
    }
  }

  Future<String?> _hacerFoto() => Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const _Disparador()));

  Future<String?> _deLaGaleria() async => (await FilePicker.pickFile(type: FileType.image))?.path;

  Future<void> _editar(Square s) async {
    final i = (7 - s.rank) * 8 + s.file, l = _lectura!;
    const nombres = {'K': 'Rey', 'Q': 'Dama', 'R': 'Torre', 'B': 'Alfil', 'N': 'Caballo', 'P': 'Peón'};
    final elegida = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(trf('¿Qué hay en {0}?', [s.name]), style: Theme.of(c).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final blanca in [true, false])
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    for (final e in nombres.entries)
                      ActionChip(label: Text('${tr(e.value)} ${blanca ? '○' : '●'}', semanticsLabel: '${tr(e.value)} ${tr(blanca ? 'blanco' : 'negro')}'), onPressed: () => Navigator.pop(c, blanca ? e.key : e.key.toLowerCase())),
                  ],
                ),
              TextButton(onPressed: () => Navigator.pop(c, ''), child: Text(tr('Casilla vacía'))),
            ],
          ),
        ),
      ),
    );
    if (elegida == null || !mounted) return;
    _cambiar(() => _lectura = (casillas: [...l.casillas]..[i] = elegida.isEmpty ? null : elegida, dudosas: {...l.dudosas}..remove(i)));
  }

  Future<void> _resolver() async {
    final r = posicionDe(_lectura!.casillas, blancas: _blancas);
    final p = r.posicion;
    if (p == null) return setState(() => _aviso = r.falla);
    if (p.isGameOver) return setState(() => _aviso = tr('En esa posición la partida ya terminó.'));
    final n = ++_consulta;
    setState(() {
      _ocupada = true;
      _aviso = null;
    });
    try {
      final l = (await _motor.consultar(p, tiempo: const Duration(seconds: 2)).timeout(const Duration(seconds: 10))).lineas;
      if (mounted && n == _consulta && l.isNotEmpty) setState(() => _mejor = leerUci(p, l.first.jugadas.first));
    } catch (e) {
      if (e is TimeoutException) _motor.reiniciarMotor();
      if (mounted && n == _consulta) setState(() => _aviso = trf('El motor no contestó. ({0})', [e]));
    } finally {
      if (mounted && n == _consulta) setState(() => _ocupada = false);
    }
  }

  void _analizar(Position p) {
    final mando = Ambito.mandoDe(context);
    _motor.abrir(Partida(inicial: p, titulo: tr('Foto del tablero')));
    Navigator.popUntil(context, (r) => r.isFirst);
    mando.ir(Seccion.analizar);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), l = _lectura, mejor = _mejor;
    final posicion = l == null ? null : posicionDe(l.casillas, blancas: _blancas).posicion;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Foto del tablero'))),
      body: Pagina(
        hijos: [
          Text(avisoTrampas, style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (Platform.isAndroid) FilledButton.icon(onPressed: _ocupada ? null : () => _leer(_hacerFoto, borrar: true), icon: const Icon(Icons.photo_camera_outlined), label: Text(tr('Tomar foto'))),
              OutlinedButton.icon(onPressed: _ocupada ? null : () => _leer(_deLaGaleria), icon: const Icon(Icons.image_outlined), label: Text(tr('Elegir una foto'))),
            ],
          ),
          if (_ocupada) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
          if (_aviso != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(_aviso!, style: TextStyle(color: t.colorScheme.error))),
          if (l != null) ...[
            const SizedBox(height: 8),
            Text(tr('Compare con su tablero. Toque una casilla para corregirla.')),
            if (l.dudosas.isNotEmpty) Text(tr('Las casillas marcadas son las menos seguras.')),
            const SizedBox(height: 8),
            _TableroLibre(lectura: l, mejor: mejor, posicion: posicion, alTocar: _editar),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final b in [true, false]) ChoiceChip(label: Text(tr(b ? 'Juegan blancas' : 'Juegan negras')), selected: _blancas == b, onSelected: (_) => _cambiar(() => _blancas = b)),
                TextButton.icon(onPressed: () => _cambiar(() => _lectura = girar(l)), icon: const Icon(Icons.rotate_right), label: Text(tr('Girar el tablero'))),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _ocupada ? null : _resolver, child: Text(tr('Ver qué jugar'))),
            if (_bytes != null) ...[
              TextButton.icon(onPressed: _guardarEjemplo, icon: const Icon(Icons.save_alt), label: Text(tr('Guardar esta foto como ejemplo'))),
              Text(tr('Corrija primero todas las casillas. Se guarda solo donde usted elija.'), style: t.textTheme.bodySmall),
            ],
            if (mejor != null && posicion != null) ...[
              const SizedBox(height: 8),
              Text(trf('Juegue {0}.', [sanIdioma(posicion, mejor)]), style: t.textTheme.titleLarge),
              Text(explicarJugada(posicion, mejor)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => _analizar(posicion), child: Text(tr('Abrir en el analizador con Nieve'))),
            ],
          ],
        ],
      ),
    );
  }
}

/// Tablero que admite cualquier colocación, también las que no pueden darse.
class _TableroLibre extends StatelessWidget {
  const _TableroLibre({required this.lectura, required this.mejor, required this.posicion, required this.alTocar});
  final LecturaFoto lectura;
  final NormalMove? mejor;
  final Position? posicion;
  final void Function(Square) alTocar;

  @override
  Widget build(BuildContext context) {
    var tablero = Board.empty;
    for (var i = 0; i < 64; i++) {
      final p = lectura.casillas[i];
      if (p != null) tablero = tablero.setPieceAt(Square((7 - i ~/ 8) * 8 + i % 8), Piece.fromChar(p)!);
    }
    final dibujo = Chess(board: tablero, turn: Side.white, castles: Castles.empty, halfmoves: 0, fullmoves: 1);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final lado = c.maxWidth / 8;
                alTocar(Square((7 - (d.localPosition.dy ~/ lado).clamp(0, 7)) * 8 + (d.localPosition.dx ~/ lado).clamp(0, 7)));
              },
              child: IgnorePointer(
                child: Tablero(
                  posicion: dibujo,
                  mudo: true,
                  marcas: {for (final i in lectura.dudosas) Square((7 - i ~/ 8) * 8 + i % 8): Colors.orange.withValues(alpha: .6)},
                  ultima: posicion == null ? null : mejor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La cámara solo para hacer una foto.
class _Disparador extends StatefulWidget {
  const _Disparador();
  @override
  State<_Disparador> createState() => _DisparadorState();
}

class _DisparadorState extends State<_Disparador> {
  CameraController? _camara;
  String? _error;
  var _disparando = false;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Al salir de la app se cierra la cámara.
    _ciclo = AppLifecycleListener(onHide: () => Navigator.pop(context));
    _abrir();
  }

  Future<void> _abrir() async {
    CameraController? nueva;
    try {
      final lista = await availableCameras();
      final c = nueva = CameraController(lista.firstWhere((x) => x.lensDirection == CameraLensDirection.back, orElse: () => lista.first), ResolutionPreset.veryHigh, enableAudio: false);
      await c.initialize();
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp);
      if (!mounted) return await c.dispose();
      setState(() => _camara = c);
    } catch (e) {
      await nueva?.dispose();
      if (mounted) setState(() => _error = trf('No se pudo abrir la cámara. Revise el permiso de cámara en los ajustes del celular. ({0})', [e]));
    }
  }

  Future<void> _disparar() async {
    final c = _camara;
    if (c == null || _disparando) return;
    setState(() => _disparando = true);
    try {
      final foto = await c.takePicture();
      if (mounted) Navigator.pop(context, foto.path);
    } catch (e) {
      if (mounted) {
        setState(() {
          _disparando = false;
          _error = trf('No se pudo abrir la foto. ({0})', [e]);
        });
      }
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _camara?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Tomar foto'))),
    body: Center(child: _error != null ? Padding(padding: const EdgeInsets.all(16), child: Text(_error!)) : _camara == null ? const CircularProgressIndicator() : CameraPreview(_camara!)),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    floatingActionButton: _camara == null ? null : FloatingActionButton.large(tooltip: tr('Tomar foto'), onPressed: _disparar, child: const Icon(Icons.photo_camera)),
  );
}
