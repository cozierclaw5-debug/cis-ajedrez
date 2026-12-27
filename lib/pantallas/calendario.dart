import 'package:material_ui/material_ui.dart';

import '../ajedrez/sesion.dart';
import '../app.dart';
import '../datos/base.dart';
import '../datos/preferencias.dart';
import '../entreno/camino.dart';
import '../entreno/entreno.dart' hide Material;
import '../entreno/plan.dart';
import '../ui/comunes.dart';
import '../ui/pixel.dart';
import '../ui/tema.dart';
import 'inicio.dart';
import '../idioma/idioma.dart';

/// Azules de un día entrenado, de menos a más práctica. El texto blanco se lee sobre los tres.
const _azules = [Color(0xff3f78b5), Color(0xff2c5d94), Color(0xff1b4069)];

/// Pieza dorada de cada domingo entrenado, según su orden en el mes.
const _doradas = ['p', 'n', 'b', 'r', 'q'];

String diasEsteMes(int n) => switch (n) {
  0 => tr('Este mes está por empezar.'),
  1 => tr('Lleva 1 día este mes.'),
  _ => trf('Lleva {0} días este mes.', [n]),
};

/// Casilla de un día, dentro del mes o de la semana.
class _Casilla extends StatelessWidget {
  const _Casilla({required this.dia, required this.entreno, required this.oscura, this.elegida = false, this.alTocar, this.nieve = false});
  final DateTime dia;
  final Entreno entreno;
  final bool oscura, elegida, nieve;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context), noche = Theme.of(context).brightness == Brightness.dark;
    final d = entreno.dias[dia], hoy = dia == entreno.hoy;
    final vacia = oscura ? Color.lerp(p.crema, p.tinta, .1)! : p.crema;
    final lleno = d == null ? vacia : _azules[d.intensidad - 1];
    final texto = d == null ? p.tinta : Colors.white;
    final domingo = d != null && dia.weekday == DateTime.sunday;
    Widget pintar(double x) => Container(
      decoration: BoxDecoration(
        color: Color.lerp(vacia, lleno, x),
        border: hoy || elegida ? Border.all(color: hoy ? p.oro : p.tinta, width: 3) : Border(bottom: BorderSide(color: Colors.black.withValues(alpha: noche || d == null ? 0 : .22), width: 4)),
      ),
      child: Stack(
        children: [
          Positioned(left: 5, top: 3, child: Text('${dia.day}', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: x < .5 ? p.tinta : texto))),
          if (domingo) Positioned(right: 3, bottom: 4, child: Pixel('rango/oro_${_doradas[(dia.day - 1) ~/ 7]}', tamano: 24)),
          if (nieve && !domingo) const Positioned(right: 2, bottom: 2, child: Pixel('nieve/sprite', tamano: 26)),
        ],
      ),
    );
    return Semantics(
      label: '${diaMes(dia)}${hoy ? ', ${tr('hoy')}' : ''}, ${d == null ? tr('sin práctica') : '${tr('entrenado')}${d.tiempo.inSeconds == 0 ? '' : ', ${duracion(d.tiempo)}'}'}${domingo ? ', ${tr('pieza dorada')}' : ''}',
      button: alTocar != null,
      selected: elegida,
      excludeSemantics: true,
      onTap: alTocar,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        // El día de hoy se pinta de azul poco a poco.
        child: hoy && d != null
            ? TweenAnimationBuilder<double>(tween: Tween(begin: Ambito.prefs(context).anima(Efecto.dia) && !MediaQuery.disableAnimationsOf(context) ? 0 : 1, end: 1), duration: const Duration(milliseconds: 900), builder: (_, x, _) => pintar(x))
            : pintar(1),
      ),
    );
  }
}

Widget _letras(BuildContext context) => Row(children: [for (final d in tr('LMXJVSD').split('')) Expanded(child: ExcludeSemantics(child: Center(child: Text(d, textScaler: TextScaler.noScaling, style: Theme.of(context).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w700)))))]);

Widget _marco(BuildContext context, Widget hijo) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: BoxDecoration(border: Border.all(color: Paleta.de(context).tinta, width: 3)),
  child: hijo,
);

/// Los siete días de esta semana.
class Semana extends StatelessWidget {
  const Semana(this.e, {super.key});
  final Entreno e;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _letras(context),
      const SizedBox(height: 4),
      _marco(
        context,
        SizedBox(
          height: 52,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (var i = 0; i < 7; i++) Expanded(child: _Casilla(dia: masDias(e.hoy, i + 1 - e.hoy.weekday), entreno: e, oscura: i.isOdd))],
          ),
        ),
      ),
    ],
  );
}

