import 'package:barcode/barcode.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import '../app.dart';
import '../idioma/idioma.dart';
import '../ui/comunes.dart';
import 'armazon.dart';
import 'ejercicio.dart';
import 'libro.dart';

/// Lo que se imprime en papel y se abre en la app: un ejercicio, una página del libro o una posición.
sealed class Destino {
  const Destino();

  /// Lee «cis://e/V1-C04-T02-E0013», «cis://l/v1-c04/12» o «cis://p/…». Nulo si no es de CIS: el código lo puede haber hecho cualquiera.
  static Destino? leer(String s) {
    if (s.length > 300) return null;
    if (RegExp(r'^cis://e/(V\d-C\d{2}-T\d{2}-E\d{4})$').firstMatch(s) case final m?) return DestinoEjercicio(m[1]!);
    if (RegExp(r'^cis://l/([a-z0-9-]{1,30})/(\d{1,3})$').firstMatch(s) case final m?) return DestinoPagina(m[1]!, int.parse(m[2]!));
    if (RegExp(r'^cis://p/([1-8pnbrqkPNBRQK-]{15,90})_([wb])_([KQkq-]{1,4})_([a-h][36]|-)$').firstMatch(s) case final m?) {
      try {
        return DestinoPosicion(posicionDesdeFen('${m[1]!.replaceAll('-', '/')} ${m[2]} ${m[3]} ${m[4]} 0 1'));
      } on Exception {
        return null;
      }
    }
    return null;
  }
}

class DestinoEjercicio extends Destino {
  const DestinoEjercicio(this.id);
  final String id;
}

class DestinoPagina extends Destino {
  const DestinoPagina(this.edicion, this.pagina);
  final String edicion;
  final int pagina;
}

class DestinoPosicion extends Destino {
  const DestinoPosicion(this.posicion);
  final Position posicion;
}

String enlaceEjercicio(String id) => 'cis://e/$id';
String enlacePosicion(Position p) {
  final f = p.fen.split(' ');
  return 'cis://p/${f[0].replaceAll('/', '-')}_${f[1]}_${f[2]}_${f[3]}';
}

/// Con servidor, el código lleva a una página que abre la app, o dice qué es CIS a quien no la tiene.
String paraImprimir(String enlace, String servidor) => servidor.isEmpty ? enlace : '$servidor/abrir/${enlace.substring(6)}';

/// Código QR para un PDF.
pw.Widget qrPdf(String enlace, String servidor, {double lado = 52}) =>
    pw.BarcodeWidget(barcode: Barcode.qrCode(errorCorrectLevel: BarcodeQRCorrectionLevel.low), data: paraImprimir(enlace, servidor), width: lado, height: lado);

/// Recibe los códigos que abre la cámara del teléfono.
class Enlaces {
  Enlaces(this._abrir);
  static const canal = MethodChannel('cis/enlaces');
  final void Function(Destino?) _abrir;

  /// Solo en Android. Primero, el que abrió la app.
  Future<void> empezar() async {
    canal.setMethodCallHandler((c) async => c.method == 'abrir' ? _abrir(Destino.leer(c.arguments as String)) : null);
    if (await canal.invokeMethod<String>('pendiente') case final s?) _abrir(Destino.leer(s));
  }

  void cerrar() => canal.setMethodCallHandler(null);
}

Future<void> abrirDestino(BuildContext context, Destino? d) async {
  switch (d) {
    case null:
      avisar(context, tr('Ese código no es de CIS.'));
    case DestinoEjercicio(:final id):
      final e = await Ambito.de(context).ejercicio(id);
      if (!context.mounted) return;
      e == null ? avisar(context, tr('Ese ejercicio es de un volumen que no tiene abierto en este dispositivo.')) : await abrirEjercicio(context, e);
    case DestinoPagina(:final edicion, :final pagina):
      final hay = (await Ambito.de(context).capitulos()).where((c) => c.edicion.editionId == edicion).firstOrNull;
      if (!context.mounted) return;
      if (hay == null || pagina < 1 || pagina > hay.edicion.pages) return avisar(context, tr('Esa página es de un volumen que no tiene abierto en este dispositivo.'));
      await abrirLector(context, edicion: edicion, pagina: pagina);
    case DestinoPosicion(:final posicion):
      Ambito.motor(context).abrir(Partida(inicial: posicion, titulo: tr('Del papel')));
      Armazon.ir(context, Seccion.analizar);
  }
}
