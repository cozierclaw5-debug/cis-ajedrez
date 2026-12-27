import 'package:material_ui/material_ui.dart';

import '../ajedrez/sesion.dart';
import '../app.dart';
import '../entreno/certificados.dart';
import '../entreno/libro.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import 'calendario.dart';
import 'inicio.dart';
import '../idioma/idioma.dart';

class PantallaProgreso extends StatelessWidget {
  const PantallaProgreso({super.key});

  @override
  Widget build(BuildContext context) => ConEntreno(
    construir: (context, e) {
      final t = Theme.of(context), r = e.resumen;
      return Pagina(
        hijos: [
          SuPieza(e, tamano: 72),
          const SizedBox(height: 14),
          Mes(e),
          const SizedBox(height: 8),
          Fila(tr('Informe del mes'), sub: tr('Qué se repitió y cómo corregirlo'), icono: Icons.insights, alPulsar: () => Puertas.informe(context)),
          Fila(tr('Certificados'), valor: trf('{0} de {1}', [certificados(Ambito.prefs(context)).length, metas.length]), icono: Icons.workspace_premium_outlined, alPulsar: () => Puertas.certificados(context)),
          Titulo(trf('Ejercicios del libro: {0}', [r.totalEjercicios])),
          for (final x in [Estado.aprobado, Estado.conAyuda, Estado.repetir, Estado.incorrecto, Estado.intentado, Estado.pendiente]) _barra(tr(x.texto), r.cuantos(x), r.totalEjercicios, t),
          Titulo(tr('Aprobados por tema')),
          for (final a in Area.values.where((a) => a != Area.partida))
            _barra(tr(a.texto), e.ejercicios.where((x) => x.area == a && r.ultimo[x.exerciseId]?.status == Estado.aprobado).length, e.ejercicios.where((x) => x.area == a).length, t),
          Titulo(tr('Precisión al primer intento')),
          Text(
            r.precision == null
                ? tr('Aparecerá cuando termine su primer ejercicio.')
                : r.primero.length == 1
                ? trf('{0} % sin errores ni ayudas, sobre {1} ejercicio.', [r.precision, r.primero.length])
                : trf('{0} % sin errores ni ayudas, sobre {1} ejercicios.', [r.precision, r.primero.length]),
          ),
          const SizedBox(height: 4),
          Text(tr('Aprobar muchos ejercicios no equivale a dominar el tema: el repaso lo comprueba.'), style: t.textTheme.bodySmall),
        ],
      );
    },
  );

  Widget _barra(String nombre, int n, int total, ThemeData t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        SizedBox(width: 150, child: Text(nombre)),
        Expanded(child: LinearProgressIndicator(value: total == 0 ? 0 : n / total, minHeight: 6, backgroundColor: t.colorScheme.outlineVariant, semanticsLabel: trf('{0}: {1} de {2}', [nombre, n, total]))),
        SizedBox(width: 44, child: Text('$n', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700))),
      ],
    ),
  );
}
