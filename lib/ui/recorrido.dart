import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../idioma/idioma.dart';
import '../pantallas/armazon.dart';
import 'pixel.dart';

/// Tras el diagnóstico, Nieve se asoma una sola vez y ofrece un recorrido corto. Siempre se puede omitir,
/// y la app se sigue pudiendo usar mientras tanto.
class Recorrido extends StatefulWidget {
  const Recorrido({super.key, required this.child});
  final Widget child;
  @override
  State<Recorrido> createState() => _RecorridoState();
}

class _RecorridoState extends State<Recorrido> {
  /// 0 es el saludo; después, un paso por sección.
  var _paso = 0;

  static const _pasos = <(Seccion, String)>[
    (Seccion.entrenar, 'Aquí está lo que toca hoy: su semana de entrenamiento y los ejercicios.'),
    (Seccion.inicio, 'Desde Inicio puede jugar conmigo. Usted elige mi nivel y sus piezas.'),
    (Seccion.analizar, 'Aquí revisamos sus partidas y le explico qué convenía.'),
    (Seccion.nieve, 'Y aquí conversamos. Pregúnteme de ajedrez cuando quiera.'),
  ];

  void _terminar() {
    Ambito.mandoDe(context).ir(Seccion.inicio);
    Ambito.prefs(context).ponerSi('recorrido', true);
    setState(() {});
  }

  void _seguir() {
    if (_paso == _pasos.length) return _terminar();
    Ambito.mandoDe(context).ir(_pasos[_paso].$1);
    setState(() => _paso++);
  }

  @override
  Widget build(BuildContext context) {
    final visto = Ambito.prefs(context).si('recorrido');
    final t = Theme.of(context), tam = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        widget.child,
        if (!visto)
          Positioned(
            right: 8,
            left: 8,
            // Por encima de la barra de abajo.
            bottom: 88 + MediaQuery.paddingOf(context).bottom,
            child: Align(
              alignment: Alignment.bottomRight,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1, end: 0),
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                builder: (context, x, hijo) => Transform.translate(offset: Offset(x * tam.width, 0), child: hijo),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420, maxHeight: tam.height * .55),
                  child: Card(
                    elevation: 8,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(alignment: Alignment.centerLeft, child: ExcludeSemantics(child: Pixel('nieve/sprite', tamano: 64))),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              tr(_paso == 0 ? '¡Hola! Soy Nieve. Estoy aquí para acompañarle, jugar con usted y ayudarle a entrenar. ¿Le muestro la app?' : _pasos[_paso - 1].$2),
                              style: t.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OverflowBar(
                            alignment: MainAxisAlignment.end,
                            overflowAlignment: OverflowBarAlignment.end,
                            spacing: 8,
                            children: [
                              if (_paso < _pasos.length) TextButton(onPressed: _terminar, child: Text(tr(_paso == 0 ? 'Ahora no' : 'Omitir'))),
                              FilledButton(onPressed: _seguir, child: Text(tr(_paso == 0 ? 'Sí, muéstreme' : (_paso == _pasos.length ? 'Listo' : 'Siguiente')))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
