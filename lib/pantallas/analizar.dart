import 'dart:convert';

import 'dart:math';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/nieve_live.dart';
import '../idioma/idioma.dart';
import '../datos/lichess.dart';
import '../ajedrez/analizador.dart';
import '../ajedrez/explicacion.dart' show leerLinea;
import '../ajedrez/huellas.dart';
import '../ajedrez/motor.dart';
import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/repaso.dart';
import '../app.dart';
import '../datos/base.dart';
import '../ui/comunes.dart';
import '../ui/dibujo.dart';
import '../ui/efectos.dart';
import '../ui/huella.dart';
import '../ui/tablero.dart';
import 'aperturas.dart';
import 'cuenta.dart' show QuedanTraidas, TopeAnalisis;
import 'jugar.dart';
import 'partidas.dart';
import 'grafico_tiempo.dart';
import 'repaso.dart';

const _tiemposRepaso = [300, 500, 1000, 2000];

/// Tiempo por jugada que eligió la persona para repasar partidas.
Duration tiempoRepaso(BuildContext context) => Duration(milliseconds: int.tryParse(Ambito.prefs(context).leer('repaso.ms') ?? '') ?? 500);

/// Abre el analizador sobre la pantalla actual, con otra partida.
/// Con [repasar] empieza a evaluarla entera; con [repaso] muestra uno ya hecho.
Future<void> abrirAnalisis(BuildContext context, Partida p, {bool girado = false, bool repasar = false, Repaso? repaso}) {
  final a = Ambito.motor(context)..abrir(p, repaso: repaso);
  if (repasar && repaso == null) a.repasarAbierta(porJugada: tiempoRepaso(context));
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(tr('Analizar'))),
        body: NieveLive(child: PantallaAnalizar(girado: girado)),
      ),
    ),
  );
}

class PantallaAnalizar extends StatefulWidget {
  const PantallaAnalizar({super.key, this.girado = false});
  final bool girado;
  @override
  State<PantallaAnalizar> createState() => _PantallaAnalizarState();
}

class _PantallaAnalizarState extends State<PantallaAnalizar> {
  late final _a = Ambito.motor(context);
  late final _guardados = Ambito.de(context).analisis();
  final _pagina = ScrollController();
  final _pizarra = Pizarra();
  final _actual = GlobalKey();
  late var _girado = widget.girado;

  /// Última ventaja vista: la barra la conserva, atenuada, mientras llega la siguiente.
  var _ventaja = 50.0;
  Partida? _de;

  /// Línea del motor que se ve en orden, con números. Se recuerda por su primera jugada, porque el orden cambia mientras el motor piensa.
  /// Nula: solo la primera jugada de cada una.
  String? _linea;
  var _indice = -1;

  @override
  void dispose() {
    _pagina.dispose();
    _pizarra.dispose();
    super.dispose();
  }

