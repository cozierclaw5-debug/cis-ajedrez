import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../app.dart';
import '../datos/base.dart';
import '../datos/repositorio.dart';
import '../entreno/libro.dart';
import '../nieve/audiolibro.dart' show tiempoDicho;
import '../nieve/estudio.dart';
import '../nieve/asistente.dart' show Lugar, Mensaje, Preguntar;
import '../ui/comunes.dart';
import '../ui/nieve_live.dart';
import '../ui/pixel.dart';
import 'cuenta.dart';
import 'ejercicio.dart';
import 'nieve.dart';
import 'notas.dart';
import '../idioma/idioma.dart';

/// Abre el libro. Sin [edicion]: con página, el capítulo 17; sin ella, lo último leído.
Future<void> abrirLector(BuildContext context, {int? pagina, String? edicion}) async {
  final repo = Ambito.de(context);
  final nav = Navigator.of(context);
  final leida = pagina == null ? await repo.lecturaActual(edicion) : null;
  final id = edicion ?? leida?.editionId ?? repo.edicionInicial;
  if (!repo.edicionAbierta(id)) {
    if (context.mounted) await abrirCuenta(context);
    return;
  }
  final e = await repo.edicion(id);
  final secciones = await repo.secciones(id);
  await nav.push(MaterialPageRoute<void>(builder: (_) => Lector(edicion: e, secciones: secciones, inicial: pagina ?? leida?.lastPage ?? 1)));
}

class PantallaLibro extends StatefulWidget {
  const PantallaLibro({super.key});
  @override
  State<PantallaLibro> createState() => _PantallaLibroState();
}

class _PantallaLibroState extends State<PantallaLibro> {
  late final _repo = Ambito.de(context);
  late final _capitulos = _repo.capitulos();
  late final _lecturas = _repo.lecturas();
  late final _marcadores = _repo.marcadores();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _capitulos,
    builder: (context, c) => StreamBuilder(
      stream: _lecturas,
      builder: (context, l) => Pagina(
        hijos: [
          for (var v = 1; v < titulosVolumen.length; v++) _volumen(context, v, [for (final x in c.data ?? const <Capitulo>[]) if (x.volumen == v) x], l.data ?? const []),
          StreamBuilder(
            stream: _marcadores,
            builder: (context, m) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (m.data?.isNotEmpty ?? false) Titulo(tr('Marcadores')),
                for (final x in m.data ?? const <Marcador>[]) Fila(trf('Página {0}', [x.page]), sub: nombreEdicion(x.editionId), icono: Icons.bookmark, alPulsar: () => abrirLector(context, pagina: x.page, edicion: x.editionId)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _volumen(BuildContext context, int v, List<Capitulo> capitulos, List<AvanceLectura> lecturas) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Image.asset('assets/pixel/portadas/portada-volumen-$v.png', width: 84, filterQuality: FilterQuality.medium, excludeFromSemantics: true),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trf('Volumen {0}', [romanos[v]]), style: t.textTheme.bodySmall),
                      Text(tr(titulosVolumen[v]), style: t.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      if (_repo.abierto(v)) Text(capitulos.length == 1 ? tr('1 capítulo') : trf('{0} capítulos', [capitulos.length]), style: t.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            if (capitulos.isNotEmpty || !_repo.abierto(v)) const SizedBox(height: 8),
            if (!_repo.abierto(v)) const FaltaVolumen(),
            for (final c in capitulos) _capitulo(context, c, lecturas.where((x) => x.editionId == c.edicion.editionId).firstOrNull),
          ],
        ),
      ),
    );
  }

  Widget _capitulo(BuildContext context, Capitulo c, AvanceLectura? l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Fila(c.nombre, sub: l == null ? trf('{0} páginas', [c.edicion.pages]) : trf('Página {0} de {1}', [l.lastPage, c.edicion.pages]), alPulsar: () => abrirLector(context, edicion: c.edicion.editionId)),
      if (l != null) LinearProgressIndicator(value: l.furthestPage / c.edicion.pages, semanticsLabel: trf('Avance del capítulo {0}', [c.numero]), backgroundColor: Theme.of(context).colorScheme.outlineVariant),
    ],
  );
}

