import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/juego.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../nieve/charla.dart';
import '../nieve/ciegas.dart';
import '../nieve/hablado.dart';
import '../nieve/intencion.dart';
import '../nieve/voz.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';
import 'llamada.dart';

const _noche = Color(0xff0e0b10), _luz = Color(0xffd8cfd4), _azul = Color(0xff4fb0f5);

/// Partida sin ver el tablero, por voz o por escrito. Solo se ven los ojos de Nieve.
class PantallaACiegas extends StatefulWidget {
  const PantallaACiegas({super.key, this.nivel, this.color, this.rival});
  /// Del 1 al 8. Nulo: el 2, suave.
  final int? nivel;

  /// Nulo: se pregunta.
  final Side? color;

  /// Quien contesta. Nulo: Stockfish en un nivel suave.
  final Future<NormalMove> Function(Partida p)? rival;
  @override
  State<PantallaACiegas> createState() => _PantallaACiegasState();
}

class _PantallaACiegasState extends State<PantallaACiegas> implements Mesa {
  late final _repo = Ambito.de(context);
  late final _motor = Ambito.motor(context);
  late final _llamada = CapaNieve.de(context);
  late final _nieve = Ambito.nieve(context);
  late final AppLifecycleListener _ciclo;
  final _reloj = Stopwatch();
  final _c = TextEditingController();
  Voz get _voz => Voz.actual;
  late final _nivel = Nivel.numerado(widget.nivel ?? 2);

  PartidaACiegas? _p;
  DateTime? _inicio;
  StreamSubscription<Oido>? _escucha;
  Timer? _ocultar;
  var _microfono = false, _silencio = false, _oscuro = false, _tablero = false, _guardada = false;
  String _dice = '', _oido = '';
  String? _aviso;

  @override
  void initState() {
    super.initState();
    _nieve.sentarse(this);
    _ciclo = AppLifecycleListener(
      onInactive: () {
        _reloj.stop();
        _callar();
      },
      onResume: () {
        if (_enCurso) _reloj.start();
        _escuchar();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _llamada.ceder(true);
      if (widget.color case final c?) unawaited(_empezar(c));
    });
  }

