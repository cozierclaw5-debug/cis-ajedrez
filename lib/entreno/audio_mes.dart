import '../ajedrez/explicacion.dart';
import '../ajedrez/notacion.dart';
import '../nieve/estudio.dart';
import '../ui/comunes.dart' show meses;
import 'informe.dart';
import 'libro.dart';
import 'respuesta.dart' show enEspanol;
import 'tomo.dart' show paginaDelError;
import 'tomo_mes.dart';

/// «El audio de su mes»: lo que Nieve cuenta del mes, en párrafos. Siempre en español, como la voz y el libro.
/// Solo dice lo que está guardado. Se entiende sin tablero.
List<String> narrarMes(InformeMes i, Estudio libro) => i.vacio ? const [] : enEspanol(() => _narrar(i, libro));

const _orden = ['El que más le costó', 'El segundo', 'El tercero'];

List<String> _narrar(InformeMes i, Estudio libro) {
  final c = ContenidoTomo(i), mes = '${meses[i.mes.month - 1]} de ${i.mes.year}';
  String n(int x, String uno, String varios) => x == 1 ? '1 $uno' : '$x $varios';
  final horas = i.tiempo.inHours, minutos = i.tiempo.inMinutes % 60;
  final peores = c.errores.take(3).toList();
  final temas = {for (final x in i.repetidos.take(2)) x.key, for (final f in peores) f.tipo}.take(2);
  return [
    'Hola, soy Nieve. Este es su mes de $mes.',
    i.resumen,
    'En total fueron ${horas > 0 ? '${n(horas, 'hora', 'horas')} y ' : ''}${n(minutos, 'minuto', 'minutos')}, con ${n(i.ejercicios, 'ejercicio distinto', 'ejercicios distintos')}.',
    if (i.partidas.isNotEmpty) 'Jugó ${n(i.partidas.length, 'partida', 'partidas')}: ${n(i.victorias, 'ganada', 'ganadas')}, ${n(i.tablas, 'en tablas', 'en tablas')} y ${n(i.derrotas, 'perdida', 'perdidas')}.',
    if (peores.isNotEmpty) ...[
      'Vamos con los momentos que más pesaron.',
      for (final (k, f) in peores.indexed)
        '${_orden[k]} fue el ${f.fecha.day} de ${meses[f.fecha.month - 1]}, contra ${f.rival}. En la jugada ${f.momento.posicion.fullmoves} movió ${describir(f.momento.posicion, f.momento.jugada)}. '
            '${f.tipo.texto}. ${f.momento.mejor == null ? '' : 'Era mejor ${describir(f.momento.posicion, f.momento.mejor!)}. ${explicarJugada(f.momento.posicion, f.momento.mejor!)}'}',
    ],
    for (final x in i.repetidos.take(3)) 'Hay algo que se repitió ${x.value.length} veces: ${x.key.texto.toLowerCase()}. ${x.key.consejo}',
    for (final t in i.temas.take(3)) 'En los ejercicios, el tema que se le resistió fue «${t.first.nombreBloque}». Falló ${t.length}. Repítalos antes de pasar a otro.',
    for (final t in temas) ...[
      'Escuche lo que dice el libro sobre esto.',
      ...libro.pasajes.where((x) => x.edicion == 'v1-c04' && x.pagina == paginaDelError[t]).take(4).map((x) => x.texto),
    ],
    if (c.errores.isEmpty && i.repetidos.isEmpty && i.temas.isEmpty) 'No encontré errores confirmados este mes. Si perdió alguna partida, pídame que la revise y se la cuento la próxima vez.',
    i.terminado ? 'Eso fue todo. Empiece el mes nuevo por una sola cosa, la primera que le dije. Nos vemos en el tablero.' : 'Eso es lo que llevamos de mes. Nos vemos en el tablero.',
  ];
}