  bool get _trabaja => _a.estado == EstadoMotor.abriendo || _a.estado == EstadoMotor.analizando;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _a,
    builder: (context, _) {
      if (!identical(_de, _a.partida)) {
        _de = _a.partida;
        _ventaja = 50;
        _linea = null;
      }
      if (_indice != _a.partida.indice) {
        _linea = null;
        _indice = _a.partida.indice;
        WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarActual());
      }
      return SafeArea(
        child: LayoutBuilder(
          // Con la barra lateral, una ventana de 900 deja unos 690 para el contenido.
          builder: (context, c) => c.maxWidth >= 680 ? _conTeclado(_ancha(c)) : _estrecha(c),
        ),
      );
    },
  );

  /// En una computadora, las flechas del teclado recorren la partida, e Inicio y Fin van a sus extremos.
  Widget _conTeclado(Widget hijo) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _a.ir(_a.partida.indice - 1),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => _a.ir(_a.partida.indice + 1),
      const SingleActivator(LogicalKeyboardKey.home): () => _a.ir(0),
      const SingleActivator(LogicalKeyboardKey.end): () => _a.ir(_a.partida.jugadas.length),
    },
    child: Focus(autofocus: true, child: hijo),
  );

  Widget _estrecha(BoxConstraints c) {
    final titulo = _a.partida.titulo.isNotEmpty;
    // Lo que ocupan controles, líneas y gráfico: el tablero cede para que todo se vea a la vez.
    final lado = min(c.maxWidth - 22 - BarraVentaja.ancho, max(280.0, c.maxHeight - (titulo ? 398 : 374)));
    return SingleChildScrollView(
      controller: _pagina,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (titulo) _titulo(),
          Center(child: _tablero(lado)),
          _controles(),
          ..._apartada(),
          BarraDibujo(_pizarra, posicion: _a.posicion),
          _espera(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_panel(), const SizedBox(height: 6), _grafico(78), ..._resto()]),
          ),
        ],
      ),
    );
  }

  Widget _ancha(BoxConstraints c) {
    final titulo = _a.partida.titulo.isNotEmpty;
    final lado = max(240.0, min(c.maxWidth * .54 - BarraVentaja.ancho, c.maxHeight - 124 - (titulo ? 28 : 0)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 0, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: lado + BarraVentaja.ancho + 6,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (titulo) _titulo(),
                  _tablero(lado),
                  _controles(),
                  ..._apartada(),
                  BarraDibujo(_pizarra, posicion: _a.posicion),
                  _espera(),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: SingleChildScrollView(
              controller: _pagina,
              padding: const EdgeInsets.only(right: 20, bottom: 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_panel(), const SizedBox(height: 12), _grafico((c.maxHeight * .28).clamp(150, 300), amplio: true),
                if (_a.repaso case final r?) ...[const SizedBox(height: 16), GraficoTiempo(r, indice: _a.comunes, alIr: _a.irEnPartida, alto: (c.maxHeight * .28).clamp(160, 300))],
                ..._resto(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _resto() => [
    TablaAperturas(_a.partida, alJugar: _a.jugar),
    Titulo(tr('Jugadas')),
    _jugadas(),
    if (_a.repaso case final r?) MomentosClave(r, alVer: _ver),
    const SizedBox(height: 16),
    Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(onPressed: () => NieveLive.llamar(context), icon: const Icon(Icons.pets_outlined), label: Text(tr('Preguntar a Nieve'))),
    ),
    _lista(),
  ];

  Widget _titulo() => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      _a.partida.titulo,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );

  void _ver(int i) {
    _a.irEnPartida(i);
    if (_pagina.hasClients) _pagina.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  /// Desplaza solo la lista de jugadas, no la página.
  void _mostrarActual() {
    final c = _actual.currentContext;
    if (c == null || !c.mounted) return;
    Scrollable.maybeOf(c)?.position.ensureVisible(c.findRenderObject()!, alignment: .5);
  }

  /// Evaluación de la posición que se ve: la del motor en marcha o la del repaso.
  ({double puntos, String breve, String texto})? get _evaluacion {
    final p = _a.posicion;
    if (puntosFinales(p) case final f?) return (puntos: f, breve: f == 50 ? '½' : '1', texto: _resultado(p));
    if (_a.oculto) return null;
    var v = _a.informe?.lineas.first.valor;
    final r = _a.repaso;
    if (v == null && r != null && _a.comunes == _a.partida.indice) v = r.valores[_a.partida.indice];
    return v == null ? null : (puntos: probabilidad(v), breve: v.breve, texto: '${v.cifra}. ${v.explicacion}');
  }

  Widget _tablero(double lado) {
    final e = _evaluacion;
    if (e != null) _ventaja = e.puntos;
    if (_a.oculto) _ventaja = 50;
    return SizedBox(
      height: lado,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarraVentaja(puntos: _ventaja, breve: e?.breve, descripcion: e?.texto ?? tr('sin evaluar'), girado: _girado),
          const SizedBox(width: 6),
          SizedBox(
            width: lado,
            child: ArmarTablero(
              partida: _a.partida,
              child: Tablero(posicion: _a.posicion, ultima: _a.partida.ultima, girado: _girado, alMover: _mover, pizarra: _pizarra, flechas: _flechas),
            ),
          ),
        ],
      ),
    );
  }

  bool get _conFlechas => Ambito.prefs(context).leer('motor.flechas') != '0';

  /// Gruesa, la mejor jugada; más finas, las otras. Con una línea elegida, sus jugadas en orden: claras las blancas y oscuras las negras.
  List<FlechaMotor> get _flechas {
    final p = _a.posicion, i = _a.informe;
    if (_a.oculto || i == null || p.isGameOver) return const [];
    if (i.lineas.where((x) => x.jugadas.firstOrNull == _linea).firstOrNull case final x?) {
      final l = <FlechaMotor>[];
      var q = p;
      for (final m in leerLinea(p, x.jugadas).take(6)) {
        l.add((a: m.from, b: destinoReal(q, m), color: q.turn == Side.white ? const Color(0xfffbf6ec) : const Color(0xff6b4a3a), grosor: 1.6, numero: l.length + 1));
        q = q.play(m);
      }
      return l;
    }
    if (!_conFlechas) return const [];
    final vistas = <NormalMove>{};
    return [
      for (final (n, x) in i.lineas.indexed)
        if (leerLinea(p, x.jugadas).firstOrNull case final m? when vistas.add(m))
          (a: m.from, b: destinoReal(p, m), color: n == 0 ? const Color(0xff2f8f83) : const Color(0xff8fc7bd), grosor: const [2.6, 1.4, .9][min(n, 2)], numero: null),
    ];
  }

  Future<void> _mover(List<NormalMove> opciones) async {
    final m = await elegirCoronacion(context, opciones);
    if (m != null && _a.posicion.isLegal(m)) _a.jugar(m);
  }

  List<Widget> _apartada() => [
    if (_a.apartada != null)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Text(tr('Está probando otra jugada. Su partida sigue guardada.'), textAlign: TextAlign.center),
            TextButton.icon(onPressed: _a.volver, icon: const Icon(Icons.undo), label: Text(tr('Volver a mi partida'))),
          ],
        ),
      ),
  ];

  Widget _controles() {
    final p = _a.partida;
    final fin = p.jugadas.length;
    Widget b(String t, IconData i, VoidCallback? f) => IconButton(tooltip: t, onPressed: f, icon: Icon(i));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        b(tr('Ir al principio'), Icons.first_page, p.indice > 0 ? () => _a.ir(0) : null),
        b(tr('Jugada anterior'), Icons.chevron_left, p.indice > 0 ? () => _a.ir(p.indice - 1) : null),
        _trabaja ? b(tr('Detener el motor'), Icons.stop_circle_outlined, _a.detener) : b(tr('Analizar esta posición'), Icons.play_circle_outline, _a.posicion.isGameOver ? null : _a.analizar),
        b(tr('Jugada siguiente'), Icons.chevron_right, p.indice < fin ? () => _a.ir(p.indice + 1) : null),
        b(tr('Ir al final'), Icons.last_page, p.indice < fin ? () => _a.ir(fin) : null),
        b(tr('Detalles del motor'), Icons.info_outline, _detalles),
        b(tr('Opciones'), Icons.more_vert, _opciones),
      ],
    );
  }

  Widget _espera() => SizedBox(height: 4, child: _trabaja ? LinearProgressIndicator(semanticsLabel: tr('Analizando')) : null);

  String _resultado(Position p) => p.isCheckmate
      ? trf('Jaque mate. Ganan las {0}.', [tr(p.turn == Side.white ? 'negras' : 'blancas')])
      : p.isStalemate
      ? tr('Tablas por ahogado.')
      : tr('Tablas: no quedan piezas para dar mate.');

  /// Las mejores líneas, o lo que haga falta para tenerlas. Reserva su sitio para que nada salte.
  Widget _panel() {
    final t = Theme.of(context);
    final p = _a.posicion, i = _a.informe;
    final Widget dentro;
    if (_a.tope) {
      dentro = const TopeAnalisis();
    } else if (p.isGameOver) {
      dentro = Center(
        child: Text(_resultado(p), textAlign: TextAlign.center, style: t.textTheme.titleMedium),
      );
    } else if (_a.oculto) {
      dentro = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(tr('¿Quién cree que está mejor?'), style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final (v, s) in const [(1, 'Blancas'), (0, 'Igualada'), (-1, 'Negras')]) OutlinedButton(onPressed: () => _a.juzgar(v), child: Text(tr(s))),
            ],
          ),
        ],
      );
    } else if (i != null) {
      final signo = i.lineas.first.valor.signo;
      dentro = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_a.juicio case final j?)
            Text('${trf('Usted dijo: {0}.', [_juicio(j)])} ${j == signo ? tr('El motor coincide.') : trf('Para el motor: {0}.', [_juicio(signo)])}', style: const TextStyle(fontWeight: FontWeight.w600)),
          for (final l in i.lineas) _filaLinea(l, t),
        ],
      );
    } else {
      dentro = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_a.fallo case final f?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                f,
                textAlign: TextAlign.center,
                style: TextStyle(color: t.colorScheme.error),
              ),
            ),
          _trabaja ? Text(tr('Analizando…'), style: t.textTheme.bodySmall) : FilledButton.icon(onPressed: _a.analizar, icon: const Icon(Icons.bar_chart), label: Text(tr('Analizar'))),
        ],
      );
    }
    return ConstrainedBox(constraints: const BoxConstraints(minHeight: 144), child: dentro);
  }

  String _juicio(int v) => tr(
    v > 0
        ? 'mejor las blancas'
        : v < 0
        ? 'mejor las negras'
        : 'igualada',
  );
  String _pct(int milesimas) => '${(milesimas / 10).toStringAsFixed(1).replaceAll('.', ingles ? '.' : ',')}${ingles ? '' : ' '}%';

  /// Pulsar una línea la dibuja en orden; pulsarla otra vez la quita.
  Widget _filaLinea(LineaMotor l, ThemeData t) {
    final elegida = _linea == l.jugadas.firstOrNull;
    final jugadas = <NormalMove>[];
    var p = _a.posicion;
    for (final u in l.jugadas.take(8)) {
      final m = leerUci(p, u);
      if (m == null) break;
      jugadas.add(m);
      p = p.play(m);
    }
    if (jugadas.isEmpty) return const SizedBox();
    final textos = numerar(_a.posicion, jugadas);
    final v = l.valor;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: elegida ? t.colorScheme.secondaryContainer : null,
        border: Border(bottom: BorderSide(color: t.dividerTheme.color!)),
      ),
      child: InkWell(
        onTap: () => setState(() => _linea = elegida ? null : l.jugadas.first),
        child: Semantics(
          selected: elegida,
          hint: tr(elegida ? 'Quitar del tablero' : 'Ver en el tablero'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 58),
                  child: Text(
                    v.mate == null ? v.cifra : '${v.mate! > 0 ? '+' : '−'}${v.breve}',
                    semanticsLabel: '${v.cifra}. ${v.explicacion}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: textos.first,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' ${textos.skip(1).join(' ')}'),
                      ],
                    ),
                    maxLines: elegida ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(tooltip: trf('Jugar {0}', [textos.first]), onPressed: () => _a.jugar(jugadas.first), icon: const Icon(Icons.play_arrow_outlined)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grafico(double alto, {bool amplio = false}) {
    final t = Theme.of(context);
    final r = _a.repaso, avance = _a.avance;
    if (r == null && avance == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_a.falloRepaso case final f?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(f, style: TextStyle(color: t.colorScheme.error)),
            ),
          SizedBox(
            height: _a.partida.jugadas.isEmpty ? null : 60,
            child: Center(
              child: _a.partida.jugadas.isEmpty
                  ? Text(tr('Mueva las piezas o importe una partida desde Opciones.'), textAlign: TextAlign.center, style: t.textTheme.bodySmall)
                  : OutlinedButton.icon(
                      onPressed: _repasar,
                      icon: const Icon(Icons.show_chart),
                      label: Text(tr('Repasar la partida'), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GraficoPartida(
          puntos: r?.puntos ?? avance!,
          total: r?.puntos.length ?? _a.totalRepaso,
          indice: r == null ? _a.partida.indice : _a.comunes,
          alIr: _a.irEnPartida,
          alto: alto,
          repaso: r,
          amplio: amplio,
        ),
        if (avance != null)
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(value: avance.length / _a.totalRepaso, semanticsLabel: tr('Repasando la partida')),
              ),
              const SizedBox(width: 10),
              Text(trf('{0} de {1}', [avance.length, _a.totalRepaso]), style: t.textTheme.bodySmall),
              TextButton(onPressed: _a.cancelarRepaso, child: Text(tr('Cancelar'))),
            ],
          ),
        if (_a.enVariante)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(onPressed: _a.volverALaPartida, icon: const Icon(Icons.undo), label: Text(tr('Volver a la partida'))),
          ),
      ],
    );
  }

  void _repasar() => _a.repasarAbierta(porJugada: tiempoRepaso(context));

  Widget _jugadas() {
    final t = Theme.of(context);
    final textos = _a.partida.textos;
    if (textos.isEmpty) return Text(tr('Todavía no hay ninguna.'), style: t.textTheme.bodySmall);
    final r = _a.repaso, iguales = r == null ? 0 : _a.compartidas;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 200),
      child: SingleChildScrollView(
        child: Wrap(
          children: [
            for (final (i, s) in textos.indexed)
              TextButton(
                key: i + 1 == _a.partida.indice ? _actual : null,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: i + 1 == _a.partida.indice ? t.colorScheme.onPrimary : t.colorScheme.onSurface,
                  backgroundColor: i + 1 == _a.partida.indice ? t.colorScheme.primary : null,
                ),
                onPressed: () => _a.ir(i + 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s, semanticsLabel: i < iguales ? '$s, ${r!.jugadas[i].titular}' : null),
                    // Lo firme es lo normal: solo se marca lo demás.
                    if (i < iguales && r!.jugadas[i].huella != Huella.firme)
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(color: i + 1 == _a.partida.indice ? const Color(0xfffbf6ec) : null, borderRadius: BorderRadius.circular(3)),
                        child: IconoHuella(r.jugadas[i].huella, tamano: 15),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _detalles() => showDialog<void>(
    context: context,
    builder: (c) {
      final i = _a.oculto ? null : _a.informe;
      final mejor = i?.lineas.first;
      Widget x(String s) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(s));
      return AlertDialog(
        title: Text(tr('Detalles')),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (i == null || mejor == null)
              x(tr('Analice una posición para ver aquí los datos del motor.'))
            else ...[
              x('${mejor.valor.cifra}. ${mejor.valor.explicacion}'),
              if (mejor.reparto case final r?) x(trf('Entre motores: {0} ganan blancas, {1} tablas, {2} ganan negras.', [_pct(r.blancas), _pct(r.tablas), _pct(r.negras)])),
              x(trf('{0}, profundidad {1}, {2} posiciones. Con más tiempo la evaluación puede cambiar.', [_a.nombre, i.profundidad, enMiles(i.nodos)])),
            ],
            x(tr('El signo + favorece a las blancas y el signo − a las negras. La cifra se mide en peones. La barra y el gráfico la convierten en probabilidad de ganar.')),
            x(tr('Huellas de Nieve en el repaso:')),
            for (final h in Huella.values) Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [IconoHuella(h, tamano: 20), const SizedBox(width: 10), Expanded(child: Text('${h.texto}. ${h.explicacion}.'))])),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Cerrar')))],
      );
    },
  );

  Future<void> _opciones() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    // Deja ver la pantalla detrás para poder cerrarla tocando fuera.
    constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(context).height * .88),
    builder: (c) => ListenableBuilder(
      listenable: Listenable.merge([_a, Ambito.prefs(context)]),
      builder: (_, _) {
        void luego(VoidCallback f) {
          Navigator.pop(c);
          f();
        }

        final ms = tiempoRepaso(context).inMilliseconds;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Tiempo por posición'), style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                runSpacing: 4,
                spacing: 8,
                children: [for (final x in Tiempo.values) ChoiceChip(label: Text('${x.texto}, ${x.duracion.inSeconds} s'), selected: _a.tiempo == x, onSelected: (_) => _a.cambiarTiempo(x))],
              ),
              const SizedBox(height: 10),
              Text(tr('Tiempo por jugada en el repaso'), style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                runSpacing: 4,
                spacing: 8,
                children: [
                  for (final x in _tiemposRepaso)
                    ChoiceChip(
                      label: Text('${(x / 1000).toString().replaceAll('.0', '').replaceAll('.', ingles ? '.' : ',')} s'),
                      selected: ms == x,
                      onSelected: (_) => Ambito.prefs(context).poner('repaso.ms', '$x'),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr('Evaluar antes que el motor'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                subtitle: Text(tr('Primero opina usted')),
                value: _a.antes,
                onChanged: _a.cambiarAntes,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr('Flechas del motor'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                subtitle: Text(tr('Gruesa, la mejor jugada; finas, las otras')),
                value: _conFlechas,
                onChanged: (v) {
                  Ambito.prefs(context).ponerSi('motor.flechas', v);
                  setState(() {});
                },
              ),
              if (_a.partida.jugadas.isNotEmpty && _a.avance == null) Fila(tr('Repasar la partida'), icono: Icons.show_chart, alPulsar: () => luego(_repasar)),
              Fila(tr('Girar tablero'), icono: Icons.swap_vert, alPulsar: () => luego(() => setState(() => _girado = !_girado))),
              Fila(tr('Importar'), sub: tr('FEN, archivo PGN o Lichess'), icono: Icons.file_open_outlined, alPulsar: () => luego(_importar)),
              Fila(tr('Guardar'), icono: Icons.save_outlined, alPulsar: () => luego(_guardar)),
              Fila(tr('Copiar FEN'), icono: Icons.copy, alPulsar: () => luego(() => _copiar(_a.posicion.fen, tr('FEN copiado')))),
              Fila(tr('Copiar PGN'), icono: Icons.copy_all, alPulsar: () => luego(() => _copiar(_a.partida.pgn, tr('PGN copiado')))),
              Fila(tr('Reiniciar'), icono: Icons.restart_alt, alPulsar: () => luego(_reiniciar)),
              Fila(
                tr('Mis partidas'),
                icono: Icons.list_alt,
                alPulsar: () => luego(() => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaPartidas()))),
              ),
              Fila(
                tr('Jugar con Nieve'),
                icono: Icons.pets_outlined,
                alPulsar: () => luego(() => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaJugar()))),
              ),
            ],
          ),
        );
      },
    ),
  );

  Future<void> _copiar(String s, String aviso) async {
    await Clipboard.setData(ClipboardData(text: s));
    if (mounted) avisar(context, aviso);
  }

  Future<void> _reiniciar() async {
    if (_a.partida.jugadas.isNotEmpty &&
        !await confirmar(context, titulo: tr('¿Empezar de cero?'), texto: tr('Se quitan las jugadas de esta partida. Si quiere conservarlas, guárdela antes.'), si: tr('Reiniciar'))) {
      return;
    }
    _a.abrir(Partida());
  }

  Future<void> _importar() async {
    final r = await showDialog<({Partida partida, String? aviso})>(context: context, builder: (_) => const _Importar());
    if (r == null) return;
    _a.abrir(r.partida);
    if (r.aviso != null && mounted) avisar(context, r.aviso!);
  }

  Future<void> _guardar() async {
    final repo = Ambito.de(context);
    // Se fija lo que se está viendo: el motor puede seguir mientras se escribe el título.
    final p = _a.partida, informe = _a.informe;
    final copia = Partida.desdeUci(p.inicial.fen, p.uci.join(' '), indice: p.indice);
    final titulo = await showDialog<String>(
      context: context,
      builder: (_) => _Titular(inicial: p.titulo),
    );
    if (titulo == null) return;
    await repo.guardarAnalisis(titulo, copia, motor: _a.nombre, informe: informe);
    if (mounted) avisar(context, tr('Análisis guardado'));
  }

  Widget _lista() => StreamBuilder(
    stream: _guardados,
    builder: (context, s) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.data?.isNotEmpty ?? false) Titulo(tr('Análisis guardados')),
        for (final x in s.data ?? const <AnalisisGuardado>[])
          Row(
            children: [
              Expanded(
                child: Fila(
                  x.title,
                  sub: fecha(x.createdAt),
                  valor: switch ((x.scoreCp, x.scoreMate)) {
                    (_, final m?) => Valor.mate(m).cifra,
                    (final c?, _) => Valor.cp(c).cifra,
                    _ => null,
                  },
                  alPulsar: () => _a.abrir(Partida.desdeUci(x.startFen, x.moves, titulo: x.title, indice: x.ply)),
                ),
              ),
              IconButton(
                tooltip: tr('Eliminar análisis'),
                onPressed: () async {
                  final repo = Ambito.de(context);
                  if (await confirmar(context, titulo: trf('¿Eliminar «{0}»?', [x.title]), texto: tr('No se puede deshacer.'), si: tr('Eliminar'))) await repo.borrarAnalisis(x.analysisId);
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
      ],
    ),
  );
}