/// Lo que Nieve está leyendo en voz alta, con sus botones. No se ve si no lee.
class BarraAudio extends StatelessWidget {
  const BarraAudio({super.key});
  @override
  Widget build(BuildContext context) {
    final a = Ambito.audiolibro(context);
    return ListenableBuilder(
      listenable: a,
      builder: (context, _) {
        if (!a.abierto && a.fallo == null) return const SizedBox.shrink();
        final t = a.actual;
        final linea = a.fallo != null
            ? tr('La voz del teléfono dejó de responder. Pídame otra vez el audiolibro.')
            : '${t?.tema ?? ''}${a.suelto || t == null ? '' : ' · ${trf('página {0}', [t.pagina])}'}${a.quedan == null ? '' : ' · ${trf('quedan {0}', [tiempoDicho(a.quedan!)])}'}';
        return Material(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.headphones, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(linea, maxLines: 2, overflow: TextOverflow.ellipsis)),
                if (a.abierto) ...[
                  IconButton(tooltip: a.sonando ? tr('Pausar') : tr('Seguir'), onPressed: a.sonando ? a.pausar : a.seguir, icon: Icon(a.sonando ? Icons.pause : Icons.play_arrow)),
                  IconButton(tooltip: tr('Parar'), onPressed: a.parar, icon: const Icon(Icons.stop)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class Lector extends StatefulWidget {
  const Lector({super.key, required this.edicion, required this.secciones, required this.inicial});
  final Edicion edicion;
  final List<Ubicacion> secciones;
  final int inicial;
  @override
  State<Lector> createState() => _LectorState();
}

class _LectorState extends State<Lector> {
  final _pdf = PdfViewerController();

  /// Ruta del capítulo si vino con el plan; nula si va dentro de la app.
  late final _bajado = Ambito.cuenta(context).rutaBajada(widget.edicion.fileUri);
  late final _repo = Ambito.de(context);
  late final _marcadores = _repo.marcadores();
  late final _ejercicios = _repo.ejercicios();
  late var _pagina = widget.inicial;
  Timer? _guardar;
  late final _inicio = _repo.ahora();
  late final AppLifecycleListener _ciclo;
  late final _nieve = Ambito.nieve(context);
  late final _audio = Ambito.audiolibro(context);

  /// La página sigue a la voz cuando esta cambia de página; entre medias se puede hojear.
  int? _oida;
  void _seguirAudio() {
    final a = _audio.actual;
    if (!_audio.sonando || a == null || a.edicion != widget.edicion.editionId || a.pagina == _oida) return;
    _oida = a.pagina;
    if (a.pagina != _pagina) _ir(a.pagina);
  }

  Lugar _lugar() => (ejercicio: null, edicion: widget.edicion.editionId, pagina: _pagina);

  // Tiempo de lectura: cada página cuenta como mucho cinco minutos, por si el libro se queda abierto.
  final _enPagina = Stopwatch()..start();
  var _leido = Duration.zero;
  void _sumar() {
    const tope = Duration(minutes: 5);
    _leido += _enPagina.elapsed > tope ? tope : _enPagina.elapsed;
    _enPagina.reset();
  }

  @override
  void initState() {
    super.initState();
    _nieve.lugares.add(_lugar);
    _audio.addListener(_seguirAudio);
    _inicio; // El tiempo cuenta desde que se abre.
    _ciclo = AppLifecycleListener(onHide: _enPagina.stop,
      onShow: () {
        _enPagina.start();
        unawaited(_audio.alDia());
      },
    );
    unawaited(_repo.guardarPagina(widget.edicion.editionId, _pagina));
  }

  void _cambio(int? p) {
    if (p == null || p == _pagina) return;
    _sumar();
    setState(() => _pagina = p);
    // Se espera a que la página se detenga para no anotar las que solo pasan de largo.
    _guardar?.cancel();
    _guardar = Timer(const Duration(milliseconds: 700), () => _repo.guardarPagina(widget.edicion.editionId, p));
  }

  late final _clave = claveCapitulo(widget.secciones.first.volume, widget.secciones.first.chapter);

  void _ir(int p) {
    if (_pdf.isReady && p >= 1 && p <= widget.edicion.pages) unawaited(_pdf.goToPage(pageNumber: p));
  }

  @override
  void dispose() {
    _nieve.lugares.remove(_lugar);
    _audio.removeListener(_seguirAudio);
    _ciclo.dispose();
    _sumar();
    // Un vistazo de menos de un minuto no cuenta como práctica.
    if (_leido >= const Duration(minutes: 1)) unawaited(_repo.guardarPractica('lectura', inicio: _inicio, tiempo: _leido, detalle: nombreEdicion(widget.edicion.editionId)));
    if (_guardar?.isActive ?? false) {
      _guardar!.cancel();
      unawaited(_repo.guardarPagina(widget.edicion.editionId, _pagina));
    }
    super.dispose();
  }

  Widget _indice({bool cerrar = false}) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(tr('Índice'), style: Theme.of(context).textTheme.titleMedium),
      for (final u in widget.secciones)
        Fila(
          u.topic,
          valor: '${u.pageStart}',
          alPulsar: () {
            if (cerrar) Navigator.pop(context);
            _ir(u.pageStart);
          },
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final ancha = MediaQuery.sizeOf(context).width >= 900;
    final seccion = widget.secciones.lastWhere((u) => u.pageStart <= _pagina);
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(seccion.topic, overflow: TextOverflow.ellipsis),
            Text(nombreEdicion(widget.edicion.editionId), style: t.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
          ],
        ),
        actions: [
          StreamBuilder(
            stream: _marcadores,
            builder: (_, s) {
              final on = s.data?.any((m) => m.page == _pagina && m.editionId == widget.edicion.editionId) ?? false;
              return IconButton(
                tooltip: on ? tr('Quitar marcador') : tr('Marcar esta página'),
                onPressed: () => _repo.alternarMarcador(widget.edicion.editionId, _pagina),
                icon: Icon(on ? Icons.bookmark : Icons.bookmark_border),
              );
            },
          ),
          IconButton(tooltip: tr('Estudiar con Nieve'), onPressed: () => _estudiar(), icon: const Icon(Icons.pets_outlined)),
          IconButton(
            tooltip: tr('Añadir nota a esta página'),
            onPressed: () => editarNota(context, edicion: widget.edicion.editionId, pagina: _pagina),
            icon: const Icon(Icons.note_add_outlined),
          ),
          if (!ancha)
            IconButton(
              tooltip: tr('Índice'),
              onPressed: () => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => _indice(cerrar: true)),
              icon: const Icon(Icons.list),
            ),
        ],
      ),
      body: NieveLive(
        saludo: trf('¿Prefiere escuchar? Escríbame «{0}», o sin tiempo y me avisa cuando quiera parar.', [tr('activa el audiolibro por 1 hora y 25 minutos')]),
        pensando: tr('Buscando en el libro…'),
        atajos: [tr('Activa el audiolibro por 30 minutos'), tr('Activa el audiolibro')],
        child: Column(children: [const BarraAudio(), Expanded(child: Row(
        children: [
          if (ancha) SizedBox(width: 260, child: _indice()),
          Expanded(
            child: PdfViewer(
              _bajado == null ? PdfDocumentRefAsset(widget.edicion.fileUri) : PdfDocumentRefFile(_bajado),
              controller: _pdf,
              initialPageNumber: widget.inicial,
              params: PdfViewerParams(
                backgroundColor: t.colorScheme.surfaceContainer,
                onPageChanged: _cambio,
                // Con texto seleccionado, se le puede preguntar por él.
                customizeContextMenuItems: (p, items) {
                  if (!p.isTextSelectionEnabled || !p.textSelectionDelegate.hasSelectedText) return;
                  items.insert(
                    0,
                    ContextMenuButtonItem(
                      label: tr('Preguntar a Nieve'),
                      onPressed: () async {
                        final s = (await p.textSelectionDelegate.getSelectedText()).replaceAll(RegExp(r'\s+'), ' ').trim();
                        p.dismissContextMenu();
                        if (mounted && s.isNotEmpty) _estudiar('¿Qué dice el libro sobre «${s.length > 120 ? s.substring(0, 120) : s}»?');
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ))]),
      ),
      bottomNavigationBar: SafeArea(
        child: StreamBuilder(
          stream: _ejercicios,
          builder: (context, s) {
            final aqui = (s.data ?? const <Ejercicio>[]).where((e) => e.page == _pagina && e.capitulo == _clave).toList();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(tooltip: tr('Página anterior'), onPressed: _pagina > 1 ? () => _ir(_pagina - 1) : null, icon: const Icon(Icons.chevron_left)),
                  Text(trf('{0} de {1}', [_pagina, widget.edicion.pages])),
                  IconButton(tooltip: tr('Página siguiente'), onPressed: _pagina < widget.edicion.pages ? () => _ir(_pagina + 1) : null, icon: const Icon(Icons.chevron_right)),
                  IconButton(tooltip: tr('Leer con letra grande'), onPressed: _letraGrande, icon: const Icon(Icons.text_increase)),
                  const Spacer(),
                  if (aqui.isNotEmpty)
                    FilledButton(
                      onPressed: () => aqui.length == 1 ? abrirEjercicio(context, aqui.single) : _elegir(aqui),
                      child: Text(aqui.length == 1 ? tr('Abrir ejercicio') : trf('Ejercicios ({0})', [aqui.length])),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Abre la conversación. Sin [pregunta], ofrece lo que se puede hacer con esta página.
  void _estudiar([String? pregunta]) {
    if (pregunta == null) {
      _nieve.informar(
        Mensaje.nieve(
          trf('Estamos en la página {0}. ¿Qué hacemos? También puede preguntarme por cualquier tema del libro.', [_pagina]),
          propuestas: [Preguntar(tr('Resumir esta página'), 'Resume esta página'), Preguntar(tr('Tómeme la lección'), 'Tómame la lección de este capítulo')],
        ),
      );
    }
    unawaited(abrirNieve(context, pregunta: pregunta, deLaPantalla: false));
  }

  /// El texto de la página con el tamaño de letra del teléfono; la hoja A4 se ve pequeña en una pantalla estrecha.
  Future<void> _letraGrande() async {
    final libro = await Estudio.paraLeer();
    final parrafos = libro.pasajes.where((x) => x.edicion == widget.edicion.editionId && x.pagina == _pagina).toList();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) {
        final t = Theme.of(c).textTheme;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(trf('Página {0}', [_pagina]), style: t.titleMedium),
            Text(tr('Aquí va solo el texto. Los diagramas y las tablas están en la página.'), style: t.bodySmall),
            for (final (i, x) in parrafos.indexed) ...[
              if (i == 0 || parrafos[i - 1].tema != x.tema) Padding(padding: const EdgeInsets.only(top: 16), child: Text(x.tema, style: t.titleLarge)),
              Padding(padding: const EdgeInsets.only(top: 10), child: SelectableText(x.texto, style: t.bodyLarge?.copyWith(fontSize: 19, height: 1.45))),
            ],
            if (parrafos.isEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Text(tr('Esta página no tiene texto corrido. Amplíela con dos dedos.'), style: t.bodyLarge)),
          ],
        );
      },
    );
  }

  Future<void> _elegir(List<Ejercicio> lista) async {
    final e = await showModalBottomSheet<Ejercicio>(
      context: context,
      showDragHandle: true,
      builder: (c) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [for (final e in lista) Fila(e.title, sub: e.resumen, alPulsar: () => Navigator.pop(c, e))],
      ),
    );
    if (e != null && mounted) await abrirEjercicio(context, e);
  }
}