  @override
  void dispose() {
    _nieve.levantarse(this);
    _ciclo.dispose();
    _ocultar?.cancel();
    _callar();
    _p?.dispose();
    _c.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) => _llamada.ceder(false));
    super.dispose();
  }

  bool get _enCurso => _p != null && _p!.resultado == null;
  bool get _oye => _microfono && _voz.lista;

  @override
  Partida get partida => _p!.partida;
  @override
  Side get persona => _p!.persona;
  @override
  bool get enJuego => _enCurso;
  @override
  void jugar(NormalMove m) => unawaited(_p!.elegir(m));
  @override
  void contarPista() {}
  @override
  void acordarTablas() => _p!.acordarTablas();

  /// A ciegas, la pregunta y el sí los lleva la propia partida.
  @override
  void rendirse() {}

  /// Lo que se dice a Nieve y no es una jugada.
  bool _esCharla(String t) => switch (_nieve.entender(t)) {
    Charlar(:final tema) => tema != null,
    Saber() || PedirTablas() || QuienEstaMejor() || MejorJugada() || Soplar() || Amenazas() => true,
    _ => false,
  };

  Future<String?> _charlar(String t) async => _esCharla(t) ? (await _nieve.decir(t))?.texto : null;

  void _callar() {
    unawaited(_escucha?.cancel());
    _escucha = null;
    unawaited(_voz.callar());
    unawaited(_voz.detener());
  }

  Future<void> _empezar(Side color) async {
    _voz.ajustar(Ambito.prefs(context));
    try {
      await _voz.preparar();
      _microfono = _voz.lista && await _voz.pedirMicrofono();
    } on VozNoDisponible catch (e) {
      _aviso = e.motivo;
    }
    if (!mounted) return;
    if (!_oye) _aviso ??= tr(_voz.disponible ? 'Sin la voz descargada y permiso del micrófono, escriba las jugadas.' : 'En este dispositivo, escriba las jugadas.');
    _p?.dispose();
    setState(() {
      _p = PartidaACiegas(persona: color, rival: widget.rival ?? (p) => _motor.responder(p, _nivel), decir: _decir, charlar: _charlar)..addListener(_cambio);
      _inicio = _repo.ahora();
      _guardada = false;
      _reloj
        ..reset()
        ..start();
    });
    await _p!.empezar();
  }

  void _cambio() {
    if (!mounted) return;
    setState(() {});
    if (_p!.resultado != null) unawaited(_guardar());
  }

  /// Guarda la práctica y, si hubo jugadas, la partida. Solo una vez.
  Future<void> _guardar() async {
    final p = _p!;
    if (_guardada || p.partida.jugadas.isEmpty) return;
    _guardada = true;
    _reloj.stop();
    final nombre = Ambito.prefs(context).nombre;
    final yo = nombre.isEmpty ? 'Usted' : nombre, r = p.resultado ?? '*', blancas = p.persona == Side.white;
    final detalle = jsonEncode({'modo': 'ciegas', 'persona': p.persona.name, 'nivel': _nivel.numero});
    await _repo.guardarPartida(origen: 'nieve', blancas: blancas ? yo : 'Nieve', negras: blancas ? 'Nieve' : yo, resultado: r, partida: p.partida, detalle: detalle);
    await _repo.guardarPractica('ciegas', inicio: _inicio!, tiempo: _reloj.elapsed, detalle: '${p.partida.jugadas.length} jugadas, $r');
  }

  Future<void> _decir(String t) async {
    if (!mounted) return;
    unawaited(_escucha?.cancel());
    setState(() {
      _dice = t;
      _oido = '';
    });
    await _voz.decir(paraVoz(t));
    _escuchar();
  }

  void _escuchar() {
    if (!mounted || !_oye || _silencio || !_enCurso || _p!.pensando || _voz.hablando) return;
    unawaited(_escucha?.cancel());
    _escucha = _voz
        .escuchar(frases: _p!.frases)
        .listen(
          (o) {
            if (o.fin) {
              // La gramática solo conoce jugadas y órdenes: la conversación se oye aparte.
              final charla = (o.gramatica.contains('[unk]') || o.confianza < .7) && _esCharla(o.libre);
              unawaited(_entender(charla ? o.libre : o.gramatica, confianza: charla ? null : o.confianza));
            } else {
              setState(() => _oido = o.gramatica.replaceAll('[unk]', '…'));
            }
          },
          onError: (Object e) => setState(() {
            _aviso = trf('{0} Puede escribir las jugadas.', [e]);
            _microfono = false;
          }),
        );
  }

  Future<void> _entender(String texto, {double? confianza}) async {
    final que = await _p!.oir(texto, confianza: confianza);
    if (!mounted) return;
    switch (que) {
      case PideCiegas.mostrar:
        _mostrar();
      case PideCiegas.oscurecer:
        if (_oye) setState(() => _oscuro = true);
      case PideCiegas.terminar:
        unawaited(_terminar());
      case null:
    }
  }

  void _enviar() {
    final t = _c.text;
    if (t.trim().isEmpty || _p!.pensando) return;
    _c.clear();
    unawaited(_entender(t));
  }

  void _mostrar() {
    _ocultar?.cancel();
    setState(() {
      _oscuro = false;
      _tablero = true;
    });
    _ocultar = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _tablero = false);
    });
  }

  Future<void> _terminar() async {
    setState(() => _oscuro = false);
    if (_enCurso && _p!.partida.jugadas.isNotEmpty) {
      if (!await confirmar(context, titulo: tr('¿Terminar la partida?'), texto: tr('Se guarda hasta la última jugada, sin resultado.'), si: tr('Terminar'))) return;
      await _guardar();
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(onSurface: _luz, onSurfaceVariant: _luz),
      textTheme: Theme.of(context).textTheme.apply(bodyColor: _luz, displayColor: _luz),
    ),
    child: PopScope(
      canPop: !_enCurso || _p!.partida.jugadas.isEmpty,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) unawaited(_terminar());
      },
      child: Scaffold(
        backgroundColor: _noche,
        body: DefaultTextStyle.merge(
          style: const TextStyle(color: _luz),
          child: _oscuro
              ? Semantics(
                  label: tr('Pantalla oscura. Toque para volver.'),
                  button: true,
                  child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => setState(() => _oscuro = false), child: const ColoredBox(color: Colors.black, child: SizedBox.expand())),
                )
              : SafeArea(child: _p == null ? _preguntarColor() : _partida(_p!)),
        ),
      ),
    ),
  );

  Widget _preguntarColor() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const OjosDeNieve(pensando: false),
          const SizedBox(height: 24),
          Text(tr('Jugar a ciegas'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: _luz)),
          const SizedBox(height: 8),
          Text(tr('Usted imagina el tablero y dice o escribe las jugadas. Yo le digo las mías. ¿Con qué piezas quiere jugar?'), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final (t, s) in [(tr('Blancas'), Side.white), (tr('Negras'), Side.black), (tr('Al azar'), null)]) OutlinedButton(onPressed: () => _empezar(s ?? Side.values[Random().nextInt(2)]), child: Text(t)),
            ],
          ),
          TextButton(style: _claro, onPressed: () => Navigator.pop(context), child: Text(tr('Volver'))),
        ],
      ),
    ),
  );

  ButtonStyle get _claro => TextButton.styleFrom(foregroundColor: _luz);

  Widget _partida(PartidaACiegas p) {
    final t = Theme.of(context).textTheme;
    final estado = p.resultado != null
        ? tr('Partida terminada')
        : p.pensando
        ? tr('Pienso…')
        : _voz.hablando
        ? tr('Hablando')
        : tr('Su jugada');
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: max(0, c.maxHeight - 40)),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_tablero)
                          SizedBox(width: min(c.maxWidth - 40, max(200, c.maxHeight * .7)), child: Tablero(posicion: p.posicion, ultima: p.partida.ultima, girado: p.persona == Side.black))
                        else
                          Semantics(
                            button: true,
                            label: tr('Ojos de Nieve. Toque para interrumpirla.'),
                            child: GestureDetector(onTap: _voz.callar, child: OjosDeNieve(pensando: p.pensando)),
                          ),
                        const SizedBox(height: 20),
                        Text(estado, style: t.titleLarge!.copyWith(color: _luz)),
                        const SizedBox(height: 8),
                        ListenableBuilder(listenable: _voz, builder: (_, _) => _Onda(activa: _voz.oyendo)),
                        const SizedBox(height: 8),
                        Semantics(liveRegion: true, child: Text(_dice, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, height: 1.45, color: _luz))),
                        if (_oido.isNotEmpty) Text('«$_oido»', textAlign: TextAlign.center, style: const TextStyle(color: _azul)),
                        if (p.opciones.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [for (final m in p.opciones) OutlinedButton(onPressed: () => p.elegir(m), child: Text(describir(p.posicion, m)))],
                            ),
                          ),
                        if (p.fallo) TextButton(style: _claro, onPressed: p.responder, child: Text(tr('Reintentar'))),
                        if (_aviso != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_aviso!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: _luz))),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            if (p.resultado == null) ...[
                              TextButton(style: _claro, onPressed: () => _entender('¿Cómo está el tablero?'), child: Text(tr('¿Cómo está el tablero?'))),
                              TextButton(style: _claro, onPressed: _tablero ? null : _mostrar, child: Text(tr('Ver el tablero un momento'))),
                              TextButton(style: _claro, onPressed: () => _entender('deshacer'), child: Text(tr('Deshacer'))),
                              if (_oye) ...[
                                TextButton(
                                  style: _claro,
                                  onPressed: () {
                                    setState(() => _silencio = !_silencio);
                                    if (!_silencio) return _escuchar();
                                    unawaited(_escucha?.cancel());
                                    unawaited(_voz.detener());
                                  },
                                  child: Text(tr(_silencio ? 'Volver a escuchar' : 'Dejar de escuchar')),
                                ),
                                TextButton(style: _claro, onPressed: () => setState(() => _oscuro = true), child: Text(tr('Pantalla oscura'))),
                              ],
                            ] else
                              TextButton(style: _claro, onPressed: () => _empezar(p.persona.opposite), child: Text(tr('Otra partida'))),
                            TextButton(style: _claro, onPressed: _terminar, child: Text(tr(p.resultado == null ? 'Terminar' : 'Salir'))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (p.resultado == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: TextField(
                controller: _c,
                style: const TextStyle(color: _luz),
                cursorColor: _azul,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _enviar(),
                decoration: InputDecoration(
                  labelText: tr('Escribir una jugada'),
                  labelStyle: const TextStyle(color: _luz),
                  fillColor: const Color(0xff1d1820),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xff8d8289))),
                  suffixIcon: IconButton(tooltip: tr('Enviar jugada'), color: _luz, onPressed: _enviar, icon: const Icon(Icons.send)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Barras que se ven mientras se escucha.
class _Onda extends StatelessWidget {
  const _Onda({required this.activa});
  final bool activa;
  @override
  Widget build(BuildContext context) => Semantics(
    label: activa ? tr('Escuchando') : null,
    child: SizedBox(
      height: 40,
      child: activa
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (final h in const [10.0, 22.0, 34.0, 18.0, 40.0, 26.0, 12.0]) Container(width: 7, height: h, margin: const EdgeInsets.symmetric(horizontal: 3), color: _azul)],
            )
          : null,
    ),
  );
}

