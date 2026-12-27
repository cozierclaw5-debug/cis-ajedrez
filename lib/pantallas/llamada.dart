import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../nieve/acciones.dart';
import '../nieve/asistente.dart';
import '../nieve/hablado.dart';
import '../nieve/llamada.dart';
import '../nieve/voz.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tema.dart';
import 'nieve.dart';
import '../idioma/idioma.dart';

/// Clave del ajuste «Responder a "Hola, Nieve"». Desactivado si no se ha tocado.
const claveActivacion = 'voz.activacion';

/// Envuelve toda la app: mantiene la llamada al cambiar de pantalla, muestra a Nieve en pequeño y atiende a «Hola, Nieve».
class CapaNieve extends StatefulWidget {
  const CapaNieve({super.key, required this.child, this.acciones});
  final Widget child;

  /// Nulo: [AccionesMando].
  final Acciones? acciones;
  static Llamada de(BuildContext c) => c.getInheritedWidgetOfExactType<_Acceso>()!.llamada;
  @override
  State<CapaNieve> createState() => _CapaNieveState();
}

class _Acceso extends InheritedWidget {
  const _Acceso({required this.llamada, required super.child});
  final Llamada llamada;
  @override
  bool updateShouldNotify(_Acceso a) => a.llamada != llamada;
}

class _CapaNieveState extends State<CapaNieve> {
  late final _mando = Ambito.mandoDe(context);
  late final _prefs = Ambito.prefs(context);
  late final _llamada = Llamada(asistente: Ambito.nieve(context), analizador: Ambito.motor(context), preferencias: _prefs, acciones: widget.acciones ?? AccionesMando(_mando))
    ..mostrar = _mostrar
    ..quitar = _quitar
    ..desvanecer = _desvanecer;
  late final AppLifecycleListener _ciclo;
  final Voz _voz = Voz.actual;
  Route<void>? _ruta;
  final _visible = ValueNotifier(true);

  /// Escucha de «Hola, Nieve». Solo con la app a la vista y sin otra cosa usando la voz.
  StreamSubscription<Oido>? _espera;
  var _alaVista = true, _alto = 96.0;

