import 'package:dartchess/dartchess.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../ajedrez/notacion.dart';
import '../ajedrez/sesion.dart';
import '../datos/base.dart';
import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../nieve/ingles.dart';
import '../ui/comunes.dart' show fecha;
import 'derrotas.dart';
import 'fichas.dart';
import 'informe.dart';
import 'libro.dart';
import 'tomo.dart' show paginaDelError;
import '../pantallas/enlaces.dart' show enlaceEjercicio, enlacePosicion, qrPdf;

/// Lo que entra en el tomo de un mes. No inventa nada: errores y fallos guardados, y ejercicios del libro que aún no ha hecho.
class ContenidoTomo {
  ContenidoTomo(this.informe) {
    final e = informe.e;
    errores = (informe.errores.values.expand((l) => l).toList()..sort((a, b) => b.momento.perdida.compareTo(a.momento.perdida))).take(maximoErrores).toList();
    final hechos = {for (final i in e.intentos) i.exerciseId};
    final delMes = {
      for (final i in e.intentos)
        if ((i.status == Estado.incorrecto || i.status == Estado.repetir) && i.finishedAt.year == informe.mes.year && i.finishedAt.month == informe.mes.month) i.exerciseId,
    };
    fallados = paraFicha([for (final id in delMes) ?e.porId[id]]).take(maximoFallados).toList();
    // Los nuevos son de los bloques donde más falló; sin fallos, del último capítulo practicado.
    final cuenta = <String, int>{};
    for (final id in delMes) {
      if (e.porId[id] case final x?) cuenta[x.bloque] = (cuenta[x.bloque] ?? 0) + 1;
    }
    final bloques = cuenta.keys.toList()..sort((a, b) => cuenta[b]!.compareTo(cuenta[a]!));
    final ultimo = e.porId[e.resumen.intentos.lastOrNull?.exerciseId]?.capitulo;
    final sinHacer = paraFicha(e.ejercicios.where((x) => !hechos.contains(x.exerciseId)));
    nuevos = [
      for (final b in bloques) ...sinHacer.where((x) => x.bloque == b).take(6),
      if (bloques.isEmpty) ...sinHacer.where((x) => ultimo == null || x.capitulo == ultimo),
    ].take(maximoNuevos).toList();
  }

  static const maximoErrores = 24, maximoFallados = 24, maximoNuevos = 18;
  final InformeMes informe;

  /// Errores de sus partidas del mes, primero los que más costaron.
  late final List<Fallo> errores;

  /// Ejercicios del libro que falló este mes.
  late final List<Ejercicio> fallados;

  /// Ejercicios sin hacer de los temas que más se le resistieron.
  late final List<Ejercicio> nuevos;

  /// Sin nada propio del mes no hay tomo.
  bool get vacio => errores.isEmpty && fallados.isEmpty;
  int get diagramas => errores.length + fallados.length + nuevos.length;
}

