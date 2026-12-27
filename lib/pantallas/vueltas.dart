import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/sesion.dart';
import '../app.dart';
import '../datos/base.dart';
import '../entreno/vueltas.dart';
import '../ui/comunes.dart';
import 'ejercicio.dart';

/// Vueltas de Nieve.
class PantallaVueltas extends StatefulWidget {
  const PantallaVueltas({super.key});
  @override
  State<PantallaVueltas> createState() => _PantallaVueltasState();
}

class _PantallaVueltasState extends State<PantallaVueltas> {
  late final _repo = Ambito.de(context);
  late final _prefs = Ambito.prefs(context);
  late final _ejercicios = _repo.todosLosEjercicios();
  var _abierto = false;

  /// Hace una tanda y devuelve cuántos se hicieron, cuántos bien y cuánto se tardó.
  Future<(int, int, int)> _tanda(List<Ejercicio> l, String titulo) async {
    final antes = {for (final i in await _repo.db.select(_repo.db.trainingAttempts).get()) i.attemptId};
    if (!mounted) return (0, 0, 0);
    final r = await abrirSerie(context, l, titulo: titulo, resumen: false, oculta: true);
    final ids = {for (final e in l.take(r.length)) e.exerciseId};
    final nuevos = (await _repo.db.select(_repo.db.trainingAttempts).get()).where((i) => !antes.contains(i.attemptId) && ids.contains(i.exerciseId));
    return (r.length, r.where((e) => e == Estado.aprobado).length, nuevos.fold(0, (s, i) => s + i.seconds));
  }

  Future<void> _seguir(List<Ejercicio> todos) async {
    if (_abierto) return;
    _abierto = true;
    var v = Vueltas.leer(_prefs);
    if (v.serie.isEmpty) v = Vueltas(serie: Vueltas.elegir(todos));
    await v.guardar(_prefs);
    final porId = {for (final e in todos) e.exerciseId: e};
    final l = [for (final id in v.serie.skip(v.hechos).take(porTanda)) ?porId[id]];
    final (hechos, bien, segundos) = await _tanda(l, trf('Vuelta {0}', [v.historial.length + 1]));
    if (hechos > 0) await v.avanzar(hechos, bien, segundos).guardar(_prefs);
    _abierto = false;
    if (mounted) setState(() {});
  }

  Future<void> _nuevas(List<Ejercicio> todos) async {
    if (_abierto) return;
    _abierto = true;
    final v = Vueltas.leer(_prefs);
    final hechos = {for (final i in await _repo.db.select(_repo.db.trainingAttempts).get()) i.exerciseId};
    final porId = {for (final e in todos) e.exerciseId: e};
    final l = [for (final id in Vueltas.elegir(todos, cuantos: tamanoNuevas, sin: {...v.serie, ...hechos})) ?porId[id]];
    final (n, bien, segundos) = await _tanda(l, tr('Posiciones nuevas'));
    if (n > 0) await Vueltas(serie: v.serie, historial: v.historial, hechos: v.hechos, aciertos: v.aciertos, segundos: v.segundos, nuevas: (aciertos: bien, total: n, segundos: segundos)).guardar(_prefs);
    _abierto = false;
    if (mounted) setState(() {});
  }

  Future<void> _empezarDeNuevo() async {
    if (!await confirmar(context, titulo: tr('¿Empezar otra serie?'), texto: tr('Se borran las vueltas anotadas. Sus ejercicios hechos se conservan.'), si: tr('Empezar'))) return;
    await _prefs.poner('vueltas', null);
    if (mounted) setState(() {});
  }

  String _media(Vuelta v) => trf('{0} s por ejercicio', [(v.segundos / v.total).round()]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Vueltas de Nieve'))),
    body: FutureBuilder(
      future: _ejercicios,
      builder: (context, c) {
        if (!c.hasData) return const Center(child: CircularProgressIndicator());
        final v = Vueltas.leer(_prefs), t = Theme.of(context);
        return Pagina(
          ancho: 620,
          hijos: [
            Text(trf('Los mismos {0} mates, una vuelta tras otra, cada vez en menos tiempo. Puede parar cuando quiera y seguir después.', [tamanoSerie]), style: t.textTheme.bodyLarge),
            const SizedBox(height: 12),
            for (final (i, x) in v.historial.indexed) Fila(trf('Vuelta {0}', [i + 1]), sub: '${trf('{0} de {1} aciertos.', [x.aciertos, x.total])} ${_media(x)}', valor: duracion(Duration(seconds: x.segundos))),
            if (v.historial.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(trf('Meta de esta vuelta: menos de {0}.', [duracion(Duration(seconds: v.historial.last.segundos))]), style: t.textTheme.titleMedium)),
            if (v.hechos > 0) Text(trf('Lleva {0} de {1}: {2} aciertos en {3}.', [v.hechos, v.serie.length, v.aciertos, duracion(Duration(seconds: v.segundos))])),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => _seguir(c.data!), child: Text(trf(v.hechos > 0 ? 'Seguir la vuelta {0}' : 'Empezar la vuelta {0}', [v.historial.length + 1]))),
            if (v.historial.length >= 2) ...[
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () => _nuevas(c.data!), child: Text(tr('Cerrar con posiciones nuevas'))),
            ],
            if (v.nuevas case final n?) Fila(tr('Posiciones nuevas'), sub: trf('{0} de {1} aciertos', [n.aciertos, n.total]), valor: _media(n)),
            if (v.serie.isNotEmpty) TextButton(onPressed: _empezarDeNuevo, child: Text(tr('Empezar otra serie'))),
          ],
        );
      },
    ),
  );
}