  /// Tras una llamada o una partida a ciegas el micrófono queda apagado hasta que la persona lo encienda, aunque «Hola, Nieve» esté activado.
  var _apagado = false, _enLlamada = false;
  String? _falloEspera;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      onInactive: () {
        _alaVista = false;
        _llamada.pausar();
        _dejarDeEsperar();
      },
      onResume: () {
        _alaVista = true;
        _falloEspera = null;
        _llamada.reanudar();
        _revisar();
      },
    );
    for (final x in [_llamada, _voz, _prefs]) {
      x.addListener(_revisar);
    }
    if (_voz.disponible) unawaited(_voz.preparar().then((_) => _revisar(), onError: (_) {}));
  }

  @override
  void dispose() {
    _ciclo.dispose();
    for (final x in [_llamada, _voz, _prefs]) {
      x.removeListener(_revisar);
    }
    _dejarDeEsperar();
    _llamada.dispose();
    _visible.dispose();
    super.dispose();
  }

  bool get _puedeEsperar => _prefs.si(claveActivacion) && _voz.lista && !_llamada.activa && !_llamada.cedida;
  bool get _debeEsperar => _alaVista && _puedeEsperar && !_apagado;

  void _dejarDeEsperar() {
    if (_espera == null) return;
    unawaited(_espera!.cancel());
    _espera = null;
    unawaited(_voz.detener());
    _pintar();
  }

  void _pintar() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() {});
  });

  void _revisar() {
    if (!mounted) return;
    final enLlamada = _llamada.activa || _llamada.cedida;
    if (_enLlamada && !enLlamada) _apagado = true;
    _enLlamada = enLlamada;
    if (!_prefs.si(claveActivacion)) {
      _falloEspera = null;
      _apagado = false;
    }
    if (_espera != null && !_debeEsperar) {
      // Si la voz ya la usa otro, la escucha se cerró sola: aquí no hay que detener nada más.
      final s = _espera!;
      _espera = null;
      unawaited(s.cancel());
      if (!_llamada.activa && !_llamada.cedida) unawaited(_voz.detener());
      _pintar();
    } else if (_espera == null && _debeEsperar && _falloEspera == null && !_voz.oyendo && !_voz.hablando) {
      late final StreamSubscription<Oido> s;
      s = _voz
          .escuchar(frases: gramaticaDeActivacion, libre: false)
          .listen(
            (o) {
              if (!o.fin || !llamaANieve(o.gramatica, o.confianza)) return;
              _espera = null;
              unawaited(s.cancel());
              unawaited(_llamada.llamar());
            },
            onError: (Object e) => _falloEspera = '$e',
            onDone: () {
              if (_espera == s) _espera = null;
              _pintar();
            },
          );
      _espera = s;
      _pintar();
    }
  }

  bool get _quieto => MediaQuery.disableAnimationsOf(context);

  void _mostrar() {
    if (_ruta?.isActive ?? false) return;
    _visible.value = true;
    final r = _ruta = PageRouteBuilder<void>(
      transitionDuration: Duration(milliseconds: _quieto ? 0 : 250),
      pageBuilder: (_, _, _) => PantallaLlamada(llamada: _llamada, visible: _visible),
      transitionsBuilder: (_, a, _, hijo) => FadeTransition(opacity: a, child: hijo),
    );
    unawaited(
      r.popped.whenComplete(() {
        if (_ruta == r) _ruta = null;
        _pintar();
      }),
    );
    unawaited(_mando.navegador.currentState?.push(r));
    _pintar();
  }

  void _quitar() {
    final r = _ruta;
    _ruta = null;
    if (r != null && r.isActive) r.isCurrent ? r.navigator?.pop() : r.navigator?.removeRoute(r);
    _pintar();
  }

  Future<void> _desvanecer(bool visible) async {
    _visible.value = visible;
    if (_ruta != null && !_quieto) await Future<void>.delayed(_desvanecido);
  }

  @override
  Widget build(BuildContext context) => _Acceso(
    llamada: _llamada,
    child: Stack(
      children: [
        widget.child,
        ListenableBuilder(
          listenable: _llamada,
          builder: (context, _) => _llamada.activa && !_llamada.cedida && _ruta == null
              ? _pequena(context)
              : _espera != null || _apagado && _puedeEsperar
              ? _indicador(context)
              : const SizedBox(),
        ),
      ],
    ),
  );

  Widget _colocar(BuildContext context, Widget hijo) {
    final m = MediaQuery.of(context);
    final tope = max(8.0, m.size.height - m.viewInsets.bottom - 260);
    return Positioned(right: 8, left: 8, bottom: m.viewInsets.bottom + m.padding.bottom + min(_alto, tope), child: Align(alignment: Alignment.bottomRight, child: hijo));
  }

  /// Se puede arrastrar hacia arriba o hacia abajo si tapa algo.
  Widget _pequena(BuildContext context) => _colocar(
    context,
    GestureDetector(
      onVerticalDragUpdate: (d) => setState(() => _alto = (_alto - d.delta.dy).clamp(8, MediaQuery.sizeOf(context).height - 260)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Tarjeta(
          relleno: const EdgeInsets.all(6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: tr('Volver a la llamada'),
                  child: InkWell(
                    onTap: () => _llamada.fase == Fase.hablando ? _llamada.interrumpir() : _mostrar(),
                    child: Row(
                      children: [
                        const ExcludeSemantics(child: Nieve('escuchando', tamano: 56)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_llamada.fase == Fase.esperando ? tr('En llamada') : tr(_llamada.fase.texto), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(_llamada.fase == Fase.escuchando && _llamada.oido.isNotEmpty ? _llamada.oido : _llamada.subtitulo, maxLines: 3, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: tr('Colgar'),
                child: InkWell(onTap: _llamada.colgar, child: const Padding(padding: EdgeInsets.all(8), child: Pixel('iconos/colgar', tamano: 40))),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _indicador(BuildContext context) => _colocar(
    context,
    Tarjeta(
      relleno: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      alPulsar: () {
        if (!_apagado) return unawaited(_mando.abrir<void>(const PantallaVoz()));
        _apagado = false;
        _revisar();
      },
      child: Semantics(
        label: _apagado ? tr('Micrófono apagado. Toque para que Nieve atienda a «Hola, Nieve».') : tr('Escuchando por si dice «Hola, Nieve». Toque para cambiarlo.'),
        button: true,
        child: ExcludeSemantics(child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(_apagado ? Icons.mic_off : Icons.mic, size: 18), const SizedBox(width: 6), Flexible(child: Text(_apagado ? tr('Micrófono apagado') : tr('«Hola, Nieve»'), maxLines: 1, overflow: TextOverflow.ellipsis))])),
      ),
    ),
  );
}

const _desvanecido = Duration(milliseconds: 280);

class PantallaLlamada extends StatefulWidget {
  const PantallaLlamada({super.key, required this.llamada, required this.visible});
  final Llamada llamada;

  /// Falso mientras el contenido se desvanece para dejar paso a lo pedido.
  final ValueNotifier<bool> visible;
  @override
  State<PantallaLlamada> createState() => _PantallaLlamadaState();
}

class _PantallaLlamadaState extends State<PantallaLlamada> {
  final _c = TextEditingController();
  Llamada get _l => widget.llamada;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_l.fase == Fase.pensando || _c.text.trim().isEmpty) return;
    unawaited(_l.entender(_c.text));
    _c.clear();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    // Para quien sale con «atrás», la llamada ha terminado.
    canPop: false,
    onPopInvokedWithResult: (salio, _) => salio ? null : _l.colgar(),
    child: Scaffold(
    body: FondoPixel(
      child: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_l, widget.visible, _l.voz]),
          builder: (context, _) => AnimatedOpacity(
            opacity: widget.visible.value ? 1 : 0,
            duration: _desvanecido,
            child: Column(
              children: [
                Expanded(child: _centro(context)),
                _controles(context),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
  );

  Widget _centro(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final t = Theme.of(context).textTheme, p = Paleta.de(context);
      final lado = min(c.maxWidth * .72, max(140.0, c.maxHeight * (MediaQuery.textScalerOf(context).scale(10) > 13 ? .34 : .5)));
      final habla = _l.fase == Fase.hablando;
      final opciones = _l.fase == Fase.pensando || _l.ultimo == null || _l.ultimo!.usada ? const <Propuesta>[] : _l.ultimo!.propuestas;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Semantics(
                  button: habla,
                  label: habla ? tr('Interrumpir a Nieve') : 'Nieve',
                  child: GestureDetector(
                    onTap: _l.interrumpir,
                    child: Container(
                      width: lado,
                      height: lado,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _l.fase == Fase.escuchando ? p.hecho : p.tinta, width: _l.fase == Fase.escuchando ? 5 : 3),
                      ),
                      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Pixel('nieve/cerca', tamano: lado)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Tarjeta(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (_l.voz.oyendo) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.mic, size: 20)),
                          Expanded(child: Text(_l.silencio ? tr('Micrófono apagado') : tr(_l.fase.texto), style: t.titleMedium)),
                          if (habla && _l.voz.hablando) Text(tr('Toque para interrumpir'), style: t.bodySmall),
                        ],
                      ),
                      if (_l.oido.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(trf('Usted: {0}', [_l.oido]), style: t.bodySmall!.copyWith(fontSize: 14))),
                      const SizedBox(height: 6),
                      Semantics(liveRegion: true, child: Text(_l.subtitulo, style: t.bodyLarge)),
                      if (_l.aviso != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_l.aviso!, style: t.bodySmall)),
                      if (_l.voz.disponible && !_l.voz.lista) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _ajustes, child: Text(tr('Descargar la voz')))),
                      if (opciones.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Wrap(spacing: 8, runSpacing: 8, children: [for (final o in opciones) OutlinedButton(onPressed: () => _l.elegir(o), child: Text(o.boton))]),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  void _ajustes() => unawaited(
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaVoz())).then((_) {
      if (_l.activa && _l.porEscrito && _l.voz.lista) {
        // Acaba de instalarse: se empieza otra vez, ya con voz.
        _l
          ..activa = false
          ..llamar();
      }
    }),
  );

  void _chat() {
    _l.colgar();
    final c = Ambito.mandoDe(context).contexto;
    if (c != null) unawaited(abrirNieve(c, deLaPantalla: false));
  }

  Widget _controles(BuildContext context) => Container(
    color: Paleta.de(context).crema,
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_l.porEscrito)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: TextField(
                controller: _c,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _enviar(),
                decoration: InputDecoration(labelText: tr('Escribir a Nieve'), suffixIcon: IconButton(tooltip: tr('Enviar'), onPressed: _enviar, icon: const Icon(Icons.send))),
              ),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_l.porEscrito) _boton('iconos/hablar', _l.silencio ? tr('Encender el micrófono') : tr('Apagar el micrófono'), _l.cambiarSilencio, apagado: _l.silencio),
            _boton('iconos/chat', tr('Cambiar a chat'), _chat),
            if (_l.voz.disponible) _boton('iconos/ajustes', tr('Ajustes de voz'), _ajustes),
            _boton('iconos/colgar', tr('Colgar'), _l.colgar),
          ],
        ),
      ],
    ),
  );

  Widget _boton(String dibujo, String nombre, VoidCallback f, {bool apagado = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: IconButton(
      tooltip: nombre,
      constraints: const BoxConstraints(minWidth: 60, minHeight: 60),
      onPressed: f,
      icon: Opacity(opacity: apagado ? .4 : 1, child: Pixel(dibujo, tamano: 44)),
    ),
  );
}

