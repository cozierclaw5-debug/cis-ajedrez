import '../idioma/idioma.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../ajedrez/notacion.dart';
import '../datos/base.dart';
import 'libro.dart';
import 'respuesta.dart';

/// Los ejercicios de [l] que se pueden resolver en papel: con diagrama a la vista y respuesta corta.
List<Ejercicio> paraFicha(Iterable<Ejercicio> l) => [
  for (final e in l)
    if (e.positionFen.isNotEmpty && diagramaVisible(e) && !posicionSecreta(e) && !e.desdeLejos) e,
];

Future<Map<String, String>> piezasPdf() async => {
  for (final c in ['w', 'b'])
    for (final p in ['p', 'n', 'b', 'r', 'q', 'k']) '$c$p': await rootBundle.loadString('assets/piezas/libro/$c$p.svg'),
};

/// Un diagrama para imprimir.
pw.Widget tableroPdf(Position p, Map<String, String> piezas, {double lado = 168}) {
  final casilla = lado / 8;
  return pw.Container(
    foregroundDecoration: pw.BoxDecoration(border: pw.Border.all(width: .8)),
    child: pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        for (var f = 7; f >= 0; f--)
          pw.Row(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              for (var c = 0; c < 8; c++)
                pw.Container(
                  width: casilla,
                  height: casilla,
                  color: (f + c).isEven ? const PdfColor.fromInt(0xffc9c2b8) : PdfColors.white,
                  child: switch (p.board.pieceAt(Square(f * 8 + c))) {
                    final x? => pw.SvgImage(svg: piezas['${x.color == Side.white ? 'w' : 'b'}${x.role.letter}']!),
                    null => null,
                  },
                ),
            ],
          ),
      ],
    ),
  );
}

/// Hoja A4 con seis diagramas por página y las soluciones aparte, para repartir en clase.
Future<Uint8List> hacerFicha(String titulo, List<Ejercicio> l) async {
  final letra = pw.Font.ttf(await rootBundle.load('assets/fuentes/Inter.ttf'));
  final piezas = await piezasPdf();
  pw.Widget uno(int n, Ejercicio e) {
    final p = posicionDesdeFen(e.positionFen);
    return pw.SizedBox(
      width: 250,
      height: 238,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('$n. ${e.statement.startsWith('Juega') ? '' : '${tr(p.turn == Side.white ? 'Juegan las blancas.' : 'Juegan las negras.')} '}${e.statement}', maxLines: 3, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 4),
          tableroPdf(p, piezas),
          pw.SizedBox(height: 6),
          pw.Text('${tr('Respuesta:')} ______________________', style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );
  }

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: letra, bold: letra));
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      header: (_) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 8), child: pw.Text('$titulo        ${tr('Nombre:')} ______________________', style: const pw.TextStyle(fontSize: 11))),
      footer: (_) => pw.Text(tr('CIS: ajedrez con Nieve'), style: const pw.TextStyle(fontSize: 8)),
      build: (_) => [
        pw.Wrap(spacing: 20, children: [for (final (i, e) in l.indexed) uno(i + 1, e)]),
        pw.NewPage(),
        pw.Text(tr('Soluciones (para quien enseña)'), style: const pw.TextStyle(fontSize: 13)),
        pw.SizedBox(height: 8),
        for (final (i, e) in l.indexed) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: pw.Text('${i + 1}. ${e.solutionExplanation}', style: const pw.TextStyle(fontSize: 9))),
      ],
    ),
  );
  return doc.save();
}
