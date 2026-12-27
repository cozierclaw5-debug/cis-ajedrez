import 'dart:ui' as ui;

import 'package:barcode/barcode.dart';
import 'package:dartchess/dartchess.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../idioma/idioma.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../datos/base.dart';
import '../entreno/derrotas.dart';
import '../ui/comunes.dart';
import '../ui/tablero.dart';

/// «¿La ves tú?»: una imagen con un momento de una partida terminada, para retar a alguien.
/// No lleva el nombre del rival ni el de la persona.
class PantallaReto extends StatefulWidget {
  const PantallaReto({super.key});
  @override
  State<PantallaReto> createState() => _PantallaRetoState();
}

class _PantallaRetoState extends State<PantallaReto> {
  late final _prefs = Ambito.prefs(context);
  late final _partidas = Ambito.de(context).partidas().first.then((l) => l.where((g) => g.moves.trim().isNotEmpty && g.result != '*').take(20).toList());

  /// Enlace de descarga. Vacío hasta que exista uno: no se inventa.
  late final _enlace = TextEditingController(text: _prefs.leer('reto.enlace') ?? '');
  final _imagen = GlobalKey();
  var _partida = 0;
  int? _jugada;

  @override
  void dispose() {
    _enlace.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    try {
      final r = await (_imagen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
      final datos = await r.toByteData(format: ui.ImageByteFormat.png);
      r.dispose();
      final ruta = await FilePicker.saveFile(fileName: 'la-ves-tu.png', bytes: datos!.buffer.asUint8List(), mimeType: 'image/png');
      if (ruta != null && mounted) avisar(context, tr('Imagen guardada. Ya puede enviarla por WhatsApp.'));
    } catch (e) {
      if (mounted) avisar(context, trf('No se pudo guardar la imagen. ({0})', [e]));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('¿La ves tú?'))),
    body: FutureBuilder(
      future: _partidas,
      builder: (context, c) {
        if (!c.hasData) return const Center(child: CircularProgressIndicator());
        final l = c.data!;
        if (l.isEmpty) return Pagina(hijos: [Text(tr('Cuando termine una partida, podrá retar a alguien con uno de sus momentos.'))]);
        final g = l[_partida];
        final p = Partida.desdeUci(g.startFen, g.moves);
        final n = (_jugada ?? p.jugadas.length ~/ 2).clamp(0, p.jugadas.length);
        final pos = p.posiciones[n];
        final lado = ladoDe(g);
        final enlace = _enlace.text.trim();
        return Pagina(
          ancho: 620,
          hijos: [
            DropdownButtonFormField(
              initialValue: _partida,
              isExpanded: true,
              decoration: InputDecoration(labelText: tr('Partida terminada')),
              items: [for (final (i, x) in l.indexed) DropdownMenuItem(value: i, child: Text(_nombre(x, i), overflow: TextOverflow.ellipsis))],
              onChanged: (i) => setState(() {
                _partida = i!;
                _jugada = null;
              }),
            ),
            const SizedBox(height: 12),
            Text(trf('Elija el momento: jugada {0}.', [n ~/ 2 + 1])),
            Slider(value: n.toDouble(), max: p.jugadas.length.toDouble(), divisions: p.jugadas.length, label: '${n ~/ 2 + 1}', onChanged: (v) => setState(() => _jugada = v.round())),
            Center(child: RepaintBoundary(key: _imagen, child: _Tarjeta(pos, lado, n == 0 ? null : p.jugadas[n - 1], enlace))),
            const SizedBox(height: 12),
            TextField(
              controller: _enlace,
              autocorrect: false,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: tr('Enlace de descarga (opcional)'), helperText: tr('Con un enlace, la imagen lleva su código QR.'), helperMaxLines: 2),
              onChanged: (v) {
                _prefs.poner('reto.enlace', v.trim().isEmpty ? null : v.trim());
                setState(() {});
              },
            ),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: _guardar, icon: const Icon(Icons.save_alt), label: Text(tr('Guardar la imagen'))),
          ],
        );
      },
    ),
  );

  String _nombre(PartidaGuardada g, int i) => '${i + 1}. ${fecha(g.playedAt)}, ${g.source == 'nieve' ? tr('con Nieve') : 'Chess.com'}';
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.posicion, this.lado, this.ultima, this.enlace);
  final Position posicion;
  final Side? lado;
  final NormalMove? ultima;
  final String enlace;

  @override
  Widget build(BuildContext context) => Container(
    width: 320,
    padding: const EdgeInsets.all(14),
    color: const Color(0xfff6ecd9),
    child: DefaultTextStyle(
      style: const TextStyle(color: Color(0xff33261d), fontSize: 15),
      textAlign: TextAlign.center,
      child: MediaQuery.withNoTextScaling(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('¿La ves tú?'), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            Text(trf('Juegan {0}. ¿Qué haría usted?', [tr(posicion.turn == Side.white ? 'blancas' : 'negras')])),
            const SizedBox(height: 8),
            SizedBox(width: 292, child: IgnorePointer(child: Tablero(posicion: posicion, ultima: ultima))),
            const SizedBox(height: 8),
            if (enlace.isNotEmpty) ...[SizedBox(width: 96, height: 96, child: CustomPaint(painter: _Qr(enlace))), const SizedBox(height: 4)],
            Text(tr('CIS: ajedrez con Nieve'), style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    ),
  );
}

class _Qr extends CustomPainter {
  _Qr(this.texto);
  final String texto;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final tinta = Paint()..color = Colors.black;
    try {
      // Margen blanco alrededor para que la cámara lo lea.
      for (final e in Barcode.qrCode().make(texto, width: size.width - 12, height: size.height - 12)) {
        if (e is BarcodeBar && e.black) canvas.drawRect(Rect.fromLTWH(6 + e.left, 6 + e.top, e.width, e.height), tinta);
      }
    } catch (_) {
      // Un texto demasiado largo no cabe en un QR.
    }
  }

  @override
  bool shouldRepaint(_Qr o) => o.texto != texto;
}
