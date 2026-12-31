import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../idioma/idioma.dart';
import '../nieve/asistente.dart';
import '../pantallas/llamada.dart' show CapaNieve;
import 'pixel.dart';

/// Nieve Live: la gata entra andando sobre la pantalla que se esté mirando y contesta sin salir de ella.
/// Sabe la posición del analizador o de la partida contra ella.
class NieveLive extends StatefulWidget {
  const NieveLive({super.key, required this.child, this.saludo, this.pensando, this.atajos});
  final Widget child;

  /// Lo que dice al entrar, lo que dice mientras piensa y las frases de los botones. Nulo: las del tablero.
  final String? saludo, pensando;
  final List<String>? atajos;

  static void llamar(BuildContext c) => c.findAncestorStateOfType<_NieveLiveState>()?._abrir(true);

  @override
  State<NieveLive> createState() => _NieveLiveState();
}

class _NieveLiveState extends State<NieveLive> with SingleTickerProviderStateMixin {
  late final _paseo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  final _c = TextEditingController();
  var _abierta = false, _pensando = false;
  Mensaje? _respuesta;

  void _abrir(bool si) {
    setState(() => _abierta = si);
    if (si) _paseo.forward(from: 0);
  }

  Future<void> _preguntar(String texto) async {
    if (texto.trim().isEmpty || _pensando) return;
    final nieve = Ambito.nieve(context);
    // Se habla de lo que se está viendo.
    if (nieve.mesa == null) nieve.usarAnalizador();
    setState(() => _pensando = true);
    _c.clear();
    try {
      final r = await nieve.decir(texto);
      if (mounted) setState(() => _respuesta = r);
      if (r?.orden case final o? when mounted) await nieve.aceptar(r!, o, CapaNieve.de(context).acciones);
    } finally {
      if (mounted) {
        setState(() => _pensando = false);
        _paseo.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _paseo.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, caja) => Stack(
      children: [
        Positioned.fill(child: Column(children: [Expanded(child: widget.child), if (_abierta) _panel(context, caja)])),
        if (!_abierta)
          Positioned(
            right: 12,
            bottom: 12,
            child: Semantics(
              button: true,
              label: tr('Llamar a Nieve'),
              child: InkWell(
                onTap: () => _abrir(true),
                customBorder: const CircleBorder(),
                child: CircleAvatar(radius: 30, backgroundColor: Theme.of(context).colorScheme.secondaryContainer, child: const ExcludeSemantics(child: Pixel('nieve/sprite', tamano: 44))),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _panel(BuildContext context, BoxConstraints caja) {
    final t = Theme.of(context);
    return Material(
      elevation: 8,
      color: t.colorScheme.surfaceContainer,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: caja.maxHeight * .55),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Expanded(
                      // Nieve cruza hasta su sitio, saltando un poco a cada paso.
                      child: AnimatedBuilder(
                        animation: _paseo,
                        builder: (context, gata) {
                          final v = _paseo.isAnimating ? _paseo.value : 1.0;
                          return Align(
                            alignment: Alignment(-1 + v * 2, 1),
                            child: Transform.translate(offset: Offset(0, v < 1 && (v * 10).floor().isEven ? -4 : 0), child: gata),
                          );
                        },
                        child: const ExcludeSemantics(child: Pixel('nieve/sprite', tamano: 52)),
                      ),
                    ),
                    IconButton(tooltip: tr('Cerrar'), onPressed: () => _abrir(false), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(_pensando ? widget.pensando ?? tr('Mirando la posición…') : _respuesta?.texto ?? widget.saludo ?? tr('Estoy viendo su tablero. Pregúnteme.'), style: t.textTheme.bodyLarge),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  // Lo que propone, como «Ver los planes».
                  if (!_pensando)
                    for (final p in _respuesta?.propuestas.whereType<Hacer>() ?? const <Hacer>[])
                      FilledButton(onPressed: () => Ambito.nieve(context).aceptar(_respuesta!, p, CapaNieve.de(context).acciones), child: Text(p.boton)),
                  for (final x in widget.atajos ?? [tr('¿Qué muevo?'), tr('¿Cuál es el plan?')]) ActionChip(label: Text(x), onPressed: () => _preguntar(x)),
                ],
              ),
              TextField(
                controller: _c,
                onSubmitted: _preguntar,
                decoration: InputDecoration(
                  labelText: tr('Pregunte a Nieve'),
                  suffixIcon: IconButton(tooltip: tr('Enviar'), onPressed: () => _preguntar(_c.text), icon: const Icon(Icons.arrow_upward)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
