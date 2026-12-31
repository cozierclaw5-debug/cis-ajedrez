import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../cuenta/cuenta.dart';
import '../cuenta/cupo.dart';
import '../cuenta/tienda.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tema.dart';
import 'escaner.dart' show hayEscaner;

Future<void> abrirCuenta(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaCuenta()));

/// Se ve en el lugar de un volumen que el plan no tiene.
class FaltaVolumen extends StatelessWidget {
  const FaltaVolumen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Ambito.cuenta(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.plata ? tr(c.tienda != null ? 'Ya es suyo. Solo falta abrir el archivo de Gumroad.' : 'Ya es suyo. Solo falta descargarlo.') : tr('Está en el Caballo de plata.')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => abrirCuenta(context), child: Text(c.plata ? tr(c.tienda != null ? 'Abrir mis volúmenes' : 'Descargar') : tr('Ver los planes'))),
      ],
    );
  }
}

/// Partidas de otras webs que aún se pueden traer con el plan gratis. No se ve si no hay tope.
class QuedanTraidas extends StatelessWidget {
  const QuedanTraidas({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Ambito.cupo(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => switch (c.topeTraidas) {
        null => const SizedBox.shrink(),
        final n => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(n == 0 ? trf('Ya trajo las {0} partidas de este mes.', [Cupo.traidasAlMes]) : trf('Plan gratis: puede traer {0} partidas más este mes.', [n]), style: Theme.of(context).textTheme.bodySmall),
              if (n == 0) TextButton(onPressed: () => abrirCuenta(context), child: Text(tr('Ver los planes'))),
            ],
          ),
        ),
      },
    );
  }
}

/// Un estreno o una promoción, en la portada, hasta que se cierra.
class AvisoNovedad extends StatelessWidget {
  const AvisoNovedad({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Ambito.cuenta(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => switch (c.novedad) {
        null => const SizedBox.shrink(),
        final n => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Tarjeta(
            relleno: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(trf('Estreno: {0}', [n.titulo]), style: const TextStyle(fontWeight: FontWeight.w600)), Text(n.texto)],
                  ),
                ),
                IconButton(tooltip: tr('Cerrar'), onPressed: () => c.cerrarNovedad(n.id), icon: const Icon(Icons.close)),
              ],
            ),
          ),
        ),
      },
    );
  }
}

/// En el analizador, cuando ya se vieron las partidas del día.
class TopeAnalisis extends StatelessWidget {
  const TopeAnalisis({super.key});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(trf('Hoy ya analizó {0} partidas, el tope del Peón de madera. Mañana tendrá otras {0}.', [Cupo.partidasAlDia]), textAlign: TextAlign.center),
      const SizedBox(height: 8),
      FilledButton(onPressed: () => abrirCuenta(context), child: Text(tr('Analizar sin límite'))),
    ],
  );
}

/// Una función de pago en una lista. Sin el plan dice cuál la trae y lleva a los planes; en la versión personal está siempre abierta.
class FilaPlan extends StatelessWidget {
  const FilaPlan(this.titulo, {super.key, this.oro = false, required this.sub, required this.icono, required this.alPulsar});
  final String titulo, sub;
  final IconData icono;

  /// De la Dama de oro. Si no, del Caballo de plata.
  final bool oro;
  final VoidCallback alPulsar;
  @override
  Widget build(BuildContext context) {
    final c = Ambito.cuenta(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final abierta = !c.activa || (oro ? c.oro : c.plata);
        return Fila(titulo, sub: abierta ? sub : '$sub${tr(oro ? '. Está en la Dama de oro' : '. Está en el Caballo de plata')}', icono: icono, alPulsar: abierta ? alPulsar : () => abrirCuenta(context));
      },
    );
  }
}

class PantallaCuenta extends StatefulWidget {
  const PantallaCuenta({super.key, this.abrir = _navegador, this.elegir = _selector});

  /// Abre una dirección fuera de la app. Las pruebas lo cambian.
  final Future<bool> Function(Uri) abrir;

  /// Pide el archivo de los volúmenes. Las pruebas lo cambian.
  final Future<File?> Function() elegir;
  static Future<File?> _selector() async {
    final p = (await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['zip']))?.path;
    return p == null ? null : File(p);
  }

  static Future<bool> _navegador(Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);
  @override
  State<PantallaCuenta> createState() => _PantallaCuentaState();
}

class _PantallaCuentaState extends State<PantallaCuenta> {
  late final _c = Ambito.cuenta(context);
  late final AppLifecycleListener _ciclo;
  final _correo = TextEditingController(), _usuario = TextEditingController(), _codigo = TextEditingController();
  var _registro = true, _enviado = false, _edad = false, _acepta = false, _ocupado = false;
  String? _error;
  double? _avance;

