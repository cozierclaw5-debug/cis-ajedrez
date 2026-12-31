import 'dart:convert';
import 'dart:io';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as ruta;
import 'package:path_provider/path_provider.dart';

import '../app.dart';
import '../datos/copia.dart';
import '../datos/preferencias.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import '../ui/dibujo.dart';
import '../ui/efectos.dart';
import '../ui/pixel.dart';
import '../ui/sonido.dart';
import '../ui/tablero.dart';
import 'cuenta.dart';
import 'legal.dart';
import 'llamada.dart';
import 'perfiles.dart';
import '../idioma/idioma.dart';

class PantallaAjustes extends StatefulWidget {
  const PantallaAjustes({super.key});
  @override
  State<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends State<PantallaAjustes> {
  late final _repo = Ambito.de(context);
  var _ocupado = false;

  Future<void> _hacer(Future<void> Function() f) async {
    setState(() => _ocupado = true);
    try {
      await f();
    } on CopiaInvalida catch (e) {
      if (mounted) avisar(context, e.motivo);
    } catch (e) {
      if (mounted) avisar(context, trf('No se pudo completar. Sus datos no han cambiado. ({0})', [e]));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _exportar() => _hacer(() async {
    final d = _repo.ahora();
    String dos(int n) => '$n'.padLeft(2, '0');
    final destino = await FilePicker.saveFile(
      fileName: 'cis-copia-${d.year}-${dos(d.month)}-${dos(d.day)}.json',
      bytes: utf8.encode(await exportarCopia(_repo)),
      mimeType: 'application/json',
    );
    if (destino == null) return;
    await _p.poner('copia.ultima', d.toIso8601String());
    if (mounted) avisar(context, tr('Copia guardada'));
  });

  Future<void> _restaurar() => _hacer(() async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['json']);
    if (f == null) return;
    final String texto;
    try {
      texto = utf8.decode(await f.readAsBytes());
    } on FormatException {
      throw CopiaInvalida(tr('El archivo no es una copia de CIS o está dañado.'));
    }
    final c = await leerCopia(_repo, texto);
    if (!mounted) return;
    final si = await confirmar(
      context,
      titulo: tr('¿Restaurar esta copia?'),
      texto: trf('Es del {0} y contiene {1} intentos, {2} notas y {3} análisis. Sustituirá todos los datos actuales. Antes guardaré una copia de lo que tiene ahora.', [fecha(c.creada), c.intentos.length, c.notas.length, c.analisis.length]),
      si: tr('Restaurar'),
    );
    if (!si) return;
    final previa = File(ruta.join((await getApplicationSupportDirectory()).path, 'antes-de-restaurar.json'));
    await previa.writeAsString(await exportarCopia(_repo), flush: true);
    await restaurarCopia(_repo, c);
    await _p.cargar();
    await _p.ponerSi('bienvenida', true); // Quien restaura una copia ya conoce la app.
    if (mounted) avisar(context, trf('Copia restaurada. Lo anterior quedó en {0}', [previa.path]));
  });

  late final _p = Ambito.prefs(context);
  final _pizarra = Pizarra();

  @override
  void dispose() {
    _pizarra.dispose();
    super.dispose();
  }

  Widget _opciones<T extends Enum>(String clave, List<T> valores, T actual, String Function(T) texto) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [for (final v in valores) ChoiceChip(label: Text(texto(v)), selected: v == actual, onSelected: (_) => _p.poner(clave, v.name))],
  );