/// Descarga del modelo, frase de activación y habla.
class PantallaVoz extends StatefulWidget {
  const PantallaVoz({super.key});
  @override
  State<PantallaVoz> createState() => _PantallaVozState();
}

class _PantallaVozState extends State<PantallaVoz> {
  final Voz _v = Voz.actual;
  late final _p = Ambito.prefs(context);
  String? _fallo;

  @override
  void initState() {
    super.initState();
    unawaited(_hacer(_v.preparar));
  }

  @override
  void dispose() {
    unawaited(_v.callar());
    super.dispose();
  }

  Future<void> _hacer(Future<void> Function() f) async {
    if (mounted) setState(() => _fallo = null);
    try {
      await f();
    } on VozNoDisponible catch (e) {
      if (mounted) setState(() => _fallo = e.motivo);
    }
  }

  Future<void> _activar(bool v) => _hacer(() async {
    if (v && !await _v.pedirMicrofono()) throw VozNoDisponible(tr('Hace falta permiso para usar el micrófono. Puede darlo en los ajustes del teléfono.'));
    await _p.ponerSi(claveActivacion, v);
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Voz de Nieve'))),
    body: ListenableBuilder(
      listenable: Listenable.merge([_v, _p]),
      builder: (context, _) => Pagina(
        hijos: _v.disponible ? [..._oido(context), ..._habla()] : [Text(tr('En este dispositivo, Nieve lee lo que usted escribe y contesta por escrito. La voz funciona en Android.'))],
      ),
    ),
  );

  List<Widget> _oido(BuildContext context) => [
    Titulo(tr('Escucharle')),
    ...switch (_v.modelo) {
      EstadoModelo.falta => [
        Text(tr('Para entender lo que dice hace falta un modelo de voz en español. Se descarga una sola vez y después funciona sin Internet.')),
        const SizedBox(height: 8),
        Text(trf('Tamaño: {0}. Licencia: {1}. Se descarga de {2}. Sirve para dictar, para la llamada y para jugar a ciegas.', [modeloVoz.tamano, modeloVoz.licencia, modeloVoz.origen])),
        const SizedBox(height: 8),
        Text(tr('El audio no sale del teléfono ni se guarda.')),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => _hacer(_v.descargar), child: Text(trf('Descargar {0}', [modeloVoz.tamano]))),
      ],
      EstadoModelo.descargando => [
        Text(trf('Descargando: {0} %', [(_v.avance * 100).round()])),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: _v.avance, semanticsLabel: tr('Descarga de la voz')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => _hacer(_v.cancelarDescarga), child: Text(tr('Cancelar'))),
      ],
      EstadoModelo.comprobando => [Text(tr('Comprobando e instalando…')), SizedBox(height: 8), LinearProgressIndicator(semanticsLabel: tr('Instalando la voz'))],
      EstadoModelo.listo => [
        Text(tr('La voz está instalada. Nieve le entiende sin Internet. El audio no sale del teléfono ni se guarda.')),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr('Responder a «Hola, Nieve»'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          subtitle: Text(tr('También a «Hey, Nieve». Solo escucha con la app abierta y a la vista, y se apaga al terminar una llamada o una partida a ciegas; un aviso le dice si está encendido. Gasta algo más de batería.')),
          value: _p.si(claveActivacion),
          onChanged: _activar,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () async {
              if (!await confirmar(context, titulo: tr('¿Borrar la voz descargada?'), texto: tr('Para volver a hablar con Nieve habrá que descargarla otra vez.'), si: tr('Borrar'))) return;
              await _p.ponerSi(claveActivacion, false);
              await _hacer(_v.borrarModelo);
            },
            child: Text(tr('Borrar la voz descargada')),
          ),
        ),
      ],
    },
    if (_fallo != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_fallo!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
  ];

  List<Widget> _habla() => [
    Titulo(tr('Cómo habla')),
    if (_v.hayHabla == false)
      Text(tr('No encuentro ninguna voz española instalada que funcione sin Internet. Puede añadirla en los ajustes del teléfono, en «Salida de texto a voz». Mientras tanto, Nieve contesta por escrito.'))
    else ...[
      _barra(tr('Velocidad'), 'voz.velocidad', .5, 1.75),
      _barra(tr('Tono'), 'voz.tono', .6, 1.6),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: _v.hablando
              ? _v.callar
              : () {
                  _v.ajustar(_p);
                  unawaited(_v.decir(tr('Hola, soy Nieve. Juego caballo efe tres.')));
                },
          child: Text(_v.hablando ? tr('Callar') : tr('Probar')),
        ),
      ),
    ],
  ];

  Widget _barra(String nombre, String clave, double min, double max) {
    final v = (double.tryParse(_p.leer(clave) ?? '') ?? 1).clamp(min, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nombre),
        Slider(value: v, min: min, max: max, divisions: 20, label: v.toStringAsFixed(2).replaceAll('.', ingles ? '.' : ','), semanticFormatterCallback: (x) => '$nombre ${x.toStringAsFixed(2)}', onChanged: (x) => _p.poner(clave, x.toStringAsFixed(2))),
      ],
    );
  }
}
