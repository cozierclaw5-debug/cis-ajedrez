import 'dart:async';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../entreno/seguridad.dart';
import '../ajedrez/explicacion.dart' show mayuscula;
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/sesion.dart';
import '../app.dart';
import '../datos/base.dart';
import '../entreno/libro.dart';
import '../entreno/respuesta.dart';
import '../nieve/asistente.dart' show Lugar;
import '../ui/balanza.dart';
import '../ui/comunes.dart';
import '../ui/dibujo.dart';
import '../ui/efectos.dart';
import '../ui/tablero.dart';
import 'analizar.dart';
import 'libro.dart';
import 'nieve.dart';
import 'notas.dart';

Future<void> abrirEjercicio(BuildContext context, Ejercicio e) =>
    Navigator.push(context, MaterialPageRoute<Estado>(builder: (_) => _pantalla(e)));

Widget _pantalla(Ejercicio e, [Serie? s]) => e.esMate ? PantallaEjercicio(ejercicio: e, serie: s) : PantallaRespuesta(ejercicio: e, serie: s);

/// Lugar de un ejercicio dentro de una tanda.
class Serie {
  const Serie(this.titulo, this.orden, this.total, {this.oculta = false});

  /// No decir el tema antes de responder.
  final bool oculta;
  final String titulo;
  final int orden, total;
  String get boton => orden == total ? tr('Terminar') : trf('Siguiente ({0} de {1})', [orden, total]);
}

/// Hace varios ejercicios seguidos y devuelve cómo salió cada uno. Si se sale antes, la lista es más corta.
Future<List<Estado>> abrirSerie(BuildContext context, List<Ejercicio> l, {required String titulo, bool resumen = true, bool oculta = false}) async {
  final nav = Navigator.of(context), hechos = <Estado>[];
  for (final (i, e) in l.indexed) {
    final r = await nav.push(MaterialPageRoute<Estado>(builder: (_) => _pantalla(e, Serie(titulo, i + 1, l.length, oculta: oculta))));
    if (r == null) break;
    hechos.add(r);
  }
  if (resumen && hechos.length > 1 && nav.mounted) await showDialog<void>(context: nav.context, builder: (c) => _Resumen(titulo, hechos));
  return hechos;
}

/// «¿Segura, Nieve?»: antes de ver la solución. Cerrar sin elegir no anota nada.
Future<Seguridad?> _preguntarSeguridad(BuildContext context) => showDialog<Seguridad>(
  context: context,
  builder: (c) => SimpleDialog(
    title: Text(tr('Antes de ver la solución: ¿qué tan seguro está?')),
    children: [for (final s in Seguridad.values) SimpleDialogOption(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), onPressed: () => Navigator.pop(c, s), child: Text(s.texto, style: const TextStyle(fontSize: 18)))],
  ),
);

/// Cierra la tanda diciendo cómo fue.
class _Resumen extends StatelessWidget {
  const _Resumen(this.titulo, this.hechos);
  final String titulo;
  final List<Estado> hechos;
  @override
  Widget build(BuildContext context) {
    final bien = hechos.where((e) => e == Estado.aprobado || e == Estado.conAyuda).length, fallos = hechos.length - bien;
    return AlertDialog(
      scrollable: true,
      title: Text(trf('{0}: terminado', [titulo])),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sin ningún fallo, Nieve lo celebra.
          if (fallos == 0) ...[
            Image.asset('assets/pixel/nieve/jugando.png', height: 96, filterQuality: FilterQuality.none, excludeFromSemantics: true),
            const SizedBox(height: 8),
          ],
          Text('${trf('Acertó {0} de {1}.', [bien, hechos.length])}${tr(fallos == 0 ? ' ¡Todos! Nieve lo celebra.' : fallos == 1 ? ' El que no salió volverá en su repaso.' : ' Los que no salieron volverán en su repaso.')}'),
        ],
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cerrar')))],
    );
  }
}

