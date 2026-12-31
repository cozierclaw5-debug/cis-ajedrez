import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../datos/base.dart';
import '../datos/perfiles.dart';
import '../datos/repositorio.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import 'cuenta.dart';

/// Abre la app de la persona elegida. Al cambiar, cierra una base y abre otra.
class Casa extends StatefulWidget {
  const Casa({super.key, required this.perfiles, required this.abrir});
  final Perfiles perfiles;
  final Base Function(String nombre) abrir;

  /// Nulo en las pruebas que no pasan por aquí.
  static CasaEstado? de(BuildContext c) => c.findAncestorStateOfType<CasaEstado>();
  @override
  State<Casa> createState() => CasaEstado();
}

class CasaEstado extends State<Casa> {
  Perfiles get perfiles => widget.perfiles;
  late var _base = widget.abrir(Perfiles.base(perfiles.actual));
  late var _repo = Repositorio(_base);

  Future<void> cambiar(int id) async {
    if (id == perfiles.actual) return;
    await perfiles.elegir(id);
    if (!mounted) return;
    final vieja = _base;
    setState(() {
      _base = widget.abrir(Perfiles.base(id));
      _repo = Repositorio(_base);
    });
    // Después de dibujar: la app anterior termina de guardar antes de cerrar su base.
    await WidgetsBinding.instance.endOfFrame;
    await vieja.close();
  }

  @override
  Widget build(BuildContext context) => Cis(key: ValueKey(perfiles.actual), repositorio: _repo, bienvenida: true);
}

/// «Dama para la casa»: hasta tres personas con la misma cuenta, cada una con lo suyo.
class PantallaPerfiles extends StatefulWidget {
  const PantallaPerfiles({super.key, required this.casa});
  final CasaEstado casa;
  @override
  State<PantallaPerfiles> createState() => _PantallaPerfilesState();
}

class _PantallaPerfilesState extends State<PantallaPerfiles> {
  Perfiles get _p => widget.casa.perfiles;
  static String nombre(Perfil p) => p.nombre.isEmpty ? tr('Principal') : p.nombre;

  Future<String?> _pedirNombre(String titulo, [String inicial = '']) {
    final c = TextEditingController(text: inicial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: TextField(controller: c, autofocus: true, maxLength: 24, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: tr('Nombre')), onSubmitted: (v) => Navigator.pop(context, v)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancelar'))),
          FilledButton(onPressed: () => Navigator.pop(context, c.text), child: Text(tr('Guardar'))),
        ],
      ),
    );
  }

  Future<void> _crear() async {
    final n = (await _pedirNombre(tr('¿Quién más va a entrenar?')))?.trim();
    if (n == null || n.isEmpty) return;
    await _p.crear(n);
    if (mounted) setState(() {});
  }

  Future<void> _nombrar(Perfil p) async {
    final n = (await _pedirNombre(tr('Cambiar el nombre'), p.nombre))?.trim();
    if (n == null || n.isEmpty) return;
    await _p.nombrar(p.id, n);
    if (mounted) setState(() {});
  }

  Future<void> _borrar(Perfil p) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trf('¿Borrar a {0}?', [nombre(p)])),
        content: Text(tr('Se borran de este dispositivo sus partidas, sus notas y su progreso. No se puede deshacer.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('Cancelar'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('Borrar'))),
        ],
      ),
    );
    if (si != true) return;
    await _p.borrar(p.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final abierto = Ambito.cuenta(context).todoAbierto;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Personas de la casa'))),
      body: Pagina(
        ancho: 560,
        hijos: [
          Text(tr('Hasta tres personas en este dispositivo. Cada una tiene sus partidas, sus notas, su progreso y sus ajustes, y no ve los de las demás.')),
          const SizedBox(height: 12),
          for (final p in _p.lista) ...[
            Tarjeta(
              relleno: const EdgeInsets.fromLTRB(16, 6, 6, 6),
              child: Row(
                children: [
                  Expanded(child: Text(nombre(p), style: Theme.of(context).textTheme.titleMedium)),
                  if (p.id == _p.actual) Text(tr('En uso')) else TextButton(onPressed: () => widget.casa.cambiar(p.id), child: Text(tr('Entrar'))),
                  IconButton(tooltip: trf('Cambiar el nombre de {0}', [nombre(p)]), onPressed: () => _nombrar(p), icon: const Icon(Icons.edit_outlined)),
                  if (p.id != 0 && p.id != _p.actual) IconButton(tooltip: trf('Borrar a {0}', [nombre(p)]), onPressed: () => _borrar(p), icon: const Icon(Icons.delete_outline)),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (_p.lista.length < Perfiles.maximo)
            FilledButton(onPressed: abierto ? _crear : () => abrirCuenta(context), child: Text(abierto ? tr('Añadir a una persona') : tr('Añadir personas con la Dama de oro'))),
          const SizedBox(height: 8),
          Text(tr('No lleva contraseña: cualquiera que use este dispositivo puede cambiar de persona.'), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