  @override
  void initState() {
    super.initState();
    // Al volver del navegador después de pagar, el plan aparece solo.
    _ciclo = AppLifecycleListener(onResume: () => _hacer(_alDia, callado: true));
    WidgetsBinding.instance.addPostFrameCallback((_) => _hacer(_alDia, callado: true));
  }

  @override
  void dispose() {
    _ciclo.dispose();
    for (final t in [_correo, _usuario, _codigo]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _hacer(Future<void> Function() f, {bool callado = false}) async {
    if (_ocupado || !mounted) return;
    setState(() {
      _ocupado = true;
      if (!callado) _error = null;
    });
    try {
      await f();
      if (mounted) setState(() => _error = null);
    } on ErrorCuenta catch (e) {
      // Una comprobación automática sin conexión no merece un aviso.
      if (mounted && !(callado && e.estado == 0 && _avance == null)) setState(() => _error = e.motivo);
    } catch (e) {
      if (mounted) setState(() => _error = trf('No se pudo completar. ({0})', [e]));
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _avance = null;
        });
      }
    }
  }

  /// Mira el plan y, si toca, baja los volúmenes.
  Future<void> _alDia() async {
    if (!_c.dentro) return;
    await _c.actualizar();
    if (_c.tienda != null || !_c.plata || _c.bajados || !mounted) return;
    setState(() => _avance = 0);
    await _c.bajar((v) {
      if (mounted) setState(() => _avance = v);
    });
  }

  Future<void> _web(Future<Uri> Function() u) => _hacer(() async {
    if (!await widget.abrir(await u())) throw const ErrorCuenta('No se pudo abrir el navegador.', 1);
  });

  Future<void> _pedirCodigo() => _hacer(() async {
    await _c.pedirCodigo(_correo.text.trim(), usuario: _registro ? _usuario.text.trim() : null, edad: _edad, acepta: _acepta);
    _codigo.clear();
    _enviado = true;
  });

  Future<void> _entrar() async {
    await _hacer(() async {
      await _c.entrar(_correo.text.trim(), _codigo.text);
      _enviado = false;
    });
    if (_c.dentro) await _hacer(_alDia);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Cuenta y plan'))),
    body: ListenableBuilder(
      listenable: _c,
      builder: (context, _) => Pagina(
        ancho: 560,
        hijos: [
          if (_c.tienda case final t?) ..._deTienda(t) else ...!_c.dentro ? (_enviado ? _paso2() : _paso1()) : _dentro(),
          if (_avance case final v?) ...[
            const SizedBox(height: 14),
            Text(trf('Descargando sus volúmenes: {0} %', [(v * 100).round()])),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: v, semanticsLabel: tr('Descarga de los volúmenes')),
          ],
          if (_error case final e?)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Semantics(liveRegion: true, child: Text(e, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600))),
            ),
        ],
      ),
    ),
  );

  Widget _campo(TextEditingController t, String rotulo, {TextInputType? tipo, List<String>? pista, VoidCallback? alTerminar}) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: TextField(controller: t, keyboardType: tipo, autofillHints: pista, autocorrect: false, onSubmitted: alTerminar == null ? null : (_) => alTerminar(), decoration: InputDecoration(labelText: rotulo)),
  );

  Future<void> _abrirVolumenes() => _hacer(() async {
    final f = await widget.elegir();
    if (f != null) await _c.abrirArchivo(f);
  });

  Widget _plan(String nombre, String imagen, String precio, List<String> trae, Producto? p, {String? prueba}) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset('assets/pixel/planes/$imagen.png', width: 96, height: 72, fit: BoxFit.cover, filterQuality: FilterQuality.none, excludeFromSemantics: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(tr(nombre), style: Theme.of(context).textTheme.titleLarge), Text(tr(precio), style: const TextStyle(fontWeight: FontWeight.w600))],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final x in trae) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• ${tr(x)}')),
          if (prueba != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr(prueba), style: Theme.of(context).textTheme.bodySmall)),
          if (p != null) ...[
            const SizedBox(height: 12),
            if (p.listo) FilledButton(onPressed: _ocupado ? null : () => _web(() async => Uri.parse(p.enlace)), child: Text(trf('Elegir {0}', [tr(nombre)]))) else Text(tr('La venta de este plan todavía no está abierta.'), style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    ),
  );

  /// La versión de clientes: planes que se compran en Gumroad y una clave que los abre.
  List<Widget> _deTienda(Tienda s) {
    final t = Theme.of(context).textTheme;
    if (!_c.dentro) {
      return [
        Text(tr('Elija su pieza'), style: t.headlineMedium),
        const SizedBox(height: 6),
        Text(tr('Ahora tiene el Peón de madera: es gratis, sin cuenta y sin fecha de fin.')),
        _plan('Peón de madera', 'peon-de-madera', 'Gratis', const ['Volumen I completo, con sus ejercicios', 'Partidas contra Nieve sin límite', '15 minutos al día de conversación con Nieve', '3 partidas al día en el analizador y 10 al mes traídas de Chess.com o Lichess'], null),
        _plan('Caballo de plata', 'caballo-de-plata', '5 USD al mes', const ['Todo lo del Peón de madera, sin límites', 'Volúmenes II, III y IV, con sus ejercicios', 'Vueltas de Nieve, examen del mes y Nieve en su equipo'], s.plata),
        _plan('Dama de oro', 'dama-de-oro', '10 USD al mes o 90 USD al año', const ['Todo lo del Caballo de plata', 'Audiolibro con Nieve, solo en Android', 'Defienda su plan, su tomo del mes y el audio de su mes', 'Los cuatro volúmenes en PDF para imprimir, para su uso personal', 'Hasta tres personas en un dispositivo'], s.oro, prueba: hayEscaner(_c) ? 'En prueba: escáner de tablero, solo en Android. Puede equivocarse o cambiar: no elija este plan solo por él.' : null),
        const SizedBox(height: 14),
        Text(tr('El pago se hace en la página de Gumroad, que muestra el total antes de cobrar. Se renueva solo hasta que lo cancele.')),
        const SizedBox(height: 20),
        Text(tr('¿Ya compró?'), style: t.titleLarge),
        Text(tr('Copie la clave que le dio Gumroad. También está en el correo de su compra.')),
        _campo(_codigo, tr('Clave de compra'), alTerminar: _activar),
        const SizedBox(height: 14),
        FilledButton(onPressed: _ocupado || !s.abierta ? null : _activar, child: Text(tr('Activar mi plan'))),
      ];
    }
    final oro = _c.oro, plata = _c.plata;
    return [
      Text(tr(oro ? 'Dama de oro' : plata ? 'Caballo de plata' : 'Peón de madera'), style: t.headlineMedium),
      const SizedBox(height: 6),
      Text(switch (_c) {
        _ when !plata => tr('Hace mucho que no se comprueba su clave. Conéctese a Internet y pulse Actualizar.'),
        Cuenta(:final termina?) => trf('Cancelado. Lo conserva hasta el {0}.', [fecha(termina)]),
        _ => tr(_c.periodo == 'anio' ? 'Su clave está activa. Pago anual.' : 'Su clave está activa. Pago mensual.'),
      }),
      if (plata) ...[
        const SizedBox(height: 16),
        if (_c.bajados)
          Text(tr('Los cuatro volúmenes están en este dispositivo.'))
        else ...[
          Text(tr('Falta un paso: descargue de Gumroad el archivo CIS-volumenes.zip y ábralo aquí. No hace falta descomprimirlo.')),
          const SizedBox(height: 10),
          FilledButton(onPressed: _ocupado ? null : _abrirVolumenes, child: Text(tr('Abrir mis volúmenes'))),
        ],
        if (oro) Padding(padding: const EdgeInsets.only(top: 8), child: Text(tr('Sus libros para imprimir están en la misma página de Gumroad. Son para su uso personal: prohibida su venta.'))),
      ],
      const SizedBox(height: 16),
      OutlinedButton(onPressed: _ocupado ? null : () => _web(() async => Tienda.compras), child: Text(tr('Archivos, recibos o cancelar en Gumroad'))),
      TextButton(onPressed: _ocupado ? null : () => _hacer(_alDia), child: Text(tr('Actualizar'))),
      TextButton(onPressed: _ocupado ? null : () => _hacer(_c.salir), child: Text(tr('Quitar la clave de este dispositivo'))),
    ];
  }

  Future<void> _activar() => _hacer(() async {
    await _c.activar(_codigo.text);
    _codigo.clear();
  });

  List<Widget> _paso1() => [
    Text(_registro ? tr('Crear su cuenta') : tr('Entrar'), style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 6),
    Text(_registro ? tr('La cuenta es opcional: el Peón de madera funciona sin ella. No lleva contraseña, le enviamos un código por correo.') : tr('Le enviamos un código a su correo.')),
    _campo(_correo, tr('Correo'), tipo: TextInputType.emailAddress, pista: const [AutofillHints.email]),
    if (_registro) ...[
      _campo(_usuario, tr('Nombre de usuario'), pista: const [AutofillHints.newUsername]),
      CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, value: _edad, onChanged: (v) => setState(() => _edad = v!), title: Text(tr('Tengo 14 años o más.'))),
      CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, value: _acepta, onChanged: (v) => setState(() => _acepta = v!), title: Text(tr('Acepto los términos y la política de privacidad.'))),
      Wrap(
        children: [
          TextButton(onPressed: () => _web(() async => _c.pagina('terminos')), child: Text(tr('Leer los términos'))),
          TextButton(onPressed: () => _web(() async => _c.pagina('privacidad')), child: Text(tr('Leer la privacidad'))),
        ],
      ),
    ],
    const SizedBox(height: 14),
    FilledButton(onPressed: _ocupado || _registro && !(_edad && _acepta) ? null : _pedirCodigo, child: Text(tr('Enviarme el código'))),
    TextButton(
      onPressed: () => setState(() {
        _registro = !_registro;
        _error = null;
      }),
      child: Text(_registro ? tr('Ya tengo una cuenta') : tr('Quiero crear una cuenta')),
    ),
  ];

  List<Widget> _paso2() => [
    Text(tr('Revise su correo'), style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 6),
    Text(trf('Enviamos un código de seis cifras a {0}. Vale 10 minutos. Si no llega, mire en correo no deseado.', [_correo.text.trim()])),
    _campo(_codigo, tr('Código'), tipo: TextInputType.number, pista: const [AutofillHints.oneTimeCode], alTerminar: _entrar),
    const SizedBox(height: 14),
    FilledButton(onPressed: _ocupado ? null : _entrar, child: Text(tr('Entrar'))),
    TextButton(
      onPressed: () => setState(() {
        _enviado = false;
        _error = null;
      }),
      child: Text(tr('Usar otro correo o pedir otro código')),
    ),
  ];

  List<Widget> _dentro() {
    final t = Theme.of(context).textTheme, plata = _c.plata, oro = _c.oro;
    return [
      Text(trf('Hola, {0}', [_c.usuario]), style: t.headlineMedium),
      Text(_c.correo),
      const SizedBox(height: 14),
      Tarjeta(
        relleno: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: Image.asset('assets/pixel/planes/${oro ? 'dama-de-oro' : plata ? 'caballo-de-plata' : 'peon-de-madera'}.png', fit: BoxFit.cover, filterQuality: FilterQuality.none, excludeFromSemantics: true)),
            Container(height: 2, color: Paleta.de(context).tinta),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr(oro ? 'Dama de oro' : plata ? 'Caballo de plata' : 'Peón de madera'), style: t.titleLarge),
                  const SizedBox(height: 4),
                  Text(switch (_c) {
                    _ when !plata => tr('Gratis. Tiene el volumen I y juega con Nieve sin límite. El Caballo de plata añade los volúmenes II, III y IV y quita los topes de charla, análisis y partidas. La Dama de oro suma el audiolibro, su tomo del mes y los libros para imprimir.'),
                    Cuenta(pagoPendiente: true) => tr('No se pudo cobrar la renovación. Revise su tarjeta para no perder el plan.'),
                    Cuenta(:final termina?) => trf('Cancelado. Lo conserva hasta el {0}.', [fecha(termina)]),
                    _ => trf(_c.periodo == 'anio' ? 'Pago anual. Se renueva el {0}.' : 'Pago mensual. Se renueva el {0}.', [fecha(_c.hasta!)]),
                  }),
                  if (plata && _c.bajados) Padding(padding: const EdgeInsets.only(top: 4), child: Text(tr('Los cuatro volúmenes están en este dispositivo.'))),
                  if (oro) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_c.libros == 0 ? tr('Elija en su cuenta, en la web, qué libro quiere imprimir.') : trf(_c.libros == 1 ? 'Ya puede imprimir 1 libro. Son para su uso personal: prohibida su venta.' : 'Ya puede imprimir {0} libros. Son para su uso personal: prohibida su venta.', [_c.libros]))),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (!plata)
        // La sesión pasa al navegador, así no hay que entrar otra vez para pagar.
        FilledButton(onPressed: _ocupado ? null : () => _web(() => _c.enlaceCuenta(planes: true)), child: Text(tr('Ver precios y elegir')))
      else
        OutlinedButton(onPressed: _ocupado ? null : () => _web(_c.enlaceCuenta), child: Text(oro ? tr('Libros, recibos o cancelar') : tr('Recibos, cambiar de plan o cancelar'))),
      TextButton(onPressed: _ocupado ? null : () => _hacer(_alDia), child: Text(tr('Actualizar'))),
      TextButton(onPressed: _ocupado ? null : () => _hacer(_c.salir), child: Text(tr('Cerrar la sesión'))),
    ];
  }
}
