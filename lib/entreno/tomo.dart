import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../idioma/idioma.dart';
import '../nieve/estudio.dart';
import '../nieve/ingles.dart';
import 'derrotas.dart';
import 'fichas.dart';

/// Cuántos errores entran en el tomo, empezando por los que más costaron.
const erroresPorTomo = 12;

/// La página del capítulo «Primeras partidas» que explica cada tipo de error.
const paginaDelError = {
  TipoError.mateRecibido: 6,
  TipoError.matePerdido: 8,
  TipoError.piezaRegalada: 5,
  TipoError.capturaPerdida: 4,
  TipoError.apertura: 2,
  TipoError.medioJuego: 13,
  TipoError.finales: 13,
};

/// Un PDF hecho con las partidas de la persona: sus errores como ejercicios, las páginas del libro que los explican y las soluciones.
Future<Uint8List> hacerTomo(List<Fallo> fallos, String nombre, Estudio libro, {int cuantos = erroresPorTomo}) async {
  final l = ([...fallos]..sort((a, b) => b.momento.perdida.compareTo(a.momento.perdida))).take(cuantos).toList();
  final letra = pw.Font.ttf(await rootBundle.load('assets/fuentes/Inter.ttf'));
  final piezas = await piezasPdf();
  final paginas = ({for (final f in l) paginaDelError[f.tipo]!}.toList()..sort());
  String fecha(DateTime d) => '${d.day}/${d.month}/${d.year}';

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: letra, bold: letra));
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (c) => pw.Text('${tr('CIS: ajedrez con Nieve')}   ${c.pageNumber}', style: const pw.TextStyle(fontSize: 8)),
      build: (_) => [
        pw.Text(tr('El tomo de sus partidas'), style: const pw.TextStyle(fontSize: 22)),
        if (nombre.isNotEmpty) pw.Text(nombre, style: const pw.TextStyle(fontSize: 12)),
        pw.SizedBox(height: 4),
        pw.Text(tr('Cada diagrama sale de una partida suya. Busque una jugada mejor que la que hizo.'), style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 12),
        pw.Wrap(
          spacing: 20,
          runSpacing: 14,
          children: [
            for (final (i, f) in l.indexed)
              pw.SizedBox(
                width: 250,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('${i + 1}. ${trf('Contra {0}, {1}. Jugó {2}.', [f.rival, fecha(f.fecha), sanIdioma(f.momento.posicion, f.momento.jugada)])}', maxLines: 2, style: const pw.TextStyle(fontSize: 9)),
                    pw.SizedBox(height: 4),
                    tableroPdf(f.momento.posicion, piezas),
                    pw.SizedBox(height: 4),
                    pw.Text('${tr(f.momento.bando.name == 'white' ? 'Juegan las blancas.' : 'Juegan las negras.')} ${tr('Respuesta:')} ______________', style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ),
          ],
        ),
        pw.NewPage(),
        pw.Text(tr('Lo que explica el libro'), style: const pw.TextStyle(fontSize: 16)),
        pw.Text(tr('Los diagramas que se nombran están en esas páginas del libro, en la app.'), style: const pw.TextStyle(fontSize: 9)),
        for (final n in paginas) ...[
          pw.SizedBox(height: 10),
          pw.Text(trf('Volumen I, capítulo 4, página {0}', [n]), style: const pw.TextStyle(fontSize: 12)),
          for (final x in libro.pasajes.where((x) => x.edicion == 'v1-c04' && x.pagina == n)) pw.Paragraph(text: x.texto, style: const pw.TextStyle(fontSize: 10, lineSpacing: 2)),
        ],
        pw.NewPage(),
        pw.Text(tr('Soluciones'), style: const pw.TextStyle(fontSize: 16)),
        pw.SizedBox(height: 8),
        for (final (i, f) in l.indexed) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 6), child: pw.Text('${i + 1}. ${sanIdioma(f.momento.posicion, f.momento.mejor!)}. ${f.tipo.texto}. ${f.tipo.consejo}', style: const pw.TextStyle(fontSize: 10))),
      ],
    ),
  );
  return doc.save();
}
