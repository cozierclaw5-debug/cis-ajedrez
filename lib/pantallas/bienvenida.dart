import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../entreno/plan.dart';
import '../entreno/puertas.dart';
import '../ui/comunes.dart';
import 'primer_paso.dart';
import '../idioma/idioma.dart';

/// Primera conversación con Nieve: nombre, ocho preguntas y la semana. Se puede saltar y repetir.
class PantallaBienvenida extends StatefulWidget {
  const PantallaBienvenida({super.key});
  @override
  State<PantallaBienvenida> createState() => _PantallaBienvenidaState();
}

class _PantallaBienvenidaState extends State<PantallaBienvenida> {
  late final _prefs = Ambito.prefs(context);
  late final _nombre = TextEditingController(text: _prefs.nombre);
  final _respuestas = <Perfil>[];
  var _paso = 0; // 0 nombre, 1 a 8 preguntas, 9 resultado, 10 la semana.
  final _dias = {0, 1, 2, 3, 4, 5};
  var _minutos = 20;

  /// Si ya sabe jugar. Mientras no sea nulo y no haya preguntas, se hace el primer ejercicio.
  bool? _sabe;

  static const _resultado = 9, _semana = 10;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _saltar() async {
    // Sin plan guardado se deja uno sencillo; si ya había uno, no se toca.
    if (PlanSemana.leer(_prefs.leer('plan')) == null) await _prefs.poner('plan', PlanSemana.inicial().aJson());
    await _cerrar();
  }

  Future<void> _crear() async {
    // Se pide ahora: al cerrar, esta pantalla deja de existir y ya no podría.
    final r = valorar(_respuestas), mando = Ambito.mandoDe(context);
    await _prefs.poner('plan', PlanSemana.crear(perfil: r.perfil, debil: r.debil.area, entrena: _dias, minutos: _minutos).aJson());
    await _cerrar();
    // La pantalla de inicio sustituye a esta: el plan se abre encima.
    if (mando.contexto case final c? when c.mounted) await Puertas.plan(c);
  }

  Future<void> _cerrar() async {
    final nav = Navigator.of(context), encima = nav.canPop();
    if (_nombre.text.trim().isNotEmpty) await _prefs.poner('nombre', _nombre.text.trim());
    await _prefs.ponerSi('bienvenida', true);
    // Quien no sabe jugar empieza contra el nivel más suave y con El Camino a mano en Inicio.
    if (_sabe == false) {
      await _prefs.poner('partida.nivel', '1');
      await _prefs.ponerSi('empieza', true);
    }
    if (encima) nav.pop();
  }

  void _elegir(Perfil p) => setState(() {
    _respuestas.add(p);
    _paso++;
  });

  void _atras() => setState(() {
    if (_paso == 0) {
      _sabe = null;
      return;
    }
    _paso--;
    if (_paso < _resultado && _respuestas.length >= _paso && _respuestas.isNotEmpty) _respuestas.removeLast();
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _paso == 0 && _sabe == null,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) _atras();
    },
    child: Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: _paso > 0 || _sabe != null ? BackButton(onPressed: _atras) : null,
        title: Text(_paso == 0 ? (_sabe == null ? tr('Bienvenida') : tr('Su primer ejercicio')) : _paso < _resultado ? trf('Pregunta {0} de {1}', [_paso, 8]) : _paso == _resultado ? tr('Su perfil') : tr('Su semana')),
        actions: [TextButton(onPressed: _saltar, child: Text(tr('Saltar')))],
      ),
      body: Pagina(key: ValueKey((_paso, _sabe)), ancho: 560, centrada: true, hijos: _contenido(Theme.of(context))),
    ),
  );

  List<Widget> _contenido(ThemeData t) => switch (_paso) {
    0 when _sabe != null => [PrimerPaso(sabe: _sabe!, alSeguir: () => setState(() => _paso = 1), alTerminar: _saltar)],
    0 => [
      const Center(child: Nieve('hablando', tamano: 170)),
      const SizedBox(height: 12),
      Text(tr('Hola, soy Nieve'), textAlign: TextAlign.center, style: t.textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(tr('Voy a entrenar con usted. Empecemos con un ejercicio en el tablero.'), style: t.textTheme.bodyLarge),
      const SizedBox(height: 18),
      TextField(controller: _nombre, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: tr('¿Cómo se llama?'), hintText: tr('Puede dejarlo en blanco'))),
      const SizedBox(height: 18),
      Text(tr('¿Sabe jugar al ajedrez?'), textAlign: TextAlign.center, style: t.textTheme.titleLarge),
      const SizedBox(height: 10),
      FilledButton(onPressed: () => setState(() => _sabe = false), child: Text(tr('Todavía no'))),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: () => setState(() => _sabe = true), child: Text(tr('Sí, ya juego'))),
    ],
    < _resultado => [
      Text(tr(preguntasPerfil[_paso - 1].$1), style: t.textTheme.titleLarge),
      const SizedBox(height: 16),
      // El orden de las respuestas cambia en cada pregunta.
      for (var i = 0; i < Perfil.values.length; i++)
        if (Perfil.values[(i + _paso * 2) % Perfil.values.length] case final p)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(onPressed: () => _elegir(p), child: Text(tr(preguntasPerfil[_paso - 1].$2[p.index]), textAlign: TextAlign.center)),
          ),
    ],
    _resultado => () {
      final r = valorar(_respuestas);
      return [
        const Center(child: Nieve('hablando', tamano: 130)),
        const SizedBox(height: 10),
        Text(tr(r.perfil.texto), textAlign: TextAlign.center, style: t.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('${tr(r.perfil.descripcion)} ${r.explicacion}', style: t.textTheme.bodyLarge),
        const SizedBox(height: 10),
        for (final MapEntry(:key, :value) in r.puntos.entries) Fila(tr(key.texto), valor: trf('{0} de {1}', [value, _respuestas.length])),
        const SizedBox(height: 10),
        Text(trf('Lo menos elegido fue «{0}». Por eso cada día guardará unos minutos para {1}.', [tr(r.debil.texto).toLowerCase(), tr(r.debil.area.texto).toLowerCase()]), style: t.textTheme.bodyLarge),
        const SizedBox(height: 6),
        Text(tr('Es solo una orientación sobre sus gustos: no mide su nivel.'), style: t.textTheme.bodySmall),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => setState(() => _paso = _semana), child: Text(tr('Preparar mi semana'))),
      ];
    }(),
    _ => [
      Text(tr('¿Qué días quiere entrenar?'), style: t.textTheme.titleLarge),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, d) in diasSemana.indexed)
            FilterChip(label: Text('${tr(d)[0].toUpperCase()}${tr(d).substring(1)}'), selected: _dias.contains(i), onSelected: (v) => setState(() => v ? _dias.add(i) : _dias.remove(i))),
        ],
      ),
      const SizedBox(height: 20),
      Text(tr('¿Cuántos minutos cada día?'), style: t.textTheme.titleLarge),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final m in [10, 15, 20, 30, 45, 60]) ChoiceChip(label: Text('$m min'), selected: m == _minutos, onSelected: (_) => setState(() => _minutos = m))]),
      const SizedBox(height: 8),
      Text(tr('Mejor poco y a menudo. Después puede cambiar cada día por separado.'), style: t.textTheme.bodySmall),
      const SizedBox(height: 20),
      FilledButton(onPressed: _dias.isEmpty ? null : _crear, child: Text(tr('Crear mi plan'))),
      if (_dias.isEmpty) Text(tr('Elija al menos un día.')),
    ],
  };
}
