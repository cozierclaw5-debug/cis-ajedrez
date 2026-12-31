import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../ajedrez/sesion.dart';
import '../app.dart';
import '../datos/base.dart';
import '../datos/repositorio.dart';
import '../entreno/camino.dart';
import '../entreno/entreno.dart' hide Material;
import '../entreno/examen.dart';
import '../entreno/libro.dart';
import '../entreno/mezcla.dart';
import '../entreno/puertas.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import 'camara.dart';
import 'calendario.dart';
import 'ejercicio.dart';
import 'defensa.dart';
import 'equipo.dart';
import 'escaner.dart';
import 'examen.dart';
import 'fichas.dart';
import 'hoy.dart';
import 'inicio.dart';
import 'reloj.dart';
import 'cuenta.dart';
import 'vida_real.dart';
import 'tomo.dart';
import 'vueltas.dart';

class PantallaEntrenar extends StatefulWidget {
  const PantallaEntrenar({super.key});
  @override
  State<PantallaEntrenar> createState() => _PantallaEntrenarState();
}

class _PantallaEntrenarState extends State<PantallaEntrenar> {
  late final _repo = Ambito.de(context);
  late final _capitulos = _repo.capitulos();
  final _c = TextEditingController();
  String? _error, _capitulo;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _abrir(String capitulo) async {
    final e = await _repo.buscarEjercicio(_c.text, capitulo: capitulo);
    if (!mounted) return;
    setState(() => _error = e == null ? tr('No encuentro ese ejercicio en el capítulo elegido.') : null);
    if (e != null) await Puertas.ejercicio(context, e.exerciseId);
  }

