import 'package:material_ui/material_ui.dart';

import '../ajedrez/sesion.dart';
import '../app.dart';
import '../datos/repositorio.dart';
import '../entreno/camino.dart';
import '../entreno/entreno.dart' hide Material;
import '../entreno/libro.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tema.dart';
import 'cuenta.dart';
import 'ejercicio.dart';
import 'hoy.dart';
import 'inicio.dart';
import 'libro.dart';
import '../idioma/idioma.dart';

/// Abre la primera parada sin superar o, si no queda ninguna, el mapa.
Future<void> abrirSiguienteParada(BuildContext context) async {
  final nav = Navigator.of(context);
  final e = await Entreno.leer(Ambito.de(context), Ambito.prefs(context));
  final p = siguienteParada(e.superadas);
  await nav.push(MaterialPageRoute<void>(builder: (_) => p == null ? const PantallaCamino() : PantallaParada(p)));
}

/// Recorrido de casillas con un mundo por volumen.
class PantallaCamino extends StatelessWidget {
  const PantallaCamino({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('El Camino'))),
    body: FondoPixel(
      child: ConEntreno(
        construir: (context, e) => Pagina(
          ancho: 560,
          centrada: true,
          hijos: [
            for (var v = 1; v < titulosVolumen.length; v++) Padding(padding: const EdgeInsets.only(bottom: 16), child: Tarjeta(child: _mundo(context, v, e))),
          ],
        ),
      ),
    ),
  );

  Widget _mundo(BuildContext context, int v, Entreno e) {
    final t = Theme.of(context), paradas = [for (final p in camino) if (p.volumen == v) p];
    final actual = paradas.where((p) => !e.superadas.contains(p.id)).firstOrNull;
    const porFila = 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(trf('Mundo {0}', [romanos[v]]), style: t.textTheme.bodySmall),
        Text(tr(titulosVolumen[v]), style: t.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(actual == null ? tr('Mundo superado.') : trf('Siguiente: {0}', [tr(actual.titulo)]), style: t.textTheme.bodySmall),
        const SizedBox(height: 12),
        for (var f = 0; f * porFila < paradas.length; f++)
          Row(
            // El camino va y vuelve: las filas impares se recorren al revés.
            textDirection: f.isOdd ? TextDirection.rtl : TextDirection.ltr,
            children: [
              for (var c = 0; c < porFila; c++)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: f * porFila + c < paradas.length ? _Casilla(paradas[f * porFila + c], e, orden: f * porFila + c + 1, actual: paradas[f * porFila + c] == actual) : const SizedBox(),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla(this.p, this.e, {required this.orden, required this.actual});
  final Parada p;
  final Entreno e;
  final int orden;
  final bool actual;
  @override
  Widget build(BuildContext context) {
    final c = Paleta.de(context);
    final estrellas = e.pasos.where((x) => x.stepId == p.id).firstOrNull?.stars;
    final libre = abierta(p, e.superadas);
    void abrir() => libre ? Navigator.push(context, MaterialPageRoute<void>(builder: (_) => PantallaParada(p))) : avisar(context, tr('Antes, supere la parada anterior o haga su prueba.'));
    final texto = estrellas == null ? c.tinta : Colors.white;
    return Semantics(
      label: '$orden. ${tr(p.titulo)}, ${estrellas != null ? (estrellas == 1 ? trf('superada con {0} estrella', [estrellas]) : trf('superada con {0} estrellas', [estrellas])) : actual ? tr('siguiente') : libre ? tr('abierta') : tr('cerrada')}',
      button: true,
      excludeSemantics: true,
      onTap: abrir,
      child: Container(
        decoration: BoxDecoration(
          color: estrellas != null ? c.hecho : orden.isOdd ? c.crema : Color.lerp(c.crema, c.tinta, .14),
          border: Border.all(color: actual ? c.oro : c.tinta, width: actual ? 4 : 1),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: abrir,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (actual) const Pixel('nieve/sprite', tamano: 44) else if (!libre) Icon(Icons.lock_outline, color: texto, size: 22) else Text('$orden', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: texto)),
                if (estrellas != null) Positioned(bottom: 4, child: Row(children: [for (var i = 0; i < 3; i++) Icon(i < estrellas ? Icons.star : Icons.star_border, size: 15, color: c.oro)])),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una parada: leer, practicar y superar el reto.
class PantallaParada extends StatefulWidget {
  const PantallaParada(this.parada, {super.key});
  final Parada parada;
  @override
  State<PantallaParada> createState() => _PantallaParadaState();
}

class _PantallaParadaState extends State<PantallaParada> {
  late final _repo = Ambito.de(context);
  late final _capitulos = _repo.capitulos();
  late final p = widget.parada;

  Future<void> _reto(Entreno e, {bool salto = false}) async {
    if (salto && !await primeroLoDeHoy(context, area: Area.teoria)) return;
    if (!mounted) return;
    final reto = ejerciciosDe(p, e.ejercicios).reto;
    final r = await abrirSerie(context, reto, titulo: salto ? tr('Prueba') : tr('Reto final'), resumen: false); // El Camino ya dice cómo fue.
    if (!mounted) return;
    if (r.length < reto.length) {
      if (r.isNotEmpty) avisar(context, tr('El reto quedó a medias. Puede empezarlo cuando quiera.'));
      return;
    }
    final errores = r.where((x) => x != Estado.aprobado).length, n = estrellas(errores, salto: salto);
    if (n > 0) await _repo.superarPaso(p.id, n);
    if (!mounted) return;
    final i = camino.indexOf(p), sigue = n > 0 && i + 1 < camino.length ? camino[i + 1] : null;
    final otra = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        icon: Nieve(n > 0 ? 'hablando' : 'disponible', tamano: 96),
        title: Text(n > 0 ? tr('Parada superada') : tr('Todavía no')),
        content: Text(
          n > 0
              ? '${trf('{0} de {1} a la primera.', [reto.length - errores, reto.length])} ${n == 1 ? tr('Gana 1 estrella.') : trf('Gana {0} estrellas.', [n])}'
              : '${trf('{0} de {1} a la primera.', [reto.length - errores, reto.length])} ${salto ? tr('La prueba admite un error: practique un poco y siga por el reto final.') : tr('El reto admite dos errores. Repase la explicación y repítalo cuando quiera.')}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cerrar'))),
          if (sigue != null) FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(trf('Seguir: {0}', [tr(sigue.titulo)]))),
        ],
      ),
    );
    if (otra == true && mounted) await Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => PantallaParada(sigue!)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(p.titulo))),
    body: ConEntreno(
      construir: (context, e) {
        final t = Theme.of(context);
        if (!_repo.abierto(p.volumen)) return const Pagina(ancho: 620, hijos: [FaltaVolumen()]);
        final practica = ejerciciosDe(p, e.ejercicios).practica;
        final faltan = [for (final x in practica) if (!e.resumen.ultimo.containsKey(x.exerciseId)) x];
        final superada = e.superadas.contains(p.id);
        return Pagina(
          ancho: 620,
          hijos: [
            Titulo(tr('1. La explicación')),
            FutureBuilder(
              future: _capitulos,
              builder: (context, c) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final s in seccionesDe(p, c.data ?? const <Capitulo>[]))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_repo.breves[s.locationId] ?? s.topic, style: t.textTheme.bodyLarge),
                          TextButton.icon(onPressed: () => abrirLector(context, edicion: s.editionId, pagina: s.pageStart), icon: const Icon(Icons.menu_book), label: Text(trf('{0}, página {1}', [s.topic, s.pageStart]))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Titulo(tr('2. La práctica')),
            Text(faltan.isEmpty ? trf('Los {0} ejercicios están hechos.', [practica.length]) : trf('{0} de {1} ejercicios hechos.', [practica.length - faltan.length, practica.length])),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: () => abrirSerie(context, faltan.isEmpty ? practica : faltan, titulo: tr('Práctica')), child: Text(faltan.isEmpty ? tr('Repetir la práctica') : tr('Practicar'))),
            Titulo(tr('3. El reto final')),
            Text(tr('Cinco ejercicios. Se supera con dos errores como mucho.')),
            const SizedBox(height: 10),
            FilledButton(onPressed: faltan.isEmpty || superada ? () => _reto(e) : null, child: Text(superada ? tr('Repetir el reto') : tr('Empezar el reto'))),
            if (!superada) ...[
              if (faltan.isNotEmpty) Text(tr('Se abre al terminar la práctica.'), style: t.textTheme.bodySmall),
              Titulo(tr('¿Ya lo sabe?')),
              Text(tr('Haga la prueba para saltar esta parada. Admite un error.')),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () => _reto(e, salto: true), child: Text(tr('Hacer la prueba'))),
            ],
          ],
        );
      },
    ),
  );
}