/// Un mes como un tablero, con flechas para cambiarlo y lo hecho en el día que se toca.
class Mes extends StatefulWidget {
  const Mes(this.e, {super.key});
  final Entreno e;
  @override
  State<Mes> createState() => _MesState();
}

class _MesState extends State<Mes> {
  late final _hoy = widget.e.hoy;
  late var _mes = DateTime(_hoy.year, _hoy.month);
  late DateTime? _elegido = _hoy;

  void _ir(int n) => setState(() {
    _mes = DateTime(_mes.year, _mes.month + n);
    _elegido = _mes == DateTime(_hoy.year, _hoy.month) ? _hoy : null;
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), e = widget.e;
    final dias = DateTime(_mes.year, _mes.month + 1, 0).day, hueco = _mes.weekday - 1;
    final nombre = meses[_mes.month - 1], actual = _mes == DateTime(_hoy.year, _hoy.month), n = e.diasDelMes(_mes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('${nombre[0].toUpperCase()}${nombre.substring(1)}${ingles ? '' : ' de'} ${_mes.year}', style: t.textTheme.titleMedium)),
            IconButton(tooltip: tr('Mes anterior'), onPressed: () => _ir(-1), icon: const Icon(Icons.chevron_left)),
            IconButton(tooltip: tr('Mes siguiente'), onPressed: actual ? null : () => _ir(1), icon: const Icon(Icons.chevron_right)),
          ],
        ),
        Text(actual ? diasEsteMes(n) : n == 1 ? tr('1 día entrenado.') : trf('{0} días entrenados.', [n])),
        const SizedBox(height: 10),
        _letras(context),
        const SizedBox(height: 4),
        _marco(
          context,
          Column(
            children: [
              for (var s = 0; s * 7 < dias + hueco; s++)
                SizedBox(
                  height: 56,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < 7; c++)
                        Expanded(
                          child: switch (DateTime(_mes.year, _mes.month, s * 7 + c - hueco + 1)) {
                            final d when d.month != _mes.month => ColoredBox(color: (s + c).isOdd ? Color.lerp(Paleta.de(context).crema, Paleta.de(context).tinta, .1)! : Paleta.de(context).crema),
                            final d => _Casilla(dia: d, entreno: e, oscura: (s + c).isOdd, elegida: d == _elegido, nieve: d == _hoy, alTocar: () => setState(() => _elegido = d)),
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (_elegido case final d?) ...[const SizedBox(height: 6), _Hecho(d, e)],
      ],
    );
  }
}

/// Lo que se hizo un día.
class _Hecho extends StatelessWidget {
  const _Hecho(this.dia, this.e);
  final DateTime dia;
  final Entreno e;
  @override
  Widget build(BuildContext context) {
    final d = e.dias[dia], cabecera = '${tr(diasSemana[dia.weekday - 1])}${ingles ? ',' : ''} ${diaMes(dia)}';
    final practicas = <String, int>{};
    for (final p in d?.practicas ?? const <Practica>[]) {
      practicas.update(datosPractica(p.kind).$1, (s) => s + p.seconds, ifAbsent: () => p.seconds);
    }
    final bien = d?.intentos.where((i) => i.status == Estado.aprobado).length ?? 0, n = d?.intentos.length ?? 0;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Titulo('${cabecera[0].toUpperCase()}${cabecera.substring(1)}'),
          if (d == null) Text(dia == e.hoy ? tr('Todavía no hay práctica hoy.') : dia.isAfter(e.hoy) ? tr('Este día aún no ha llegado.') : tr('Sin práctica registrada.')),
          if (n > 0) Fila(n == 1 ? tr('1 ejercicio') : trf('{0} ejercicios', [n]), sub: bien == 1 ? trf('{0} aprobado', [bien]) : trf('{0} aprobados', [bien]), valor: duracion(Duration(seconds: d!.intentos.fold(0, (s, i) => s + i.seconds)))),
          for (final MapEntry(:key, :value) in practicas.entries) Fila(tr(key), valor: duracion(Duration(seconds: value))),
          for (final p in d?.pasos ?? const <Paso>[])
            if (camino.where((x) => x.id == p.stepId).firstOrNull case final x?) Fila(trf('Parada superada: {0}', [tr(x.titulo)]), valor: p.stars == 1 ? tr('1 estrella') : trf('{0} estrellas', [p.stars])),
        ],
      ),
    );
  }
}

class PantallaCalendario extends StatelessWidget {
  const PantallaCalendario({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Calendario'))),
    body: ConEntreno(construir: (context, e) => Pagina(ancho: 560, centrada: true, hijos: [Mes(e)])),
  );
}
