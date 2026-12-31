import 'dart:async';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../ajedrez/analizador.dart';
import '../app.dart';
import '../nieve/acciones.dart';
import '../nieve/asistente.dart';
import '../nieve/voz.dart';
import '../ui/comunes.dart';
import '../ui/minitablero.dart';
import '../ui/pixel.dart';
import '../ui/tablero.dart';
import '../ui/tema.dart';
import 'llamada.dart';
import '../idioma/idioma.dart';

/// Abre el chat y, si se indica, hace una pregunta. Con [deLaPantalla], se habla de la posición que se estaba viendo.
Future<void> abrirNieve(BuildContext context, {String? pregunta, bool deLaPantalla = true}) {
  final n = Ambito.nieve(context);
  if (deLaPantalla) n.usarAnalizador();
  if (pregunta != null) unawaited(n.decir(pregunta));
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (c) => Scaffold(
        appBar: AppBar(title: const Text('Nieve')),
        body: const PantallaNieve(chat: true),
      ),
    ),
  );
}

class PantallaNieve extends StatefulWidget {
  const PantallaNieve({super.key, this.alVerTablero, this.chat = false});

  /// Lleva al analizador. Si es nulo, se despliega el tablero aquí mismo.
  final VoidCallback? alVerTablero;

  /// Empieza en el chat, sin la portada.
  final bool chat;
  @override
  State<PantallaNieve> createState() => _PantallaNieveState();
}

class _PantallaNieveState extends State<PantallaNieve> {
  late final Asistente _n = Ambito.nieve(context);
  late final Analizador _a = Ambito.motor(context);
  late final Acciones _acciones = CapaNieve.de(context).acciones;
  final Voz _voz = Voz.actual;
  final _c = TextEditingController();
  final _barra = ScrollController();
  late var _chat = widget.chat;
  var _tablero = false;

  /// Dictado en marcha, y lo que lleva oído.
  StreamSubscription<Oido>? _dictado;
  var _dictando = '';

  @override
  void initState() {
    super.initState();
    _n.addListener(_bajar);
    _bajar();
  }

  @override
  void dispose() {
    _n.removeListener(_bajar);
    if (_dictado != null) {
      unawaited(_dictado!.cancel());
      unawaited(_voz.detener());
    }
    _c.dispose();
    _barra.dispose();
    super.dispose();
  }

