import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../idioma/idioma.dart';

/// Lectura de las partidas públicas de Lichess, sin cuenta ni contraseña. Solo pide; nunca envía nada de la persona
/// salvo el nombre de usuario en la dirección. CIS no está afiliada a Lichess.
var servidorLichess = Uri.parse('https://lichess.org');

class ErrorLichess implements Exception {
  const ErrorLichess(this._motivo, [this._datos = const []]);
  final String _motivo;
  final List<Object?> _datos;
  String get motivo => trf(_motivo, _datos);
  @override
  String toString() => motivo;
}

/// El PGN de las últimas [cuantas] partidas de [usuario].
Future<String> partidasLichess(String usuario, {int cuantas = 20}) async {
  final u = usuario.trim();
  if (!RegExp(r'^[A-Za-z0-9_-]{2,30}$').hasMatch(u)) throw const ErrorLichess('Escriba solo su nombre de usuario: letras, números, guion o guion bajo.');
  final c = HttpClient()
    ..connectionTimeout = const Duration(seconds: 30)
    ..userAgent = 'CIS-Ajedrez';
  try {
    return await () async {
      final p = await c.getUrl(Uri.parse('$servidorLichess/api/games/user/$u?max=$cuantas'));
      p.headers.set(HttpHeaders.acceptHeader, 'application/x-chess-pgn');
      final r = await p.close();
      if (r.statusCode != HttpStatus.ok) {
        await r.drain<void>();
        if (r.statusCode != 404 && r.statusCode != 429) throw ErrorLichess('Lichess no aceptó la petición (código {0}).', [r.statusCode]);
        throw ErrorLichess(switch (r.statusCode) {
          404 => 'Lichess no encuentra ese usuario. Revise cómo está escrito.',
          _ => 'Lichess pide esperar un minuto. Vuelva a intentarlo después.',
        });
      }
      final t = await r.transform(utf8.decoder).join();
      if (t.trim().isEmpty) throw const ErrorLichess('Ese usuario no tiene partidas públicas.');
      return t;
    }().timeout(const Duration(seconds: 40));
  } on TimeoutException {
    throw const ErrorLichess('Lichess tardó demasiado en responder.');
  } on IOException {
    throw const ErrorLichess('No hay conexión con Lichess. Compruebe su Internet.');
  } on FormatException {
    throw const ErrorLichess('Lichess envió una respuesta que CIS no entiende.');
  } finally {
    c.close(force: true);
  }
}