/// Botón que cierra un ejercicio: sigue la tanda o pasa al número siguiente del capítulo.
class _Siguiente extends StatelessWidget {
  const _Siguiente(this.e, this.estado, this.serie);
  final Ejercicio e;
  final Estado estado;
  final Serie? serie;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () async {
      final nav = Navigator.of(context);
      if (serie != null) return nav.pop(estado);
      final n = await Ambito.de(context).buscarEjercicio('${e.number + 1}', capitulo: e.capitulo);
      if (n == null) return nav.pop(estado);
      await nav.pushReplacement(MaterialPageRoute<Estado>(builder: (_) => _pantalla(n)));
    },
    child: Text(serie?.boton ?? tr('Siguiente ejercicio')),
  );
}

/// Resultado con icono y explicación.
class _Marca extends StatelessWidget {
  const _Marca(this.estado, this.explicacion);
  final Estado estado;
  final String explicacion;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: t.colorScheme.primary,
              foregroundColor: t.colorScheme.onPrimary,
              child: Icon(switch (estado) { Estado.aprobado || Estado.conAyuda => Icons.check, Estado.repetir => Icons.replay, Estado.incorrecto => Icons.close, _ => Icons.more_horiz }),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(estado.texto, style: t.textTheme.headlineMedium)),
          ],
        ),
        const SizedBox(height: 8),
        Text(explicacion),
        const SizedBox(height: 10),
      ],
    );
  }
}

enum _Fase { preparar, jugar, resultado }

class PantallaEjercicio extends StatefulWidget {
  const PantallaEjercicio({super.key, required this.ejercicio, this.serie});
  final Ejercicio ejercicio;
  final Serie? serie;
  @override
  State<PantallaEjercicio> createState() => _PantallaEjercicioState();
}

class _PantallaEjercicioState extends State<PantallaEjercicio> {
  late final _repo = Ambito.de(context);
  late final _e = widget.ejercicio;
  late final _s = Sesion(fen: _e.positionFen, mateEn: _e.mateIn, lineaPrincipal: _e.solutionData.split(' '));
  final _texto = TextEditingController();
  final _foco = FocusNode();
  final _reloj = Stopwatch();
  late final _nieve = Ambito.nieve(context);
  Lugar _lugar() => (ejercicio: _e.exerciseId, edicion: null, pagina: null);
  final _control = ControlTablero();
  final _pizarra = Pizarra();
  Timer? _tic;
  late DateTime _inicio;
  var _fase = _Fase.preparar;
  var _modo = Modo.fisico;
  var _referencia = false, _guardando = false;
  NormalMove? _pendiente;
  Seguridad? _seguridad;
  var _preguntado = false;
  List<NormalMove> _dudas = const [];
  String? _mensaje;

  String get _rival => tr(_s.inicial.turn == Side.white ? 'negras' : 'blancas');

  @override
  void initState() {
    super.initState();
    _nieve.lugares.add(_lugar);
  }

