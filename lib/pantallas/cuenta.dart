import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../cuenta/cuenta.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tema.dart';

Future<void> abrirCuenta(BuildContext context) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaCuenta()));

const noEnLaGratis = 'Este volumen no está en la app gratis.';

/// Se ve en el lugar de un volumen que el plan no tiene.
class FaltaVolumen extends StatelessWidget {
  const FaltaVolumen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Ambito.cuenta(context);
    if (c.gratis) return Text(tr(noEnLaGratis));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(c.plata ? tr('Ya es suyo. Solo falta descargarlo.') : tr('Está en el Caballo de plata.')),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => abrirCuenta(context), child: Text(c.plata ? tr('Descargar') : tr('Ver los planes'))),
      ],
    );
  }
}

/// Una función de pago en una lista. Sin el plan dice cuál la trae y lleva a los planes; en la versión personal está siempre abierta y en la gratis no sale.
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
    if (c.gratis) return const SizedBox.shrink();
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
  const PantallaCuenta({super.key, this.abrir = _navegador});

  /// Abre una dirección fuera de la app. Las pruebas lo cambian.
  final Future<bool> Function(Uri) abrir;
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
    if (!_c.plata || _c.bajados || !mounted) return;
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
          ...!_c.dentro ? (_enviado ? _paso2() : _paso1()) : _dentro(),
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
                    _ when !plata => tr('Gratis. Tiene el volumen I y las funciones gratuitas de la app. El Caballo de plata añade los volúmenes II, III y IV, y la Dama de oro, además, los libros para imprimir.'),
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