  void _bajar() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_barra.hasClients) _barra.jumpTo(_barra.position.maxScrollExtent);
  });

  void _enviar() {
    if (_n.trabajo != null || _c.text.trim().isEmpty) return;
    unawaited(_n.decir(_c.text).then(_atender));
    _c.clear();
  }

  Future<void> _hacer(Mensaje m, Propuesta p) async {
    if (p is VerTablero && widget.alVerTablero == null) return setState(() => _tablero = true);
    await _atender(await _n.aceptar(m, p, _acciones));
  }

  /// Cumple la orden que se haya dado y enseña el tablero si ha cambiado.
  Future<void> _atender(Mensaje? m) async {
    if (m == null || !mounted) return;
    if (m.tablero) setState(() => _tablero = true);
    if (m.orden case final o?) await _n.aceptar(m, o, _acciones);
  }

  Future<void> _dictar() async {
    try {
      if (!_voz.lista) await _voz.preparar();
      if (!mounted) return;
      if (!_voz.lista) return unawaited(Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaVoz())));
      if (!await _voz.pedirMicrofono()) throw VozNoDisponible(tr('No tengo permiso para usar el micrófono. Puede darlo en los ajustes del teléfono.'));
      if (!mounted) return;
      await _voz.callar();
      setState(() {
        _dictando = '';
        _dictado = _voz.escuchar(pausada: true).listen(
          (o) {
            if (o.libre.isEmpty) return;
            setState(() => _dictando = o.libre);
            if (o.fin) _terminarDictado();
          },
          onError: (Object e) {
            _terminarDictado();
            _n.informar(Mensaje.nieve('$e'));
          },
          onDone: _terminarDictado,
        );
      });
    } on VozNoDisponible catch (e) {
      _n.informar(Mensaje.nieve(e.motivo));
    }
  }

  /// El texto queda en el campo para revisarlo: no se envía solo.
  void _terminarDictado({bool cancelar = false}) {
    final d = _dictado;
    if (d == null) return;
    _dictado = null;
    unawaited(d.cancel());
    unawaited(_voz.detener());
    if (!mounted) return;
    if (!cancelar && _dictando.isNotEmpty) {
      final t = [_c.text.trim(), _dictando].where((x) => x.isNotEmpty).join(' ');
      _c.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
    }
    setState(() => _dictando = '');
  }

  Widget _portada() => FondoPixel(
    child: SafeArea(
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (c.maxHeight - 40).clamp(0, double.infinity)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Paleta.de(context).tinta, width: 3)),
                        child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Pixel('nieve/sentada', tamano: (c.maxHeight * .5).clamp(140, 340), texto: tr('Nieve, sentada'))),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: const ButtonStyle(textStyle: WidgetStatePropertyAll(TextStyle(fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700)), minimumSize: WidgetStatePropertyAll(Size(48, 72))),
                      onPressed: CapaNieve.de(context).llamar,
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Pixel('iconos/llamar', tamano: 36), SizedBox(width: 10), Flexible(child: Text(tr('Hola, Nieve')))]),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _chat = true);
                        _bajar();
                      },
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Pixel('iconos/chat'), SizedBox(width: 10), Flexible(child: Text(tr('Abrir chat')))]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => _chat ? _charla() : _portada();

  Widget _charla() => SafeArea(
    child: ListenableBuilder(
      listenable: Listenable.merge([_n, _a]),
      builder: (context, _) => LayoutBuilder(
        builder: (context, c) {
          final ancha = c.maxWidth >= 840;
          final charla = Column(
            children: [
              _posicion(c.maxHeight, ancha: ancha),
              Expanded(child: _mensajes()),
              _entrada(),
            ],
          );
          if (!ancha) return charla;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: charla),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_resumen(), style: const TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 12), _dibujo()]),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  String _resumen() {
    final p = _n.partida;
    if (!_n.hayPosicion) return tr('Sin posición elegida');
    final turno = _n.posicion.turn == Side.white ? tr('juegan blancas') : tr('juegan negras');
    if (p.indice > 0) return trf('Tras {0}, {1}', [p.textos[p.indice - 1], turno]);
    return p.titulo.isEmpty ? trf('Posición inicial, {0}', [turno]) : '${p.titulo}, $turno';
  }

  Widget _dibujo() => Tablero(posicion: _n.posicion, ultima: _n.partida.ultima, girado: _n.mesa?.persona == Side.black);

  Widget _posicion(double alto, {required bool ancha}) => Column(
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(widget.chat ? 20 : 4, 0, 8, 0),
        child: Row(
          children: [
            if (!widget.chat) IconButton(tooltip: tr('Salir del chat'), onPressed: () => setState(() => _chat = false), icon: const Icon(Icons.arrow_back)),
            Expanded(child: Text(_resumen(), style: Theme.of(context).textTheme.bodySmall)),
            IconButton(tooltip: tr('Llamar a Nieve'), onPressed: CapaNieve.de(context).llamar, icon: const Pixel('iconos/llamar')),
            if (!ancha) IconButton(
              tooltip: _tablero ? tr('Ocultar tablero') : tr('Mostrar tablero'),
              onPressed: () => setState(() => _tablero = !_tablero),
              icon: Icon(_tablero ? Icons.expand_less : Icons.grid_on_outlined),
            ),
          ],
        ),
      ),
      if (_tablero && !ancha) SizedBox(width: (alto * .42).clamp(120, 340), child: _dibujo()),
      const Divider(height: 1),
    ],
  );

  Widget _mensajes() {
    final t = Theme.of(context);
    final l = _n.mensajes;
    return ListView(
      controller: _barra,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        if (l.isEmpty && _n.trabajo == null) ...[
          const Center(child: Nieve('disponible', tamano: 120)),
          const SizedBox(height: 10),
          Text(tr('¿En qué le ayudo?'), textAlign: TextAlign.center, style: t.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            tr('Hábleme de ajedrez como a una amiga. Lo que digo de una posición sale de las reglas, de Stockfish y del libro. Si no sé algo, se lo digo.'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _botones(null, Asistente.ejemplos, centrados: true),
        ],
        for (final m in l) m.deNieve ? _suya(m, ultima: m == l.last) : _mia(m),
        if (_n.trabajo case final e?)
          Semantics(
            liveRegion: true,
            child: Row(children: [Nieve(e, tamano: 64), const SizedBox(width: 10), Expanded(child: Text(e == 'consultando' ? tr('Consultando a Stockfish…') : tr('Pensando…')))]),
          ),
        if (l.isNotEmpty && _n.trabajo == null) Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _n.borrar, child: Text(tr('Borrar conversación')))),
      ],
    );
  }

  Widget _mia(Mensaje m) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      margin: const EdgeInsets.only(left: 48, bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(12)),
      child: Text(m.texto, style: TextStyle(color: Theme.of(context).colorScheme.onPrimary)),
    ),
  );

  Widget _suya(Mensaje m, {required bool ultima}) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: ultima, child: SelectableText(m.texto, style: Theme.of(context).textTheme.bodyLarge)),
        if (Concepto.de(m.concepto) case final c?) Padding(padding: const EdgeInsets.only(top: 12), child: Align(alignment: Alignment.centerLeft, child: MiniTablero.de(c))),
        if (m.fuente != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(m.fuente!, style: Theme.of(context).textTheme.bodySmall)),
        if (!m.usada)
          if (m.propuestas.where((p) => ultima || p is! Preguntar && p is! ElegirPosicion).toList() case final l when l.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: _botones(m, l)),
      ],
    ),
  );

  Widget _botones(Mensaje? m, List<Propuesta> l, {bool centrados = false}) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: centrados ? WrapAlignment.center : WrapAlignment.start,
    children: [
      for (final p in l)
        OutlinedButton(onPressed: _n.trabajo == null ? () => _hacer(m ?? Mensaje.nieve(''), p) : null, child: Text(p.boton)),
    ],
  );

  Widget _entrada() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
    child: _dictado != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.mic, size: 22),
                  const SizedBox(width: 8),
                  Expanded(child: Semantics(liveRegion: true, child: Text(_dictando.isEmpty ? tr('Le escucho…') : _dictando, maxLines: 3, overflow: TextOverflow.ellipsis))),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(onPressed: () => _terminarDictado(cancelar: true), child: Text(tr('Cancelar'))),
                  FilledButton(onPressed: _terminarDictado, child: Text(tr('Listo'))),
                ],
              ),
            ],
          )
        : TextField(
            controller: _c,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _enviar(),
            decoration: InputDecoration(
              labelText: tr('Escribir a Nieve'),
              helperText: Ambito.cupo(context).sinTope ? null : trf('Plan gratis: le quedan {0} minutos de charla hoy.', [Ambito.cupo(context).minutos]),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_voz.disponible) IconButton(tooltip: tr('Dictar'), onPressed: _dictar, icon: const Icon(Icons.mic_none)),
                  IconButton(tooltip: tr('Enviar'), onPressed: _n.trabajo == null ? _enviar : null, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
  );
}
