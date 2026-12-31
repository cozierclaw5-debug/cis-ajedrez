import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ui/nieve_live.dart';
import '../idioma/idioma.dart';
import '../ajedrez/explicacion.dart';
import '../ajedrez/juego.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/repaso.dart';
import '../app.dart';
import '../entreno/derrotas.dart';
import '../nieve/asistente.dart';
import '../nieve/charla.dart';
import '../ui/comunes.dart';
import '../ui/dibujo.dart';
import '../ui/efectos.dart';
import '../ui/pixel.dart';
import '../ui/tablero.dart';
import 'analizar.dart';
import 'llamada.dart';
import 'repaso.dart';

const _clave = 'partida.curso';

/// Partida contra Nieve. Con [nivel] (1 a 8) empieza enseguida, salvo que haya otra a medias.
/// Sin [color] se elige al azar.
class PantallaJugar extends StatefulWidget {
  const PantallaJugar({super.key, this.nivel, this.color, this.desde});

  /// Posición de la que se parte, para rematar una ventaja que se escapó. Juega quien tenga el turno.
  final String? desde;
  final int? nivel;
  final Side? color;
  @override
  State<PantallaJugar> createState() => _PantallaJugarState();
}

class _PantallaJugarState extends State<PantallaJugar> implements Mesa {
  late final _repo = Ambito.de(context);
  late final _prefs = Ambito.prefs(context);
  late final _motor = Ambito.motor(context);
  late final AppLifecycleListener _ciclo;
  late var _nivel = Nivel.numerado(widget.nivel ?? int.tryParse(_prefs.leer('partida.nivel') ?? '') ?? 2);
  late Side? _color = widget.color;
  var _ritmo = Ritmo.libre;

  /// Partida guardada de otra vez, a la espera de que la persona decida.
  late Juego? _pendiente = Juego.leer(_prefs.leer(_clave));
  Juego? _juego;

  /// Cambia con cada acción: lo que responda el motor después de otra acción ya no vale.
  var _turno = 0;
  var _pensando = false, _preguntando = false;
  String? _aviso, _error;

  /// Conversación. Lo último que dijo Nieve se borra al mover.
  late final _nieveHabla = Ambito.nieve(context);
  final _frase = TextEditingController();
  Mensaje? _dicho;

  final _pizarra = Pizarra();
  Timer? _tic;
  final _cuenta = Stopwatch();