  Widget _interruptor(String titulo, bool valor, void Function(bool) cambiar, {String? sub}) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
    subtitle: sub == null ? null : Text(sub),
    value: valor,
    onChanged: cambiar,
  );

  Widget _parte(String texto) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)));

  /// Efecto que se está enseñando y cuántas muestras van.
  Efecto? _muestra;
  var _veces = 0;

  void _probar(Efecto e, {required int sonido}) {
    if (sonido > 0) Sonido.salida(Sonido.recurso(e, sonido));
    setState(() {
      _muestra = e;
      _veces++;
    });
  }

  void _encender(Efecto e, bool v) {
    _p.ponerSi('animacion.${e.name}', v);
    v ? _probar(e, sonido: _p.sonidos ? sonidoDe(_p, e) : 0) : setState(() => _muestra = null);
  }

  void _elegir(Efecto e, int n) {
    _p.poner(claveSonido(e), '$n');
    _probar(e, sonido: n);
  }

  Widget _efecto(Efecto e) {
    final activo = _p.anima(e), elegido = sonidoDe(_p, e);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Tarjeta(
        relleno: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _interruptor(e.texto, activo, (v) => _encender(e, v)),
            Wrap(
              spacing: 8,
              children: [
                for (final n in const [1, 2, 3, 0])
                  ChoiceChip(
                    key: ValueKey('${claveSonido(e)}.$n'),
                    label: Text(n == 0 ? tr(nombresSonido[0]) : '$n', semanticsLabel: '${e.texto}: ${n == 0 ? tr('sin sonido') : trf('sonido {0}, {1}', [n, tr(nombresSonido[n]).toLowerCase()])}'),
                    selected: n == elegido,
                    showCheckmark: false,
                    onSelected: activo && _p.sonidos ? (_) => _elegir(e, n) : null,
                  ),
              ],
            ),
            if (_muestra == e)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Align(alignment: Alignment.centerLeft, child: SizedBox(width: 200, child: MuestraEfecto(e, key: ValueKey(_veces)))),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _p, builder: (context, _) => _pagina(context));

  Widget _pagina(BuildContext context) => Pagina(
    hijos: [
      if (Ambito.cuenta(context).activa) ...[
        Titulo(tr('Su cuenta')),
        Fila(tr('Cuenta y plan'), sub: tr(Ambito.cuenta(context).tienda != null ? 'Planes, clave de compra y volúmenes' : 'Registro, planes y recibos'), icono: Icons.person_outline, alPulsar: () => abrirCuenta(context)),
      ],
      const Titulo('Idioma / Language'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (clave, nombre) in const [('es', 'Español'), ('en', 'English')])
            ChoiceChip(label: Text(nombre), selected: (_p.leer('idioma') ?? 'es') == clave, onSelected: (_) => _p.poner('idioma', clave)),
        ],
      ),
      if (Casa.de(context) case final casa?)
        Fila(
          tr('Personas de la casa'),
          sub: Ambito.cuenta(context).todoAbierto ? tr('Hasta tres, cada una con lo suyo') : '${tr('Hasta tres, cada una con lo suyo')}${tr('. Está en la Dama de oro')}',
          icono: Icons.people_outline,
          alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaPerfiles(casa: casa))),
        ),
      Titulo(tr('Aspecto')),
      _parte(tr('Colores y dibujo del fondo')),
      _opciones('estilo', Estilo.values, _p.estilo, (v) => v.texto),
      _parte(tr('Luz')),
      _opciones('luz', Luz.values, _p.luz, (v) => v.texto),
      _parte(tr('Tablero y piezas')),
      _opciones('tablero', EstiloTablero.values, _p.tablero, (v) => v.texto),
      const SizedBox(height: 12),
      Align(alignment: Alignment.centerLeft, child: SizedBox(width: 200, child: ExcludeSemantics(child: IgnorePointer(child: Tablero(posicion: Chess.initial, estilo: _p.tablero))))),
      _interruptor(tr('¿Segura, Nieve?'), _p.si('segura', defecto: true), (v) => _p.ponerSi('segura', v), sub: tr('En uno de cada tres ejercicios pregunta qué tan seguro está, antes de ver la solución.')),
      Titulo(tr('Dibujar en el tablero')),
      Text(tr('Arrastre para hacer una flecha. Si no sale de la casilla, la marca. Repita un trazo para quitarlo.')),
      _parte(tr('Cómo se dibuja')),
      _opciones('dibujo.modo', ModoDibujo.values, _p.modoDibujo, (v) => v.texto),
      Padding(padding: const EdgeInsets.only(top: 6), child: Text(_p.modoDibujo.ayuda)),
      if (_p.modoDibujo == ModoDibujo.unColor) ...[
        _parte(tr('Su color')),
        ElegirColor(_p),
      ] else ...[
        _parte(tr('Colores')),
        _opciones('dibujo.colores', ColoresDibujo.values, _p.coloresDibujo, (v) => v.texto),
      ],
      _parte(tr('Al marcar una casilla')),
      _opciones('dibujo.marca', MarcaDibujo.values, _p.marcaDibujo, (v) => v.texto),
      _parte(tr('Pruébelo aquí')),
      Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(children: [Tablero(posicion: Chess.initial, pizarra: _pizarra), BarraDibujo(_pizarra, posicion: Chess.initial)]),
        ),
      ),
      Titulo(tr('Animaciones y sonidos')),
      _interruptor(tr('Sonidos'), _p.sonidos, (v) => _p.ponerSi('sonidos', v)),
      Padding(
        padding: EdgeInsets.only(top: 4, bottom: 14),
        child: Text(tr('Apague lo que no quiera: cada interruptor quita la animación y su sonido. Sonidos: 1, madera cálida; 2, retro de 8 bits; 3, campanitas. Toque uno para oírlo y elegirlo.')),
      ),
      if (MediaQueryData.fromView(View.of(context)).disableAnimations) ...[
        _interruptor(tr('Mostrar las animaciones en CIS'), _p.si('animaciones.siempre'), (v) => _p.ponerSi('animaciones.siempre', v)),
        Padding(padding: EdgeInsets.only(bottom: 14), child: Text(tr('Su teléfono tiene quitadas las animaciones, por accesibilidad o por ahorro de batería. Active esto para verlas en CIS.'))),
      ],
      for (final e in Efecto.values) _efecto(e),
      Titulo(tr('Entrenamiento')),
      Fila(tr('Mi plan de la semana'), icono: Icons.calendar_month, alPulsar: () => Puertas.plan(context)),
      Fila(tr('Repetir la bienvenida'), sub: tr('Nombre, preguntas y días de práctica'), icono: Icons.replay, alPulsar: () => Puertas.bienvenida(context)),
      const Titulo('Nieve'),
      Fila(tr('Voz de Nieve'), sub: tr('Voz, velocidad, dictado y «Hola, Nieve»'), icono: Icons.record_voice_over_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaVoz()))),
      Titulo(tr('Sus datos')),
      Text(tr(Ambito.cuenta(context).tienda != null ? 'Todo se guarda en este dispositivo. CIS solo usa Internet si usted conecta su usuario de Chess.com o descarga la voz de Nieve, y para comprobar su clave, si compra un plan.' : Ambito.cuenta(context).activa ? 'Todo se guarda en este dispositivo. CIS solo usa Internet si usted conecta su usuario de Chess.com o descarga la voz de Nieve, y para su cuenta, si la crea.' : 'Todo se guarda en este dispositivo. CIS solo usa Internet si usted conecta su usuario de Chess.com o descarga la voz de Nieve.')),
      Fila(tr('Exportar copia de seguridad'), sub: tr('Notas, intentos, lectura, marcadores y análisis. El archivo no va cifrado.'), icono: Icons.upload_file, alPulsar: _ocupado ? null : _exportar),
      Fila(tr('Restaurar una copia'), sub: tr('Sustituye los datos actuales. Se pide confirmación.'), icono: Icons.restore, alPulsar: _ocupado ? null : _restaurar),
      Titulo(tr('Acerca de')),
      Fila(
        tr('Licencias de terceros'),
        icono: Icons.description_outlined,
        alPulsar: () => showLicensePage(context: context, applicationName: 'CIS', applicationVersion: '0.28.0', applicationLegalese: avisoLegal()),
      ),
      const InformacionLegal(),
    ],
  );
}