  @override
  void dispose() {
    _nieve.lugares.remove(_lugar);
    _tic?.cancel();
    _pizarra.dispose();
    _texto.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _comenzar(Modo m) => setState(() {
    _modo = m;
    _fase = _Fase.jugar;
    _inicio = _repo.ahora();
    _reloj.start();
    _tic = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  });

  void _leer() {
    final t = _texto.text;
    setState(() {
      _pendiente = null;
      _dudas = const [];
      switch (leerJugada(_s.posicion, t)) {
        case LecturaUnica(:final jugada):
          _mensaje = null;
          _pendiente = jugada;
        case LecturaAmbigua(:final opciones):
          _mensaje = trf('«{0}» puede ser más de una jugada. ¿Cuál quiere?', [t.trim()]);
          _dudas = opciones;
        case LecturaIlegal():
          _mensaje = t.trim().isEmpty ? tr('Escriba una jugada, por ejemplo Cc6.') : trf('«{0}» no es una jugada legal en esta posición.', [t.trim()]);
      }
    });
  }

  Future<void> _aplicar(NormalMove m) async {
    if (!_preguntado && preguntaSeguridad(Ambito.prefs(context), _e)) {
      _preguntado = true;
      _reloj.stop();
      _seguridad = await _preguntarSeguridad(context);
      if (!mounted) return;
      _reloj.start();
    }
    final san = sanEspanol(_s.posicion, m);
    final destino = destinoReal(_s.posicion, m);
    final v = _s.jugar(m);
    setState(() {
      _pendiente = null;
      _dudas = const [];
      if (v != Veredicto.incorrecta) _texto.clear();
      _mensaje = switch (v) {
        Veredicto.incorrecta => trf('{0} es legal, pero no fuerza el mate en {1}. Pruebe otra jugada.', [san, _s.restantes]),
        Veredicto.correcta => trf('Bien. Las {0} responden {1}.', [_rival, sanEspanol(_antesDeUltima(), _s.jugadas.last)]),
        Veredicto.mate => null,
      };
    });
    if (v == Veredicto.incorrecta) _control.error(m);
    if (v == Veredicto.correcta) _control.acierto(destino);
    if (v == Veredicto.mate) {
      await _terminar();
    } else if (_modo == Modo.fisico) {
      _foco.requestFocus();
    }
  }

  Position _antesDeUltima() => _s.jugadas.take(_s.jugadas.length - 1).fold<Position>(_s.inicial, (p, m) => p.play(m));

  Future<void> _terminar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    _reloj.stop();
    _tic?.cancel();
    try {
      await _repo.guardarIntento(ejercicio: _e.exerciseId, modo: _modo, sesion: _s, inicio: _inicio, tiempo: _reloj.elapsed);
      if (_seguridad case final s? when mounted) await anotarMarca(Ambito.prefs(context), _e.exerciseId, s, _s.estado == Estado.aprobado || _s.estado == Estado.conAyuda, _repo.ahora());
      await _control.reposo(); // Que se vea el mate antes del resultado.
      if (mounted) setState(() => _fase = _Fase.resultado);
    } catch (e) {
      if (mounted) avisar(context, trf('No se pudo guardar el intento. Pulse Finalizar para volver a intentarlo. ({0})', [e]));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _finalizar() async {
    if (_s.resuelto) return _terminar();
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('¿Finalizar sin resolver?')),
        content: Text(tr('Puede dejarlo como intentado, o ver la solución y marcarlo como incorrecto.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Seguir pensando'))),
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Dejarlo'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Ver solución'))),
        ],
      ),
    );
    if (r == null || !mounted) return;
    _s.solucionVista = r;
    await _terminar();
  }

  void _pausar() => setState(() => _reloj.isRunning ? _reloj.stop() : _reloj.start());

  Future<void> _deshacer() async {
    final si = await confirmar(
      context,
      titulo: tr('¿Deshacer la última jugada?'),
      texto: _modo == Modo.fisico ? tr('Retire también en su tablero su jugada y la respuesta del rival.') : tr('Se retiran su jugada y la respuesta del rival.'),
      si: tr('Deshacer'),
    );
    if (si && mounted) {
      setState(() {
        _s.deshacer();
        _mensaje = null;
        _pendiente = null;
        _dudas = const [];
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _fase != _Fase.jugar,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) _finalizar();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.serie == null ? _e.nombre : trf('{0}, {1} de {2}', [widget.serie!.titulo, widget.serie!.orden, widget.serie!.total])),
        actions: [
          if (_fase == _Fase.jugar)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text(
                  '${'${_reloj.elapsed.inMinutes}'.padLeft(2, '0')}:${'${_reloj.elapsed.inSeconds % 60}'.padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ),
            ),
        ],
      ),
      body: switch (_fase) {
        _Fase.preparar => _preparar(),
        _Fase.jugar => _jugar(),
        _Fase.resultado => _resultado(),
      },
    ),
  );

  Widget _listas() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, b) in [Side.white, Side.black].indexed) ...[
        if (i == 1) const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${tr(b == Side.white ? 'Blancas' : 'Negras')} (${piezasDe(_s.inicial, b).length})', style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
              for (final p in piezasDe(_s.inicial, b))
                Container(
                  constraints: const BoxConstraints(minHeight: 34),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerTheme.color!))),
                  child: Row(
                    children: [
                      Expanded(child: Text(mayuscula(tr(p.nombre)), style: const TextStyle(fontSize: 16))),
                      Text(p.casilla, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _tablero({bool mover = false}) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: _ConBarra(
        _pizarra,
        ArmarTablero(
        partida: _s,
        child: Tablero(
          control: _control,
          pizarra: _pizarra,
          posicion: _s.posicion,
          ultima: _s.jugadas.lastOrNull,
          alMover: mover && _reloj.isRunning ? (op) => op.length == 1 ? _aplicar(op.single) : setState(() { _dudas = op; _mensaje = tr('¿En qué pieza corona?'); }) : null,
        ),
        ),
        _s.posicion,
      ),
    ),
  );

  Widget _preparar() {
    final t = Theme.of(context);
    return Pagina(
      ancho: 620,
      hijos: [
        Text(_e.exerciseId, style: t.textTheme.bodySmall!.copyWith(color: t.colorScheme.tertiary, fontWeight: FontWeight.w600)),
        Text(trf('Juegan {0}. Mate en {1}.', [tr(_e.sideToMove == 'w' ? 'blancas' : 'negras'), _e.mateIn]), style: t.textTheme.titleLarge),
        if (!(widget.serie?.oculta ?? false)) Text('${_e.nombre}. ${_e.lugar}', style: t.textTheme.bodySmall),
        const SizedBox(height: 18),
        _listas(),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr('Mostrar tablero de referencia'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          subtitle: Text(tr('Oculto para que practique las coordenadas')),
          value: _referencia,
          onChanged: (v) => setState(() => _referencia = v),
        ),
        if (_referencia) _tablero(),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () => _comenzar(Modo.fisico), icon: const Icon(Icons.play_arrow), label: Text(tr('Comenzar con tablero físico'))),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => _comenzar(Modo.digital), child: Text(tr('Resolver en pantalla'))),
      ],
    );
  }

  Widget _jugar() {
    final t = Theme.of(context);
    final activo = _reloj.isRunning && !_guardando;
    final p = _pendiente;
    return Pagina(
      ancho: 620,
      hijos: [
        Text(trf('Juegan {0}. Mate en {1}.', [tr(_s.inicial.turn == Side.white ? 'blancas' : 'negras'), _s.restantes]), style: t.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (!_reloj.isRunning && !_guardando)
          Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Text(tr('En pausa. El tiempo no corre y la posición está oculta.'), textAlign: TextAlign.center))
        else ...[
          if (_modo == Modo.digital || _referencia) ...[_tablero(mover: _modo == Modo.digital), const SizedBox(height: 14)],
          if (p != null) ...[
            Center(child: Nieve('confirmar', tamano: 112)),
            Text(sanEspanol(_s.posicion, p), textAlign: TextAlign.center, style: t.textTheme.displaySmall),
            Text('${describir(_s.posicion, p)}.', textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () { setState(() => _pendiente = null); _foco.requestFocus(); }, child: Text(tr('No, corregir')))),
                const SizedBox(width: 10),
                Expanded(child: FilledButton(autofocus: true, onPressed: activo ? () => _aplicar(p) : null, child: Text(tr('Sí, aplicar')))),
              ],
            ),
          ] else if (_modo == Modo.fisico)
            TextField(
              controller: _texto,
              focusNode: _foco,
              autofocus: true,
              autocorrect: false,
              enabled: activo,
              onSubmitted: (_) => _leer(),
              decoration: InputDecoration(
                labelText: tr('Escribir la jugada'),
                hintText: tr('Por ejemplo, Cc6 o caballo c6'),
                suffixIcon: IconButton(tooltip: tr('Leer jugada'), onPressed: _leer, icon: const Icon(Icons.arrow_forward)),
              ),
            ),
          if (_mensaje != null) Padding(padding: const EdgeInsets.only(top: 14), child: Semantics(liveRegion: true, child: Text(_mensaje!, style: t.textTheme.bodyLarge))),
          if (_dudas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 8, runSpacing: 8, children: [for (final m in _dudas) OutlinedButton(onPressed: activo ? () => _aplicar(m) : null, child: Text(describir(_s.posicion, m)))]),
            ),
        ],
        Titulo(tr('Jugadas')),
        Text(_s.jugadas.isEmpty ? tr('Aún no hay jugadas confirmadas.') : _s.texto),
        const SizedBox(height: 16),
        BarraIconos([
          (icono: 'deshacer', texto: tr('Deshacer'), accion: activo && _s.jugadas.isNotEmpty ? _deshacer : null),
          (icono: 'pista', texto: tr('Pista'), accion: activo ? () => setState(() => _mensaje = _s.pedirAyuda()) : null),
          (icono: 'pensar', texto: _reloj.isRunning ? tr('Pausar') : tr('Reanudar'), accion: _guardando ? null : _pausar),
          (icono: 'comprobar', texto: tr('Finalizar'), accion: _guardando ? null : _finalizar),
        ]),
      ],
    );
  }

  /// Su línea si lo resolvió; si no, la del libro.
  Partida _linea(bool bien) => Partida.desdeUci(_e.positionFen, bien ? _s.jugadas.map((m) => m.uci).join(' ') : _e.solutionData, titulo: _e.nombre, indice: 0);

  Widget _resultado() {
    final e = _s.estado;
    final bien = _s.resuelto;
    return Pagina(
      ancho: 620,
      hijos: [
        _Marca(e, switch (e) {
          Estado.aprobado => tr('Comprobado por la app: resuelto sin errores ni ayudas.'),
          Estado.conAyuda => tr('Comprobado por la app: la solución es correcta y usó ayuda.'),
          Estado.repetir => tr('La solución es correcta, pero hubo errores antes. Volverá en su repaso.'),
          Estado.incorrecto => tr('Estudie la solución. Volverá en su repaso.'),
          _ => tr('Queda como intentado. No se muestra la solución.'),
        }),
        if (bien) Fila(tr('Su línea'), sub: _s.texto),
        if (bien || e == Estado.incorrecto) ...[Fila(tr('Solución del libro'), sub: _e.solutionExplanation), Fila(tr('Patrón'), valor: _e.pattern)],
        Fila(tr('Tiempo'), valor: duracion(_reloj.elapsed)),
        Fila(tr('Errores'), valor: _s.errores == 0 ? tr('Ninguno') : '${_s.errores}'),
        Fila(tr('Ayudas'), valor: _s.ayudas == 0 ? tr('Ninguna') : '${_s.ayudas}'),
        if (bien) ...[const SizedBox(height: 16), _tablero()],
        const SizedBox(height: 18),
        _Siguiente(_e, e, widget.serie),
        const SizedBox(height: 10),
        if (bien || e == Estado.incorrecto) ...[
          OutlinedButton.icon(
            onPressed: () {
              Ambito.motor(context).abrir(_linea(bien));
              abrirNieve(context, pregunta: 'Explica la solución'); // Nieve entiende la petición en español.
            },
            icon: const Icon(Icons.pets_outlined),
            label: Text(tr('Que Nieve la explique')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => abrirAnalisis(context, _linea(bien)),
            icon: const Icon(Icons.bar_chart),
            label: Text(tr('Analizar con el motor')),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(onPressed: () => editarNota(context, ejercicio: _e.exerciseId), icon: const Icon(Icons.note_add_outlined), label: Text(tr('Añadir una nota'))),
      ],
    );
  }
}

/// Ejercicio que se responde con una opción, por escrito o con palabras propias.
class PantallaRespuesta extends StatefulWidget {
  const PantallaRespuesta({super.key, required this.ejercicio, this.serie});
  final Ejercicio ejercicio;
  final Serie? serie;
  @override
  State<PantallaRespuesta> createState() => _PantallaRespuestaState();
}

class _PantallaRespuestaState extends State<PantallaRespuesta> {
  late final _repo = Ambito.de(context);
  late final _e = widget.ejercicio;
  late final _forma = formaDe(_e);
  late final _inicio = _repo.ahora();
  final _reloj = Stopwatch()..start();
  final _texto = TextEditingController();
  late var _diagrama = diagramaVisible(_e);
  String? _aviso, _respuesta;
  Estado? _estado;
  var _autocalificado = false, _guardando = false;
  Seguridad? _seguridad;
  var _preguntado = false;
  final _pizarra = Pizarra();

  /// Evaluación que marca la balanza.
  var _ventaja = 0;
  late final _nieve = Ambito.nieve(context);
  Lugar _lugar() => (ejercicio: _e.exerciseId, edicion: null, pagina: null);

  @override
  void initState() {
    super.initState();
    _nieve.lugares.add(_lugar);
    _inicio; // El tiempo cuenta desde que se abre.
  }

  @override
  void dispose() {
    _nieve.lugares.remove(_lugar);
    _texto.dispose();
    _pizarra.dispose();
    super.dispose();
  }

  /// [valor] es lo que se corrige y [leido], lo que se enseña después.
  Future<void> _preguntar() async {
    if (_preguntado || !preguntaSeguridad(Ambito.prefs(context), _e)) return;
    _preguntado = true;
    _seguridad = await _preguntarSeguridad(context);
  }

  Future<void> _responder(String valor, [String? leido]) async {
    if (_forma is! Libre) {
      final c = corregir(_e, valor);
      if (c.aviso != null) return setState(() => _aviso = c.aviso);
      await _preguntar();
      if (!mounted) return;
      if (c.nota != Juicio.autocalificar) {
        _respuesta = leido ?? valor.trim();
        return _guardar(c.nota == Juicio.bien ? Estado.aprobado : Estado.incorrecto);
      }
    }
    await _preguntar();
    if (!mounted) return;
    setState(() {
      _reloj.stop();
      _aviso = null;
      _respuesta = leido ?? valor.trim();
      _autocalificado = true;
    });
  }

  Future<void> _guardar(Estado e) async {
    if (_guardando) return;
    setState(() => _guardando = true);
    _reloj.stop();
    try {
      await _repo.guardarRespuesta(ejercicio: _e.exerciseId, estado: e, autocalificado: _autocalificado, inicio: _inicio, tiempo: _reloj.elapsed > const Duration(minutes: 30) ? const Duration(minutes: 30) : _reloj.elapsed);
      if (_seguridad case final s? when mounted) await anotarMarca(Ambito.prefs(context), _e.exerciseId, s, e == Estado.aprobado, _repo.ahora());
      if (mounted) setState(() => _estado = e);
    } catch (x) {
      if (mounted) avisar(context, trf('No se pudo guardar la respuesta. Vuelva a intentarlo. ({0})', [x]));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _marco(Tablero tablero) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: _ConBarra(_pizarra, tablero, tablero.posicion)),
  );

  Widget _tablero({bool mover = false}) => _marco(Tablero(pizarra: _pizarra, posicion: _e.diagrama!, marcas: {if (_e.datos['piece_square'] case final String c) Square.fromName(c): colorOro}, alMover: mover ? (op) => op.length == 1 ? _responder(sanEspanol(_e.diagrama!, op.single)) : setState(() => _aviso = trf('¿En qué pieza corona? Escríbalo, por ejemplo {0}.', [sanEspanol(_e.diagrama!, op.first)])) : null));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final visto = _estado != null || _respuesta != null;
    final escrita = _forma is Escrita ? _forma : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.serie == null ? _e.nombre : trf('{0}, {1} de {2}', [widget.serie!.titulo, widget.serie!.orden, widget.serie!.total]))),
      body: Pagina(
        key: ValueKey(visto), // Al responder, vuelve arriba.
        ancho: 620,
        hijos: [
          if (_estado case final e?)
            _Marca(e, switch ((e, _autocalificado)) {
              (Estado.aprobado, true) => tr('Según su propia valoración.'),
              (Estado.aprobado, false) => tr('Comprobado por la app: su respuesta es la del libro.'),
              _ => tr('Estudie la solución. Volverá en su repaso.'),
            }),
          if (visto || !(widget.serie?.oculta ?? false)) ...[
            Text(_e.nombreBloque, style: t.textTheme.titleMedium),
            Text('${_e.nombre}. ${_e.lugar}', style: t.textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          Text(_e.statement, style: t.textTheme.titleLarge),
          if (_e.kind == 'cambio' && !visto) Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr('¿Cuántos puntos gana o pierde? Peón 1, caballo 3, alfil 3, torre 5, dama 9. Si pierde, escriba un número negativo.'), style: t.textTheme.bodyLarge)),
          if (_e.diagrama != null) ...[
            if (!visto && (_e.kind == 'reconstruir' || !posicionSecreta(_e) && !diagramaVisible(_e)))
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr('Mostrar tablero'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                subtitle: Text(_e.kind == 'reconstruir' ? tr('Apáguelo cuando la haya mirado') : tr('Pruebe antes a montar la posición')),
                value: _diagrama,
                onChanged: (v) => setState(() => _diagrama = v),
              ),
            const SizedBox(height: 12),
            if (_diagrama || visto) _tablero(mover: !visto && (escrita?.tablero ?? false)),
            if ((_diagrama || _e.nombreBloque.contains('sin diagrama')) && !_e.desdeLejos && !_e.statement.contains(_e.positionDescription)) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_e.positionDescription, style: t.textTheme.bodySmall)),
          ],
          if (_e.datos.containsKey('fen_a'))
            for (final l in ['a', 'b']) ...[
              Padding(padding: const EdgeInsets.only(top: 12, bottom: 6), child: Text(trf('Posición {0}', [l.toUpperCase()]), style: t.textTheme.titleMedium)),
              _marco(Tablero(pizarra: _pizarra, posicion: posicionDesdeFen(_e.datos['fen_$l'] as String))),
            ],
          const SizedBox(height: 16),
          if (!visto) ..._hoja(t) else ..._solucion(t),
        ],
      ),
    );
  }

  List<Widget> _hoja(ThemeData t) => [
    switch (_forma) {
      Opciones(:final lista) when lista.length == 7 && lista.first.$1.toLowerCase() == 'igualdad' => _balanza(lista),
      Opciones(:final lista) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [for (final (valor, texto) in lista) OutlinedButton(onPressed: _guardando ? null : () => _responder(valor, texto), child: Text(texto))],
      ),
      final f => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (f is Escrita && f.tablero)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_diagrama ? tr('Mueva la pieza en el tablero o escriba la jugada: R rey, D dama, T torre, A alfil, C caballo y la casilla.') : tr('Encienda «Mostrar tablero» para mover la pieza, o escriba la jugada: R rey, D dama, T torre, A alfil, C caballo y la casilla.')),
            ),
          TextField(
            controller: _texto,
            autocorrect: f is Libre,
            minLines: 1,
            maxLines: f is Libre ? 4 : 1,
            onSubmitted: f is Libre ? null : (x) => _responder(x),
            decoration: InputDecoration(labelText: tr('Su respuesta'), hintText: f is Escrita ? f.ejemplo : tr('Con sus palabras')),
          ),
          if (f is Escrita) Text(f.ejemplo, style: t.textTheme.bodySmall),
          const SizedBox(height: 12),
          FilledButton(onPressed: _guardando ? null : () => _responder(_texto.text), child: Text(f is Libre ? tr('Ver la solución') : tr('Comprobar'))),
        ],
      ),
    },
    if (_aviso != null) Padding(padding: const EdgeInsets.only(top: 12), child: Semantics(liveRegion: true, child: Text(_aviso!, style: t.textTheme.bodyLarge))),
    if (_e.positionFen.isEmpty) ...[const SizedBox(height: 16), _pagina()],
  ];

  /// [lista] trae la igualdad, las tres ventajas de las blancas y las tres de las negras.
  Widget _balanza(List<(String, String)> lista) {
    (String, String) de(int v) => lista[v < 0 ? 3 - v : v];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('Arrastre la línea hacia quien esté mejor.')),
        Balanza(valor: _ventaja, texto: (v) => de(v).$2, alCambiar: _guardando ? null : (v) => setState(() => _ventaja = v)),
        const SizedBox(height: 12),
        FilledButton(onPressed: _guardando ? null : () => _responder(de(_ventaja).$1, de(_ventaja).$2), child: Text(tr('Comprobar'))),
      ],
    );
  }

  /// Algunos enunciados se apoyan en una tabla o en un dibujo de la página.
  Widget _pagina() => OutlinedButton.icon(
    onPressed: () async {
      final u = (await _repo.capitulos()).firstWhere((c) => c.clave == _e.capitulo);
      if (mounted) await abrirLector(context, pagina: _e.page, edicion: u.edicion.editionId);
    },
    icon: const Icon(Icons.menu_book_outlined),
    label: Text(trf('Ver la página {0} del libro', [_e.page])),
  );

  /// Como se habría visto entre las opciones; si no las hay, como se escribe.
  String get _correcta {
    final r = respuestaModelo(_e);
    return switch (_forma) {
      Opciones(:final lista) => lista.where((o) => o.$1 == r).firstOrNull?.$2 ?? r,
      _ => r,
    };
  }

  List<Widget> _solucion(ThemeData t) => [
    if (_respuesta?.isNotEmpty ?? false) Fila(tr('Su respuesta'), sub: _respuesta),
    if (_estado == Estado.incorrecto && !_autocalificado) Fila(tr('Respuesta correcta'), sub: _correcta),
    Fila(tr('Solución del libro'), sub: _e.solutionExplanation),
    const SizedBox(height: 16),
    if (_estado == null) ...[
      Text(tr('Compare su respuesta con la del libro. ¿Cómo le fue?'), style: t.textTheme.bodyLarge),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton(onPressed: _guardando ? null : () => _guardar(Estado.aprobado), child: Text(tr('La acerté'))),
          OutlinedButton(onPressed: _guardando ? null : () => _guardar(Estado.repetir), child: Text(tr('A medias'))),
          OutlinedButton(onPressed: _guardando ? null : () => _guardar(Estado.incorrecto), child: Text(tr('No la acerté'))),
        ],
      ),
    ] else ...[
      _Siguiente(_e, _estado!, widget.serie),
      const SizedBox(height: 10),
      if (_e.positionFen.isNotEmpty && _e.kind != 'legalidad') ...[
        OutlinedButton.icon(onPressed: () => abrirAnalisis(context, Partida.desdeUci(_e.positionFen, '', titulo: _e.nombre)), icon: const Icon(Icons.bar_chart), label: Text(tr('Analizar con el motor'))),
        const SizedBox(height: 10),
      ],
      OutlinedButton.icon(onPressed: () => editarNota(context, ejercicio: _e.exerciseId), icon: const Icon(Icons.note_add_outlined), label: Text(tr('Añadir una nota'))),
    ],
  ];
}

/// Tablero con lo necesario para dibujar debajo.
class _ConBarra extends StatelessWidget {
  const _ConBarra(this.pizarra, this.tablero, this.posicion);
  final Pizarra pizarra;
  final Widget tablero;
  final Position posicion;
  @override
  Widget build(BuildContext context) => Column(children: [tablero, BarraDibujo(pizarra, posicion: posicion)]);
}
