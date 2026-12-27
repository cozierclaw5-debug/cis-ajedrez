import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../nieve/ingles.dart';
import '../idioma/idioma.dart';
import '../ajedrez/notacion.dart';
import '../app.dart';
import '../camara/esquinas.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';

String get avisoTrampas => tr('Este modo es solo para estudiar y para sus partidas contra Nieve. Usar la ayuda de un motor en una partida contra otra persona es hacer trampa: puede costarle la partida, una sanción o su cuenta. La aplicación no puede saber contra quién juega; la responsabilidad es suya.');

/// Pide aceptar el aviso y abre la vista de cámara.
Future<void> abrirCamara(BuildContext context) async {
  final si = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.gavel_outlined, size: 40),
      title: Text(tr('No sirve para hacer trampas')),
      content: Text(avisoTrampas),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Volver'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Entiendo'))),
      ],
    ),
  );
  if (si == true && context.mounted) await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaCamara()));
}

/// Prueba de la cámara: se marcan las cuatro esquinas y la flecha del motor se dibuja sobre el tablero del video.
/// Las jugadas se anotan a mano; la app todavía no reconoce las piezas. No graba video ni sonido.
class PantallaCamara extends StatefulWidget {
  const PantallaCamara({super.key});
  @override
  State<PantallaCamara> createState() => _PantallaCamaraState();
}

class _PantallaCamaraState extends State<PantallaCamara> with SingleTickerProviderStateMixin {
  late final _motor = Ambito.motor(context);
  late final _brillo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AppLifecycleListener _ciclo;
  CameraController? _camara;
  String? _error;
  final _esquinas = <Offset>[];
  final _jugadas = <Position>[Chess.initial];
  NormalMove? _mejor;
  var _consulta = 0, _abriendo = false, _giro = 0;
  var _oculta = false, _congelada = false;
  String? _falloMotor;

  @override
  void initState() {
    super.initState();
    // La cámara se suelta al salir de la app.
    _ciclo = AppLifecycleListener(
      onInactive: () {
        _oculta = true;
        _cerrar();
      },
      onResume: () {
        _oculta = false;
        _abrir();
      },
    );
    _abrir();
    _pensar();
  }

  Future<void> _abrir() async {
    if (_abriendo || _camara != null) return;
    _abriendo = true;
    CameraController? nueva;
    try {
      if (!Platform.isAndroid) {
        _error = tr('La cámara funciona por ahora solo en el celular.');
        return;
      }
      final lista = await availableCameras();
      final c = nueva = CameraController(lista.firstWhere((x) => x.lensDirection == CameraLensDirection.back, orElse: () => lista.first), ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      // Fija la orientación para que las esquinas sigan en su sitio.
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp);
      if (!mounted || _oculta) return await c.dispose();
      _camara = c;
      _error = null;
      _brillo.repeat(reverse: true);
    } catch (e) {
      await nueva?.dispose();
      _error = trf('No se pudo abrir la cámara. Revise el permiso de cámara en los ajustes del celular. ({0})', [e]);
    } finally {
      _abriendo = false;
      if (mounted) setState(() {});
    }
  }

  void _cerrar() {
    final c = _camara;
    if (c == null) return;
    _brillo.stop();
    setState(() {
      _camara = null;
      _esquinas.clear();
      _giro = 0;
      _congelada = false;
    });
    c.dispose();
  }

  Future<void> _pensar() async {
    final n = ++_consulta, p = _jugadas.last;
    setState(() {
      _mejor = null;
      _falloMotor = null;
    });
    if (p.isGameOver) return;
    try {
      final l = (await _motor.consultar(p, tiempo: const Duration(seconds: 1)).timeout(const Duration(seconds: 8))).lineas;
      if (mounted && n == _consulta && l.isNotEmpty) setState(() => _mejor = leerUci(p, l.first.jugadas.first));
    } catch (e) {
      if (e is TimeoutException) _motor.reiniciarMotor();
      if (mounted && n == _consulta) setState(() => _falloMotor = trf('El motor no contestó. ({0})', [e]));
    }
  }

