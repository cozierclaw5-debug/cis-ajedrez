import '../app.dart';
import '../mando.dart';
import '../ui/pixel.dart';
import '../ui/nieve_live.dart';
import 'package:material_ui/material_ui.dart';

import 'ajustes.dart';
import 'analizar.dart';
import 'entrenar.dart';
import 'certificados.dart';
import 'inicio.dart';
import 'libro.dart';
import 'nieve.dart';
import 'notas.dart';
import 'progreso.dart';
import '../idioma/idioma.dart';

enum Seccion {
  inicio('Inicio', 'inicio'),
  libro('Libros', 'libros'),
  entrenar('Entrenar', 'entrenar'),
  analizar('Analizar', 'analizar'),
  nieve('Nieve', 'nieve'),
  progreso('Progreso', 'calendario'),
  notas('Notas', 'chat'),
  ajustes('Ajustes', 'ajustes');

  const Seccion(this._texto, this._icono);
  final String _texto, _icono;
  String get texto => tr(_texto);
  String get dibujo => 'iconos/$_icono';
}

/// Barra inferior en pantallas estrechas; barra lateral en pantallas anchas.
class Armazon extends StatefulWidget {
  const Armazon({super.key});
  static void ir(BuildContext c, Seccion s) => Ambito.mandoDe(c).ir(s);
  @override
  State<Armazon> createState() => _ArmazonState();
}

class _ArmazonState extends State<Armazon> {
  late final Mando _mando = Ambito.mandoDe(context);
  Seccion get _actual => _mando.seccion;
  void _ir(Seccion s) => _mando.ir(s);

  Widget _cuerpo() => switch (_actual) {
    Seccion.inicio => const PantallaInicio(),
    Seccion.libro => const PantallaLibro(),
    Seccion.entrenar => const PantallaEntrenar(),
    Seccion.analizar => const NieveLive(child: PantallaAnalizar()),
    Seccion.nieve => PantallaNieve(alVerTablero: () => _ir(Seccion.analizar)),
    Seccion.progreso => const PantallaProgreso(),
    Seccion.notas => const PantallaNotas(),
    Seccion.ajustes => const PantallaAjustes(),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: _mando, builder: (context, _) => _construir(context));

  Widget _construir(BuildContext context) {
    final ancha = MediaQuery.sizeOf(context).width >= 760;
    final t = Theme.of(context);
    final cuerpo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: KeyedSubtree(key: ValueKey(_actual), child: _cuerpo())),
        const VigiaCertificados(),
      ],
    );
    final secundaria = _actual.index > Seccion.nieve.index;
    return PopScope(
      canPop: _actual == Seccion.inicio,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _ir(Seccion.inicio);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_actual.texto),
          automaticallyImplyLeading: false,
          leading: !ancha && secundaria ? BackButton(onPressed: () => _ir(Seccion.inicio)) : null,
          actions: [
            if (!ancha)
              PopupMenuButton<Seccion>(
                icon: const Icon(Icons.menu),
                tooltip: tr('Abrir menú'),
                onSelected: _ir,
                itemBuilder: (_) => [
                  for (final s in Seccion.values.skip(5))
                    PopupMenuItem(value: s, child: Row(children: [Pixel(s.dibujo), const SizedBox(width: 12), Flexible(child: Text(s.texto))])),
                ],
              ),
          ],
        ),
        body: ancha
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 210,
                    color: t.colorScheme.surfaceContainer,
                    padding: const EdgeInsets.all(12),
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final s in Seccion.values) _lateral(s, t)]),
                    ),
                  ),
                  Expanded(child: cuerpo),
                ],
              )
            : cuerpo,
        bottomNavigationBar: ancha
            ? null
            : NavigationBar(
                indicatorColor: secundaria ? Colors.transparent : t.colorScheme.secondary,
                selectedIndex: secundaria ? 0 : _actual.index,
                onDestinationSelected: (i) => _ir(Seccion.values[i]),
                destinations: [
                  for (final s in Seccion.values.take(5))
                    NavigationDestination(icon: Pixel(s.dibujo), label: s.texto),
                ],
              ),
      ),
    );
  }

  Widget _lateral(Seccion s, ThemeData t) {
    final on = s == _actual;
    return Padding(
      padding: EdgeInsets.only(top: s == Seccion.notas ? 24 : 0, bottom: 4),
      child: Semantics(
        selected: on,
        child: TextButton.icon(
          onPressed: () => _ir(s),
          icon: Pixel(s.dibujo),
          label: Text(s.texto),
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            backgroundColor: on ? t.colorScheme.secondary : null,
            foregroundColor: t.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