class _Importar extends StatefulWidget {
  const _Importar();
  @override
  State<_Importar> createState() => _ImportarState();
}

class _ImportarState extends State<_Importar> {
  final _c = TextEditingController();
  String? _error;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  var _ocupado = false;

  void _abrir([String? texto]) {
    try {
      Navigator.pop(context, leerPartida(texto ?? _c.text));
    } on PartidaInvalida catch (e) {
      setState(() => _error = e.motivo);
    }
  }

  /// Con varias partidas, se pregunta cuál.
  Future<void> _elegir(String pgn, {bool deLichess = false}) async {
    final l = separarPgn(pgn);
    if (l.length < 2) {
      if (deLichess) await Ambito.cupo(context).anotarTraidas(1);
      return mounted ? _abrir(pgn) : null;
    }
    final elegida = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tr('¿Cuál abre?')),
        children: [for (final p in l.take(100)) SimpleDialogOption(onPressed: () => Navigator.pop(context, p.pgn), child: Text(p.titulo))],
      ),
    );
    if (elegida == null || !mounted) return;
    if (deLichess) await Ambito.cupo(context).anotarTraidas(1);
    if (mounted) _abrir(elegida);
  }

  Future<void> _archivo() async {
    try {
      final f = await FilePicker.pickFile();
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 2000000) return setState(() => _error = tr('El archivo es demasiado grande: más de 2 MB.'));
      await _elegir(utf8.decode(bytes, allowMalformed: true));
    } catch (e) {
      if (mounted) setState(() => _error = trf('No se pudo leer el archivo. ({0})', [e]));
    }
  }

  Future<void> _lichess() async {
    final prefs = Ambito.prefs(context);
    final usuario = await showDialog<String>(context: context, builder: (_) => _Titular(inicial: prefs.leer('lichess.usuario') ?? '', titulo: tr('Partidas de Lichess'), campo: tr('Su usuario de Lichess'), si: tr('Traer')));
    if (usuario == null || usuario.trim().isEmpty || !mounted) return;
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final pgn = await partidasLichess(usuario);
      await prefs.poner('lichess.usuario', usuario.trim());
      if (mounted) await _elegir(pgn, deLichess: true);
    } on ErrorLichess catch (e) {
      if (mounted) setState(() => _error = e.motivo);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(tr('Importar partida')),
    scrollable: true,
    content: SizedBox(
      width: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _c,
            minLines: 4,
            maxLines: 8,
            autocorrect: false,
            decoration: InputDecoration(labelText: tr('Pegue un FEN o un PGN'), errorText: _error, errorMaxLines: 4),
          ),
          TextButton.icon(onPressed: _ocupado ? null : _archivo, icon: const Icon(Icons.folder_open), label: Text(tr('Abrir un archivo PGN'))),
          TextButton.icon(onPressed: _ocupado || Ambito.cupo(context).topeTraidas == 0 ? null : _lichess, icon: const Icon(Icons.cloud_download_outlined), label: Text(_ocupado ? tr('Trayendo…') : tr('Traer de Lichess'))),
          const QuedanTraidas(),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancelar'))),
      FilledButton(onPressed: _ocupado ? null : () => _elegir(_c.text), child: Text(tr('Abrir'))),
    ],
  );
}

class _Titular extends StatefulWidget {
  const _Titular({required this.inicial, this.titulo, this.campo, this.si});
  final String inicial;
  final String? titulo, campo, si;
  @override
  State<_Titular> createState() => _TitularState();
}

class _TitularState extends State<_Titular> {
  late final _c = TextEditingController(text: widget.inicial);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo ?? tr('Guardar análisis')),
    content: TextField(
      controller: _c,
      autofocus: true,
      onSubmitted: (s) => Navigator.pop(context, s),
      decoration: InputDecoration(labelText: widget.campo ?? tr('Título')),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancelar'))),
      FilledButton(onPressed: () => Navigator.pop(context, _c.text), child: Text(widget.si ?? tr('Guardar'))),
    ],
  );
}