/// Ojos pixelados que parpadean. Miran a la persona en su turno y a un lado mientras Nieve piensa.
class OjosDeNieve extends StatefulWidget {
  const OjosDeNieve({super.key, required this.pensando});
  final bool pensando;
  @override
  State<OjosDeNieve> createState() => _OjosDeNieveState();
}

class _OjosDeNieveState extends State<OjosDeNieve> with SingleTickerProviderStateMixin {
  late final _parpado = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve, duration: const Duration(milliseconds: 110));
  final _azar = Random();
  Timer? _espera;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _espera?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) _programar();
  }

  void _programar() => _espera = Timer(Duration(milliseconds: 2500 + _azar.nextInt(3500)), () async {
    await _parpado.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    await _parpado.reverse().orCancel.catchError((_) {});
    if (mounted) _programar();
  });

  @override
  void dispose() {
    _espera?.cancel();
    _parpado.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (_, c) => TweenAnimationBuilder<double>(
        tween: Tween(end: widget.pensando ? 1 : 0),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
        builder: (_, lado, _) => CustomPaint(size: Size(min(c.maxWidth, 300), min(c.maxWidth, 300) / 41 * 21), painter: _PintorOjos(_parpado, lado)),
      ),
    ),
  );
}

class _PintorOjos extends CustomPainter {
  _PintorOjos(this.parpado, this.lado) : super(repaint: parpado);
  final Animation<double> parpado;