  Repaso? _repaso;
  int? _hechas;
  String? _errorRepaso;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onHide: _pausar, onShow: _reanudar);
    _nieveHabla.sentarse(this);
    if (widget.desde != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (_pendiente != null && !await confirmar(context, titulo: tr('¿Rematar esta posición?'), texto: tr('La partida que tiene a medias se pierde.'), si: tr('Rematar'))) return;
        if (mounted) _empezar();
      });
    } else if (widget.nivel != null && _pendiente == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _empezar() : null);
    }
  }

  @override
  void dispose() {
    _turno++;
    _tic?.cancel();
    _nieveHabla.levantarse(this);
    _frase.dispose();
    _pizarra.dispose();
    _ciclo.dispose();
    super.dispose();
  }

  // Conversación

  @override
  Partida get partida => _juego!.partida;
  @override
  Side get persona => _juego!.persona;
  @override
  bool get enJuego => _juego != null && _juego!.fin == null;
  @override
  void jugar(NormalMove m) => _juego!.tocaPersona ? _jugar(m) : null;
  @override
  void contarPista() {
    _juego!.pistas++;
    _guardar();
  }

  @override
  void acordarTablas() {
    _juego!.fin = const Final(null, 'De mutuo acuerdo');
    _terminar();
  }

  @override
  void rendirse() {
    _juego!.fin = Final(persona.opposite, 'Usted se rindió');
    _terminar();
  }

  Future<void> _hablar(String texto) => _atender(_nieveHabla.decir(texto));

  Future<void> _atender(Future<Mensaje?> f) async {
    final yo = _turno;
    setState(() {
      _preguntando = true;
      _aviso = _dicho = null;
    });
    final m = await f;
    if (!mounted) return;
    final o = m?.orden;
    setState(() {
      // Tras acordar tablas o hacer la jugada, el turno ha cambiado, pero la respuesta sigue valiendo.
      if (yo == _turno) _preguntando = false;
      _dicho = m;
    });
    if (o != null) await _nieveHabla.aceptar(m!, o, CapaNieve.de(context).acciones);
  }

  void _enviar() {
    final t = _frase.text.trim();
    if (t.isEmpty || _nieveHabla.trabajo != null) return;
    _frase.clear();
    unawaited(_hablar(t));
  }

  Widget _charla() {
    final t = Theme.of(context), libre = _nieveHabla.trabajo == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_dicho case final m?) ...[
          Tarjeta(
            relleno: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Pixel('nieve/sprite', tamano: 32),
                const SizedBox(width: 10),
                Expanded(child: Semantics(liveRegion: true, child: Text(m.texto, style: t.textTheme.bodyLarge))),
              ],
            ),
          ),
          if (!m.usada && _juego!.fin == null && m.propuestas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final p in m.propuestas) OutlinedButton(onPressed: libre ? () => _atender(_nieveHabla.aceptar(m, p, CapaNieve.de(context).acciones)) : null, child: Text(p.boton))],
              ),
            ),
          const SizedBox(height: 10),
        ],
        if (_juego!.fin == null)
          TextField(
            controller: _frase,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _enviar(),
            decoration: InputDecoration(
              labelText: tr('Hable con Nieve'),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(tooltip: tr('Hablar por voz'), onPressed: CapaNieve.de(context).llamar, icon: const Pixel('iconos/hablar')),
                  IconButton(tooltip: tr('Enviar'), onPressed: libre ? _enviar : null, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Partida

  void _empezar([Side? color]) {
    // Solo la primera partida parte de la posición pedida; una revancha empieza normal.
    final desde = _juego == null && widget.desde != null ? posicionDesdeFen(widget.desde!) : null;
    final j = Juego(persona: desde?.turn ?? color ?? _color ?? (Random().nextBool() ? Side.white : Side.black), nivel: _nivel, ritmo: _ritmo, inicio: _repo.ahora(), partida: desde == null ? null : Partida(inicial: desde, titulo: tr('Remate')));
    unawaited(_prefs.poner('partida.nivel', '${_nivel.numero}'));
    _continuar(j);
  }

  void _continuar(Juego j) {
    setState(() {
      _turno++;
      _juego = j;
      _pendiente = null;
      _repaso = _hechas = _aviso = _error = _errorRepaso = _dicho = null;
      _pensando = _preguntando = false;
    });
    _guardar();
    _reanudar();
    if (!j.tocaPersona) unawaited(_nieve());
  }

  void _guardar() {
    final j = _juego;
    if (j != null && j.fin == null) unawaited(_prefs.poner(_clave, j.guardar()));
  }

  void _pausar() {
    _descontar();
    _tic?.cancel();
    _tic = null;
    _cuenta.stop();
    _guardar();
  }

  void _reanudar() {
    if (_juego == null || _juego!.fin != null) return;
    _cuenta
      ..reset()
      ..start();
    _tic?.cancel();
    _tic = Timer.periodic(const Duration(milliseconds: 200), (_) => _descontar());
  }

  void _descontar() {
    final j = _juego;
    if (j == null || j.fin != null || !_cuenta.isRunning) return;
    final s = j.posicion.turn, antes = j.reloj?[s]?.inSeconds;
    j.pasar(_cuenta.elapsed);
    _cuenta.reset();
    if (j.fin != null) {
      _terminar();
    } else if (j.reloj?[s]?.inSeconds != antes) {
      setState(() {});
    }
  }

  void _jugar(NormalMove m) {
    _descontar();
    final j = _juego!;
    if (j.fin != null) return;
    j.jugar(m);
    setState(() {
      _turno++;
      _aviso = _error = _dicho = null;
      _pensando = _preguntando = false;
    });
    if (j.fin != null) return _terminar();
    _guardar();
    if (!j.tocaPersona) unawaited(_nieve());
  }

  Future<void> _nieve() async {
    final j = _juego!, yo = ++_turno;
    setState(() {
      _pensando = true;
      _error = null;
    });
    try {
      final m = await _motor.responder(j.partida.copia(), j.nivel);
      if (mounted && yo == _turno && j.fin == null) _jugar(m);
    } on MotorNoDisponible catch (e) {
      if (!mounted || yo != _turno) return;
      setState(() {
        _pensando = false;
        _error = e.motivo;
      });
    }
  }

  Future<void> _mover(List<NormalMove> opciones) async {
    final yo = _turno;
    final m = await elegirCoronacion(context, opciones);
    if (m != null && mounted && yo == _turno && _juego!.tocaPersona) _jugar(m);
  }

  void _deshacer() => _volver(_juego!.deshacer);
  void _rehacer() {
    _volver(_juego!.rehacer);
    if (!_juego!.tocaPersona) unawaited(_nieve());
  }

  void _volver(VoidCallback f) {
    setState(() {
      _turno++;
      f();
      _pensando = _preguntando = false;
      _aviso = _error = _dicho = null;
    });
    _guardar();
  }

  /// Consulta breve al motor sobre la posición. Nulo si mientras tanto pasó otra cosa.
  Future<LineaMotor?> _preguntar() async {
    final yo = _turno;
    setState(() {
      _preguntando = true;
      _aviso = null;
    });
    try {
      final l = (await _motor.consultar(_juego!.posicion, tiempo: const Duration(seconds: 1))).lineas.first;
      return mounted && yo == _turno && _juego!.fin == null ? l : null;
    } on MotorNoDisponible catch (e) {
      if (mounted && yo == _turno) setState(() => _aviso = e.motivo);
      return null;
    } finally {
      if (mounted && yo == _turno) setState(() => _preguntando = false);
    }
  }

  Future<void> _pista() async {
    final l = await _preguntar();
    final p = _juego!.posicion;
    final m = l == null ? null : leerUci(p, l.jugadas.first);
    if (m == null) return;
    setState(() {
      _juego!.pistas++;
      // La pista dice para qué mirar esa pieza, sin dar la casilla.
      final que = p.play(m).isCheck
          ? 'Mire {0}: puede dar jaque.'
          : p.board.pieceAt(m.to) != null
          ? 'Mire {0}: puede capturar algo.'
          : 'Mire {0}: puede ir a una casilla mejor.';
      _aviso = trf(que, [conArticulo(p.board.roleAt(m.from)!, m.from)]);
    });
    _guardar();
  }

  /// Lo que no debe tocarse sin querer.
  Future<void> _mas() async {
    final libre = _juego!.tocaPersona && !_preguntando;
    final f = await showModalBottomSheet<VoidCallback>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              enabled: libre,
              leading: const Pixel('iconos/tablas', tamano: 36),
              title: Text(tr('Ofrecer tablas')),
              subtitle: Text(tr(libre ? 'Nieve decide según cómo va la partida' : 'Espere a su turno')),
              onTap: () => Navigator.pop(c, () => unawaited(_hablar('tablas'))),
            ),
            ListTile(
              leading: const Pixel('iconos/rendirse', tamano: 36),
              title: Text(tr('Rendirse')),
              onTap: () => Navigator.pop(c, () => unawaited(_rendirse())),
            ),
          ],
          ),
        ),
      ),
    );
    if (f != null && mounted && enJuego) f();
  }

  Future<void> _rendirse() async {
    if (!await confirmar(context, titulo: tr('¿Rendirse?'), texto: tr('La partida termina y puede repasarla.'), si: tr('Rendirme'))) return;
    if (mounted && enJuego) rendirse();
  }

  // Final

  void _terminar() {
    final j = _juego!;
    _tic?.cancel();
    _tic = null;
    _cuenta.stop();
    setState(() {
      _turno++;
      _pensando = _preguntando = false;
      _aviso = _error = null;
    });
    _archivo = _archivar(j);
    if (j.partida.jugadas.length > 1) unawaited(_repasar());
  }

  /// Identificador de la partida terminada, cuando ya está guardada.
  Future<String?>? _archivo;

  /// Una partida de una sola jugada no se guarda: no hay nada que repasar.
  Future<String?> _archivar(Juego j) async {
    String? id;
    if (j.partida.jugadas.length > 1) {
      final persona = _prefs.nombre.isEmpty ? 'Usted' : _prefs.nombre, nieve = 'Nieve (nivel ${j.nivel.numero})';
      final blancas = j.persona == Side.white;
      id = await _repo.guardarPartida(
        origen: 'nieve',
        blancas: blancas ? persona : nieve,
        negras: blancas ? nieve : persona,
        resultado: j.fin!.resultado,
        partida: j.partida,
        detalle: jsonEncode({'nivel': j.nivel.numero, 'persona': j.persona.name, 'ritmo': j.ritmo.name, 'motivo': j.fin!.motivo, 'pistas': j.pistas, 'deshechas': j.deshechas, 'tiempos': j.partida.tiempos}),
      );
      await _repo.guardarPractica('partida', inicio: j.inicio, tiempo: j.jugado, detalle: 'Contra Nieve, nivel ${j.nivel.numero}: ${_veredictoEs(j).toLowerCase()}');
    }
    // Se borra al final: si la app se cierra antes, la partida sigue recuperable.
    if (identical(_juego, j) || _juego == null) await _prefs.poner(_clave, null);
    return id;
  }

  String _veredicto(Juego j) => tr(_veredictoEs(j));

  /// Así se guarda en el historial.
  String _veredictoEs(Juego j) => j.fin!.ganador == null
      ? 'Tablas'
      : j.fin!.ganador == j.persona
      ? 'Ganó usted'
      : 'Ganó Nieve';

  /// Si se perdió, guarda además los errores como ejercicios.
  Future<void> _repasar() async {
    final j = _juego!;
    bool sigue() => mounted && identical(j, _juego);
    setState(() {
      _hechas = 0;
      _errorRepaso = null;
    });
    try {
      final r = await _motor.repasar(j.partida, porJugada: tiempoRepaso(context), alAvanzar: (h, _) {
        if (sigue()) setState(() => _hechas = h.length);
      });
      if (!sigue()) return;
      setState(() => _repaso = r);
      final id = await _archivo;
      final g = (await _repo.partidas(origen: 'nieve').first).where((g) => g.gameId == id).firstOrNull;
      if (g != null && esDerrota(g) && sigue()) {
        final f = await fallosDe(_motor, g, r, hoy: _repo.ahora(), sigue: sigue);
        await Derrotas.leer(_prefs).con(g.gameId, f).guardar(_prefs);
      }
    } on RepasoCancelado {
      // Se puede pedir otra vez con el botón.
    } on MotorNoDisponible catch (e) {
      if (sigue()) _errorRepaso = e.motivo;
    }
    if (sigue()) setState(() => _hechas = null);
  }

  void _alSalir() {
    _pausar();
    if (_hechas != null) _motor.cancelarRepaso();
  }

  // Pantalla

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (salio, _) => salio ? _alSalir() : null,
    child: Scaffold(
      appBar: AppBar(title: Text(tr('Jugar con Nieve'))),
      body: _juego == null ? _eleccion() : SafeArea(child: NieveLive(child: LayoutBuilder(builder: (_, c) => _mesa(c, _juego!)))),
    ),
  );

  Widget _eleccion() {
    Widget grupo<T>(String titulo, List<(T, String)> l, T actual, void Function(T) f) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Titulo(titulo),
        Wrap(runSpacing: 4, spacing: 8, children: [for (final (v, s) in l) ChoiceChip(label: Text(s), selected: v == actual, onSelected: (_) => setState(() => f(v)))]),
      ],
    );
    return Pagina(
      ancho: 560,
      centrada: true,
      hijos: [
        const Center(child: Pixel('nieve/jugando', tamano: 128)),
        if (_pendiente case final p?) ...[
          const SizedBox(height: 12),
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr('Tiene una partida a medias'), style: Theme.of(context).textTheme.titleMedium),
                Text('${trf('Nivel {0}, {1}.', [p.nivel.numero, p.nivel.texto])} ${p.partida.jugadas.isEmpty ? tr('Sin jugadas') : trf('Última jugada: {0}', [p.partida.textos.last])}.'),
                const SizedBox(height: 10),
                FilledButton(onPressed: () => _continuar(p), child: Text(tr('Continuar'))),
              ],
            ),
          ),
        ],
        grupo(tr('Nivel'), [for (final n in Nivel.values) (n, '${n.numero}. ${n.texto}')], _nivel, (v) => _nivel = v),
        Text(tr('El Elo es orientativo, no un Elo FIDE oficial.')),
        grupo<Side?>(tr('Usted juega con'), [(Side.white, tr('Blancas')), (Side.black, tr('Negras')), (null, tr('Al azar'))], _color, (v) => _color = v),
        grupo(tr('Reloj'), [for (final r in Ritmo.values) (r, r.texto)], _ritmo, (v) => _ritmo = v),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: () async {
            if (_pendiente != null && !await confirmar(context, titulo: tr('¿Empezar otra partida?'), texto: tr('La que tiene a medias se pierde.'), si: tr('Empezar otra'))) return;
            if (mounted) _empezar();
          },
          child: Text(tr('Empezar')),
        ),
      ],
    );
  }

  Widget _mesa(BoxConstraints c, Juego j) {
    final ancha = c.maxWidth >= 680;
    final lado = ancha ? max(240.0, min(c.maxWidth * .56, c.maxHeight - 128)) : min(c.maxWidth - 16, max(280.0, c.maxHeight - 250));
    final tablero = SizedBox(
      width: lado,
      child: Column(
        children: [
          _bando(j, j.persona.opposite),
          ArmarTablero(
            partida: j,
            child: Tablero(posicion: j.posicion, ultima: j.partida.ultima, girado: j.persona == Side.black, alMover: j.tocaPersona && !_preguntando ? _mover : null, pizarra: _pizarra),
          ),
          _bando(j, j.persona),
          BarraDibujo(_pizarra, posicion: j.posicion),
        ],
      ),
    );
    final lado2 = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: j.fin == null ? _enJuego(j) : _acabada(j));
    if (!ancha) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: tablero),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: lado2),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(child: tablero),
          const SizedBox(width: 24),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(0, 16, 20, 24), child: lado2)),
        ],
      ),
    );
  }

  Widget _bando(Juego j, Side s) {
    final suyo = s == j.persona;
    final r = j.reloj?[s];
    final t = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Pixel(suyo ? 'piezas/${s == Side.white ? 'w' : 'b'}k' : 'nieve/sprite', tamano: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Text(suyo ? (_prefs.nombre.isEmpty ? tr('Usted') : _prefs.nombre) : 'Nieve, ${j.nivel.texto}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          if (r != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: j.fin == null && j.posicion.turn == s ? t.colorScheme.secondary : t.colorScheme.surfaceContainer, borderRadius: BorderRadius.circular(8)),
              child: Text(
                '${r.inMinutes}:${'${r.inSeconds % 60}'.padLeft(2, '0')}',
                semanticsLabel: trf(suyo ? 'Le quedan {0} minutos y {1} segundos' : 'A Nieve le quedan {0} minutos y {1} segundos', [r.inMinutes, r.inSeconds % 60]),
                style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _enJuego(Juego j) {
    final t = Theme.of(context);
    final libre = j.tocaPersona && !_preguntando;
    final ultima = j.partida.indice == 0 ? null : numerar(j.partida.posiciones[j.partida.indice - 1], [j.partida.ultima!]).single;
    return [
      Semantics(
        liveRegion: true,
        child: Text(
          _error ??
              _aviso ??
              (_preguntando || _pensando
                  ? tr('Nieve está pensando…')
                  : j.tocaPersona
                  ? [
                      ultima == null ? tr('Su turno.') : trf('Nieve jugó {0}. Su turno.', [ultima]),
                      if (j.partida.posicion.isCheck) tr('Está en jaque: mueva el rey, tape el jaque o capture la pieza que lo da.'),
                    ].join(' ')
                  : ''),
          style: t.textTheme.bodyLarge!.copyWith(color: _error == null ? null : t.colorScheme.error),
        ),
      ),
      if (_error != null) Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: _nieve, child: Text(tr('Reintentar')))),
      const SizedBox(height: 8),
      BarraIconos([
        (icono: 'deshacer', texto: tr('Deshacer'), accion: j.puedeDeshacer ? _deshacer : null),
        (icono: 'adelante', texto: tr('Adelante'), accion: j.puedeRehacer ? _rehacer : null),
        (icono: 'pista', texto: tr('Pista'), accion: libre ? _pista : null),
        (icono: '', texto: tr('Más'), accion: _mas),
      ]),
      const SizedBox(height: 14),
      _charla(),
      if (j.partida.jugadas.isNotEmpty) ...[Titulo(tr('Jugadas')), Text(j.partida.textos.join('  '))],
    ];
  }

  List<Widget> _acabada(Juego j) {
    final t = Theme.of(context);
    final p = j.partida, total = p.jugadas.length;
    Widget b(String s, IconData i, int a) => IconButton(tooltip: s, onPressed: a < 0 || a > total ? null : () => setState(() => p.ir(a)), icon: Icon(i));
    return [
      Semantics(liveRegion: true, child: Text(_veredicto(j), style: t.textTheme.headlineMedium)),
      Text('${tr(j.fin!.motivo)}.'),
      if (_dicho != null) Padding(padding: const EdgeInsets.only(top: 10), child: _charla()),
      Row(children: [b(tr('Jugada anterior'), Icons.chevron_left, p.indice - 1), b(tr('Jugada siguiente'), Icons.chevron_right, p.indice + 1)]),
      if (_repaso case final r?)
        MomentosClave(r, de: j.persona, alVer: (i) => setState(() => p.ir(i)))
      else if (_hechas case final h?) ...[
        Text(tr('Buscando los momentos clave…'), style: t.textTheme.bodySmall),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: h / (total + 1), semanticsLabel: tr('Repasando la partida')),
      ] else if (total > 1) ...[
        if (_errorRepaso case final e?) Text(e, style: TextStyle(color: t.colorScheme.error)),
        Align(alignment: Alignment.centerLeft, child: OutlinedButton(onPressed: _repasar, child: Text(tr('Buscar momentos clave')))),
      ],
      const SizedBox(height: 18),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            icon: const Pixel('iconos/revancha', tamano: 24),
            onPressed: () {
              _nivel = j.nivel;
              _ritmo = j.ritmo;
              _empezar(j.persona.opposite);
            },
            label: Text(tr('Revancha')),
          ),
          if (total > 0) OutlinedButton.icon(icon: const Pixel('iconos/analizar', tamano: 24), onPressed: () => abrirAnalisis(context, p.copia(), girado: j.persona == Side.black, repaso: _repaso), label: Text(tr('Abrir en el analizador'))),
          TextButton(onPressed: () => setState(() => _juego = null), child: Text(tr('Otra partida'))),
        ],
      ),
    ];
  }
}