  @override
  Widget build(BuildContext context) => ConEntreno(
    construir: (context, e) {
      final parada = siguienteParada(e.superadas), hechas = camino.where((p) => e.superadas.contains(p.id)).length;
      return Pagina(
        hijos: [
          FilledButton(
            onPressed: () => Puertas.entrenarConNieve(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Pixel('nieve/sprite', tamano: 52), const SizedBox(width: 14), Flexible(child: Text(tr('Entrenar con Nieve'), style: const TextStyle(fontSize: 19)))]),
            ),
          ),
          const SizedBox(height: 16),
          Tarjeta(
            alPulsar: () => Puertas.calendario(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(tr('Su semana'), style: Theme.of(context).textTheme.titleMedium)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                const SizedBox(height: 6),
                Semana(e),
                const SizedBox(height: 8),
                Text('${diasEsteMes(e.diasDelMes(e.hoy))} ${tr('Toque para ver el mes.')}', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Titulo(tr('Lo que toca hoy'), accion: TextButton(onPressed: () => Puertas.plan(context), child: Text(tr('Mi plan')))),
          ListaHoy(e),
          Titulo(tr('El Camino')),
          Fila(
            parada == null ? tr('Ha llegado al final de lo escrito') : trf('Siguiente parada: {0}', [parada.titulo]),
            sub: trf('{0} de {1} paradas superadas', [hechas, camino.length]),
            icono: Icons.route,
            alPulsar: () => Puertas.camino(context),
          ),
          Titulo(tr('Lecciones')),
          Fila(tr('Lecciones por tema'), sub: tr('Una explicación breve y su página del libro'), icono: Icons.menu_book, alPulsar: () => Puertas.lecciones(context)),
          Titulo(tr('Partidas')),
          Fila(tr('Jugar contra Nieve'), sub: tr('Nueve niveles, con reloj o sin él'), icono: Icons.sports_esports_outlined, alPulsar: () => Puertas.jugarPartida(context)),
          Fila(tr('Mis partidas'), sub: tr('Contra Nieve y de Chess.com'), icono: Icons.history, alPulsar: () => Puertas.partidas(context)),
          Fila(tr('Fichas para imprimir'), sub: tr('Hojas de ejercicios para una clase'), icono: Icons.print_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaFichas()))),
          Fila(
            tr('Cuaderno de errores'),
            sub: switch (e.derrotas.para(e.hoy).length) {
              0 => tr('Ejercicios con sus propios errores'),
              1 => tr('1 error para practicar hoy'),
              final n => trf('{0} errores para practicar hoy', [n]),
            },
            icono: Icons.healing_outlined,
            alPulsar: () => Puertas.derrotas(context),
          ),
          Fila(
            tr('Sesión mezclada'),
            sub: tr('Unos 15 minutos, sin decir el tema'),
            icono: Icons.shuffle,
            alPulsar: () => abrirSerie(context, sesionMezclada(e.ejercicios, e.intentos, azar: Random()), titulo: tr('Sesión mezclada'), oculta: true),
          ),
          FilaPlan(
            tr('Examen del mes'),
            sub: switch (Examen.leer(Ambito.prefs(context))[Examen.mes(e.hoy)]) {
              final x? when x.terminado => trf('Este mes: {0} de {1}', [x.bien, x.ids.length]),
              _? => tr('Quedó a medias: continúelo'),
              null => tr('20 posiciones nuevas, sin ayudas'),
            },
            icono: Icons.school_outlined,
            alPulsar: () async {
              await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaExamen(ejercicios: e.ejercicios, intentos: e.intentos)));
              if (mounted) setState(() {});
            },
          ),
          FilaPlan(tr('Nieve en su equipo'), sub: tr('Juegan juntos, una jugada cada uno'), icono: Icons.group_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaEquipo()))),
          FilaPlan(tr('Vueltas de Nieve'), sub: tr('Los mismos 100 mates, cada vez en menos tiempo'), icono: Icons.replay, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaVueltas()))),
          FilaPlan(tr('Defienda su plan'), oro: true, sub: tr('Escriba su plan y Nieve lo pone a prueba'), icono: Icons.forum_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaDefensa()))),
          // Se abre también sin el plan: dentro hay una muestra gratis.
          Fila(tr('Mi tomo del mes'), sub: tr('Un PDF con sus errores y lo que dice el libro'), icono: Icons.auto_stories_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaTomo()))),
          Fila(tr('Entrenador de reloj'), sub: tr('¿Cuándo pensar y cuándo mover?'), icono: Icons.timer_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaReloj()))),
          if (hayEscaner(Ambito.cuenta(context))) const FilasEscaner(),
          FilaPlan(tr('Vista con flechas'), oro: true, sub: tr('La cámara mira su tablero. Solo para estudiar'), icono: Icons.view_in_ar, alPulsar: () => abrirCamara(context)),
          Fila(tr('Jugar en la vida real'), sub: tr('Reloj, reglas de torneo y qué hacer si algo va mal'), icono: Icons.emoji_events_outlined, alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PantallaVidaReal()))),
          Titulo(tr('Ejercicios por tema')),
          FutureBuilder(future: _capitulos, builder: (context, c) => c.hasData ? _temas(c.data!, e) : const SizedBox()),
        ],
      );
    },
  );

  Widget _temas(List<Capitulo> capitulos, Entreno e) {
    // Sin elegir, el capítulo del último ejercicio hecho.
    final clave = _capitulo ?? e.porId[e.resumen.intentos.lastOrNull?.exerciseId]?.capitulo ?? capitulos.first.clave;
    final c = capitulos.firstWhere((x) => x.clave == clave);
    final bloques = <String, List<Ejercicio>>{};
    for (final x in e.ejercicios.where((x) => x.capitulo == clave)) {
      (bloques[x.bloque] ??= []).add(x);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in {for (final x in capitulos) x.volumen})
              ChoiceChip(label: Text(trf('Volumen {0}', [romanos[v]])), selected: v == c.volumen, onSelected: (_) => setState(() => _capitulo = capitulos.firstWhere((x) => x.volumen == v).clave)),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField(
          key: ValueKey(clave),
          initialValue: clave,
          isExpanded: true,
          itemHeight: null,
          decoration: InputDecoration(labelText: tr('Capítulo')),
          items: [for (final x in capitulos.where((x) => x.volumen == c.volumen)) DropdownMenuItem(value: x.clave, child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${x.numero}. ${x.titulo}')))],
          selectedItemBuilder: (_) => [for (final x in capitulos.where((x) => x.volumen == c.volumen)) Text('${x.numero}. ${x.titulo}', overflow: TextOverflow.ellipsis)],
          onChanged: (x) => setState(() => _capitulo = x),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          onSubmitted: (_) => _abrir(clave),
          decoration: InputDecoration(
            labelText: tr('Abrir ejercicio por número'),
            hintText: tr('37 o V1-C04-T02-E0013'),
            errorText: _error,
            errorMaxLines: 3,
            suffixIcon: IconButton(tooltip: tr('Abrir'), onPressed: () => _abrir(clave), icon: const Icon(Icons.arrow_forward)),
          ),
        ),
        for (final l in bloques.values)
          Fila(
            l.first.nombreBloque,
            sub: ingles && l.length == 1 ? '1 exercise' : trf('{0} ejercicios', [l.length]),
            valor: trf('{0} aprobados', [l.where((x) => e.resumen.ultimo[x.exerciseId]?.status == Estado.aprobado).length]),
            alPulsar: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _Lista(l.first))),
          ),
      ],
    );
  }
}

/// Los ejercicios de un bloque.
class _Lista extends StatelessWidget {
  const _Lista(this.primero);
  final Ejercicio primero;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(primero.nombreBloque)),
    body: ConEntreno(
      construir: (context, e) => Pagina(
        hijos: [
          for (final x in e.ejercicios.where((x) => x.bloque == primero.bloque))
            Fila(x.nombre, sub: x.resumen, valor: (e.resumen.ultimo[x.exerciseId]?.status ?? Estado.pendiente).texto, alPulsar: () => Puertas.ejercicio(context, x.exerciseId)),
        ],
      ),
    ),
  );
}