  /// 0 mira al frente y 1 a un lado.
  final double lado;

  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 41, abierto = 1 - parpado.value;
    final pincel = Paint()..isAntiAlias = false;
    void punto(int x, int y, Color c) => canvas.drawRect(Rect.fromLTWH(x * u, y * u, u + .5, u + .5), pincel..color = c);
    final dx = (lado * 2).round(), dy = -lado.round();
    for (final (cx, anillo) in const [(10, true), (30, false)]) {
      for (var y = 0; y < 21; y++) {
        for (var x = cx - 10; x <= cx + 10; x++) {
          final r = sqrt(pow(x - cx, 2) + pow(y - 10, 2));
          if (r > 10.3) continue;
          Color c = Color(r > 8.6 ? 0xff141a24 : 0xff1c2c40);
          if ((y - 10).abs() <= 7.6 * abierto) {
            if (r <= 5.6) {
              c = _azul;
            } else if (anillo && r <= 7.6) {
              c = const Color(0xffeef3f8);
            }
            final px = x - cx - dx, py = y - 10 - dy;
            if (r <= 5.6 && px.abs() <= 1 && py.abs() <= 4) c = const Color(0xff07111d);
            if (r <= 5.6 && (px == 2 || px == 3) && (py == -3 || py == -2)) c = Colors.white;
          }
          punto(x, y, c);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PintorOjos o) => o.lado != lado;
}