/// «Mi tomo del mes»: resumen, sus errores como ejercicios, lo que falló, ejercicios nuevos, las páginas del libro y las soluciones.
Future<Uint8List> hacerTomoMes(ContenidoTomo c, String nombre, Estudio libro, {String servidor = ''}) async {
  final i = c.informe;
  final letra = pw.Font.ttf(await rootBundle.load('assets/fuentes/Inter.ttf')), titulos = pw.Font.ttf(await rootBundle.load('assets/fuentes/SourceSerif4.ttf'));
  final piezas = await piezasPdf();
  pw.Text texto(String s, [double t = 10]) => pw.Text(s, style: pw.TextStyle(fontSize: t, lineSpacing: 2));
  pw.Widget titulo(String s) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 6), child: pw.Text(s, style: pw.TextStyle(font: titulos, fontSize: 18)));
  pw.Widget diagrama(int n, Position p, String enunciado, [String? enlace]) => pw.SizedBox(
    width: 250,
    height: 238,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('$n. $enunciado', maxLines: 3, style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 4),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            tableroPdf(p, piezas),
            pw.SizedBox(width: 8),
            qrPdf(enlace ?? enlacePosicion(p), servidor),
          ],
        ),
        pw.SizedBox(height: 6),
        texto('${tr('Respuesta:')} ______________________', 9),
      ],
    ),
  );
  String juegan(Side s) => tr(s == Side.white ? 'Juegan las blancas.' : 'Juegan las negras.');
  pw.Widget delLibro(int n, Ejercicio e) {
    final p = posicionDesdeFen(e.positionFen);
    return diagrama(n, p, '${e.statement.startsWith('Juega') ? '' : '${juegan(p.turn)} '}${e.statement}', enlaceEjercicio(e.exerciseId));
  }

  final deErrores = c.errores.length, deFallados = deErrores + c.fallados.length;
  final paginas = ({for (final f in c.errores) paginaDelError[f.tipo]!}.toList()..sort());
  final horas = i.tiempo.inHours, minutos = i.tiempo.inMinutes % 60;

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: letra, bold: letra), title: trf('Mi tomo de {0}', [i.nombre]));
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (x) => pw.Text('${tr('CIS: ajedrez con Nieve')}   ${x.pageNumber}', style: const pw.TextStyle(fontSize: 8)),
      build: (_) => [
        pw.SizedBox(height: 60),
        pw.Text(trf('Mi tomo de {0}', [i.nombre]), style: pw.TextStyle(font: titulos, fontSize: 30)),
        if (nombre.isNotEmpty) texto(nombre, 14),
        pw.SizedBox(height: 18),
        texto(i.resumen, 12),
        pw.SizedBox(height: 12),
        texto(trf('Partidas: {0}. Ganadas {1}, tablas {2}, perdidas {3}.', [i.partidas.length, i.victorias, i.tablas, i.derrotas]), 12),
        texto(trf('Ejercicios distintos: {0}. Tiempo: {1} h {2} min.', [i.ejercicios, horas, minutos]), 12),
        if (i.sinRevisar > 0) texto(trf('Derrotas sin revisar: {0}. Ábralas en «Cuaderno de errores» y vuelva a crear el tomo para incluirlas.', [i.sinRevisar])),
        pw.SizedBox(height: 18),
        titulo(tr('Para el mes que viene')),
        if (i.repetidos.isEmpty && i.temas.isEmpty) texto(tr('Ningún error se repitió lo suficiente para señalar uno. Siga con su plan.')),
        for (final x in i.repetidos.take(3)) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 5), child: texto('${trf('{0}, {1} veces.', [x.key.texto, x.value.length])} ${x.key.consejo}', 11)),
        for (final l in i.temas.take(3)) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 5), child: texto(trf('Repase «{0}»: falló {1} ejercicios.', [l.first.nombreBloque, l.length]), 11)),
        if (c.errores.isNotEmpty) ...[
          pw.NewPage(),
          titulo(tr('Sus partidas, otra vez')),
          texto(tr('Cada diagrama sale de una partida suya. Busque una jugada mejor que la que hizo.')),
          texto(tr('Apunte la cámara del teléfono al código de cada diagrama para seguirlo en CIS con Nieve.')),
          pw.SizedBox(height: 10),
          pw.Wrap(
            spacing: 20,
            children: [
              for (final (n, f) in c.errores.indexed) diagrama(n + 1, f.momento.posicion, '${trf('Contra {0}, {1}. Jugó {2}.', [f.rival, fecha(f.fecha), sanIdioma(f.momento.posicion, f.momento.jugada)])} ${juegan(f.momento.bando)}'),
            ],
          ),
        ],
        if (c.fallados.isNotEmpty) ...[
          pw.NewPage(),
          titulo(tr('Lo que falló este mes')),
          pw.Wrap(spacing: 20, children: [for (final (n, e) in c.fallados.indexed) delLibro(deErrores + n + 1, e)]),
        ],
        if (c.nuevos.isNotEmpty) ...[
          pw.NewPage(),
          titulo(tr('Nuevos, de los temas que más le costaron')),
          pw.Wrap(spacing: 20, children: [for (final (n, e) in c.nuevos.indexed) delLibro(deFallados + n + 1, e)]),
        ],
        if (paginas.isNotEmpty) ...[
          pw.NewPage(),
          titulo(tr('Lo que explica el libro')),
          texto(tr('Los diagramas que se nombran están en esas páginas del libro, en la app.'), 9),
          for (final n in paginas) ...[
            pw.SizedBox(height: 10),
            texto(trf('Volumen I, capítulo 4, página {0}', [n]), 12),
            for (final x in libro.pasajes.where((x) => x.edicion == 'v1-c04' && x.pagina == n)) pw.Paragraph(text: x.texto, style: const pw.TextStyle(fontSize: 10, lineSpacing: 2)),
          ],
        ],
        pw.NewPage(),
        titulo(tr('Soluciones')),
        for (final (n, f) in c.errores.indexed) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 5), child: texto('${n + 1}. ${sanIdioma(f.momento.posicion, f.momento.mejor!)}. ${f.tipo.texto}. ${f.tipo.consejo}', 9)),
        for (final (n, e) in [...c.fallados, ...c.nuevos].indexed) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 5), child: texto('${deErrores + n + 1}. ${e.solutionExplanation}', 9)),
      ],
    ),
  );
  return doc.save();
}