  @override
  void dispose() {
    _consulta++;
    _ciclo.dispose();
    _camara?.dispose();
    _brillo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), c = _camara, p = _jugadas.last, mejor = _mejor;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Vista con flechas'))),
      body: Pagina(
        ancho: 620,
        hijos: [
          Semantics(
            liveRegion: true,
            child: Text(
              _error ?? _falloMotor ?? (_esquinas.length < 4 ? trf('Fije el celular. Toque las cuatro esquinas exteriores del tablero ({0} de 4), en cualquier orden.', [_esquinas.length]) : (p.isGameOver ? tr('La partida ha terminado.') : mejor == null ? tr('Pensando…') : trf('La flecha marca {0}.', [sanIdioma(p, mejor)]))),
              style: t.textTheme.titleMedium,
            ),
          ),
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(tr('No reconoce las piezas: empiece desde la posición inicial y repita cada jugada en el tablero de abajo.'))),
          if (_error != null && Platform.isAndroid) TextButton.icon(onPressed: () {
            setState(() => _error = null);
            _abrir();
          }, icon: const Icon(Icons.videocam_outlined), label: Text(tr('Volver a abrir la cámara'))),
          if (_falloMotor != null) TextButton.icon(onPressed: _pensar, icon: const Icon(Icons.refresh), label: Text(tr('Volver a intentar'))),
          if (mejor != null && _esquinas.length == 4) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Nieve: ${explicarJugadaIdioma(p, mejor)}')),
          const SizedBox(height: 10),
          if (c != null)
            // Más bajo que la pantalla, para que el texto y el tablero sigan a la vista.
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .38),
                child: CameraPreview(
              c,
              child: LayoutBuilder(
                builder: (context, caja) {
                  final tam = caja.biggest;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: _esquinas.length >= 4
                        ? null
                        : (d) {
                            setState(() => _esquinas.add(Offset(d.localPosition.dx / tam.width, d.localPosition.dy / tam.height)));
                            if (_esquinas.length == 4 && ordenar(_esquinas) == null) {
                              setState(_esquinas.clear);
                              avisar(context, tr('Esas cuatro esquinas no forman un tablero. Tóquelas otra vez.'));
                            }
                          },
                    child: CustomPaint(size: tam, painter: Holograma(ordenar(_esquinas, _giro) ?? _esquinas, mejor, _brillo)),
                  );
                },
              ),
            ),
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: c == null
                    ? null
                    : () async {
                        _congelada ? await c.resumePreview() : await c.pausePreview();
                        if (mounted) setState(() => _congelada = !_congelada);
                      },
                icon: Icon(_congelada ? Icons.play_arrow : Icons.pause),
                label: Text(tr(_congelada ? 'Ver en vivo' : 'Congelar imagen')),
              ),
              OutlinedButton.icon(onPressed: _esquinas.length < 4 ? null : () => setState(() => _giro++), icon: const Icon(Icons.rotate_right), label: Text(tr('Girar tablero'))),
              OutlinedButton.icon(onPressed: _esquinas.isEmpty ? null : () => setState(() {
                _esquinas.clear();
                _giro = 0;
              }), icon: const Icon(Icons.crop_free), label: Text(tr('Marcar esquinas otra vez'))),
              OutlinedButton.icon(
                onPressed: _jugadas.length < 2
                    ? null
                    : () {
                        setState(_jugadas.removeLast);
                        _pensar();
                      },
                icon: const Icon(Icons.undo),
                label: Text(tr('Deshacer jugada')),
              ),
            ],
          ),
          if (Ambito.nieve(context).partida.posicion.fen case final fen when fen != Chess.initial.fen && fen != _jugadas.first.fen)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _jugadas
                      ..clear()
                      ..add(Ambito.nieve(context).partida.posicion);
                  });
                  _pensar();
                },
                icon: const Icon(Icons.download),
                label: Text(tr('Empezar desde la posición del analizador')),
              ),
            ),
          const SizedBox(height: 12),
          // La jugada se repite junto al tablero: el texto de arriba queda fuera de la vista.
          if (mejor != null && _esquinas.length == 4) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(trf('La flecha marca {0}.', [sanIdioma(p, mejor)]), style: Theme.of(context).textTheme.titleMedium)),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Tablero(
                posicion: p,
                alMover: (op) {
                  // Al coronar, se toma la dama.
                  setState(() => _jugadas.add(p.play(op.firstWhere((m) => m.promotion == null || m.promotion == Role.queen))));
                  _pensar();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rejilla luminosa sobre el tablero del video y flecha de la mejor jugada.
class Holograma extends CustomPainter {
  Holograma(this.esquinas, this.jugada, this.brillo) : super(repaint: brillo);
  final List<Offset> esquinas;
  final NormalMove? jugada;
  final Animation<double> brillo;
  static const _luz = Color(0xff5ff2ff);

  @override
  void paint(Canvas canvas, Size size) {
    // Nada se pinta fuera del video.
    canvas.clipRect(Offset.zero & size);
    final puntos = [for (final e in esquinas) Offset(e.dx * size.width, e.dy * size.height)];
    for (final o in puntos) {
      canvas.drawCircle(o, 6, Paint()..color = _luz);
    }
    if (puntos.length < 4) return;
    final v = Perspectiva(puntos);
    for (final (i, nombre) in const [(0, 'a1'), (1, 'h1')]) {
      (TextPainter(text: TextSpan(text: nombre, style: const TextStyle(color: _luz, fontSize: 16, fontWeight: FontWeight.w800, backgroundColor: Colors.black87)), textDirection: TextDirection.ltr)..layout()).paint(canvas, puntos[i] + const Offset(-8, 6));
    }
    final fino = Paint()
      ..color = _luz.withValues(alpha: .25 + (jugada == null ? .25 * brillo.value : .2))
      ..strokeWidth = 1.5;
    for (var i = 0.0; i <= 8; i++) {
      canvas.drawLine(v.punto(i, 0), v.punto(i, 8), fino);
      canvas.drawLine(v.punto(0, i), v.punto(8, i), fino);
    }
    final m = jugada;
    if (m == null) return;
    Offset centro(Square s) => v.punto(s.file.value + .5, s.rank.value + .5);
    final a = centro(m.from), b = centro(m.to), d = (b - a) / max((b - a).distance, 1);
    final ancho = min((v.punto(4, 4) - v.punto(5, 4)).distance * .14, size.shortestSide * .02);
    final n = Offset(-d.dy, d.dx), base = b - d * ancho * 2.4;
    final punta = Path()..addPolygon([b, base + n * ancho * 1.6, base - n * ancho * 1.6], true);
    for (final (grueso, alfa, desenfoque) in [(1.8, .3, 4.0), (1.0, .95, 0.0)]) {
      final luz = Paint()
        ..color = _luz.withValues(alpha: alfa)
        ..maskFilter = desenfoque == 0 ? null : MaskFilter.blur(BlurStyle.normal, desenfoque);
      canvas.drawLine(a, base, luz
        ..strokeWidth = ancho * grueso
        ..strokeCap = StrokeCap.round);
      canvas.drawPath(punta, luz);
      canvas.drawCircle(a, ancho * grueso, luz);
    }
  }

  @override
  bool shouldRepaint(Holograma o) => true;
}
