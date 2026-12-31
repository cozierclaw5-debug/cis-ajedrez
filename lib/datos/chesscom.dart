import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../ajedrez/partida.dart';
import 'base.dart';
import '../cuenta/tienda.dart';
import 'repositorio.dart';
import '../idioma/idioma.dart';

/// Lectura de los datos públicos de chess.com. Solo pide; nunca envía nada de la persona salvo su usuario en la dirección.
/// CIS no está afiliada a Chess.com.

/// Qué falló, dicho para la persona.
class ErrorChesscom implements Exception {
  const ErrorChesscom(this._motivo, [this._datos = const []]);
  final String _motivo;
  final List<Object?> _datos;
  String get motivo => trf(_motivo, _datos);
  @override
  String toString() => motivo;
}

/// Las pruebas la cambian por un servidor local.
var servidorChesscom = Uri.parse('https://api.chess.com/pub');
var esperaChesscom = const Duration(seconds: 30);

/// Meses que se traen la primera vez y como máximo en cada actualización.
const mesesChesscom = 3;
String get avisoChesscom => tr('CIS lee solo su información pública, que puede tardar entre 12 y 24 horas en ponerse al día. CIS no está afiliada a Chess.com.');

const _origen = 'chesscom', _claveCache = 'chesscom.cache';

/// Chess.com pide que se sepa quién llama. La versión de venta da su página, donde está el correo de contacto.
const _servidor = String.fromEnvironment('CIS_SERVIDOR');
const _agente = _servidor != '' ? 'CIS-Ajedrez (+$_servidor)' : bool.fromEnvironment('CIS_CLIENTES') ? 'CIS-Ajedrez (+$codigoClientes)' : 'CIS-Ajedrez';

/// Una petición detrás de otra, como pide la documentación de la API.
Future<void> _cola = Future.value();
Future<T> _enSerie<T>(Future<T> Function() f) {
  final r = _cola.then((_) => f());
  _cola = r.then<void>((_) {}, onError: (_) {});
  return r;
}

String _limpio(String usuario) {
  final u = usuario.trim().toLowerCase();
  if (!RegExp(r'^[a-z0-9_-]{2,50}$').hasMatch(u)) throw const ErrorChesscom('Escriba solo su nombre de usuario: letras, números, guion o guion bajo.');
  return u;
}

/// Contenido y etiqueta de una dirección. El texto es nulo si no cambió desde [etag].
Future<({String? texto, String? etag})> _pedir(String camino, {String? etag}) async {
  final c = HttpClient()
    ..connectionTimeout = esperaChesscom
    ..userAgent = _agente;
  try {
    return await () async {
      final p = await c.getUrl(Uri.parse('$servidorChesscom$camino'));
      p.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (etag != null) p.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
      final r = await p.close();
      if (r.statusCode == HttpStatus.notModified) {
        await r.drain<void>();
        return (texto: null, etag: etag);
      }
      if (r.statusCode != HttpStatus.ok) {
        await r.drain<void>();
        if (![404, 410, 429].contains(r.statusCode) && r.statusCode < 500) throw ErrorChesscom('Chess.com no aceptó la petición (código {0}).', [r.statusCode]);
        throw ErrorChesscom(switch (r.statusCode) {
          404 || 410 => 'Chess.com no encuentra ese usuario. Revise cómo está escrito.',
          429 => 'Chess.com pide esperar un poco. Vuelva a intentarlo en unos minutos.',
          _ => 'Chess.com no responde bien ahora. Vuelva a intentarlo más tarde.',
        });
      }
      return (texto: await r.transform(utf8.decoder).join(), etag: r.headers.value(HttpHeaders.etagHeader));
    }().timeout(esperaChesscom);
  } on TimeoutException {
    throw const ErrorChesscom('Chess.com tardó demasiado en responder. Vuelva a intentarlo.');
  } on HandshakeException {
    throw const ErrorChesscom('No se pudo abrir una conexión segura con Chess.com.');
  } on IOException {
    // HttpClient también avisa así cuando vence el plazo de conexión o se corta a mitad.
    throw const ErrorChesscom('No hay conexión con Chess.com. Compruebe su Internet. Las partidas ya guardadas siguen aquí.');
  } on FormatException {
    throw const ErrorChesscom('Chess.com envió una respuesta que CIS no entiende.');
  } finally {
    c.close(force: true);
  }
}

Map<String, dynamic> _objeto(String texto) {
  try {
    return jsonDecode(texto) as Map<String, dynamic>;
  } catch (_) {
    throw const ErrorChesscom('Chess.com envió una respuesta que CIS no entiende.');
  }
}

/// Trae las partidas nuevas de los últimos [mesesChesscom] meses con partidas. Devuelve cuántas se añadieron.
/// Lanza [ErrorChesscom] con un mensaje para la persona. Lo ya guardado se conserva siempre.
/// Con [tope] trae como mucho esas, empezando por las más recientes.
Future<int> actualizar(Repositorio repo, String usuario, {int? tope}) => _enSerie(() async {
  final u = _limpio(usuario);
  final db = repo.db;
  final guardada = await (db.select(db.preferences)..where((t) => t.key.equals(_claveCache))).getSingleOrNull();
  var meses = <String, dynamic>{};
  try {
    final d = jsonDecode(guardada?.value ?? '{}') as Map<String, dynamic>;
    // La versión 2 guarda el tiempo de cada jugada: lo anterior se vuelve a pedir una vez.
    if (d['usuario'] == u && d['v'] == 2) meses = d['meses'] as Map<String, dynamic>;
  } catch (_) {
    // Sin caché legible se pide todo otra vez.
  }

  final archivo = _objeto((await _pedir('/player/$u/games/archives')).texto!)['archives'];
  if (archivo is! List) throw const ErrorChesscom('Chess.com envió una respuesta que CIS no entiende.');
  // Solo se toma el mes: la dirección la arma CIS, sin seguir enlaces ajenos.
  final disponibles = [
    for (final a in archivo) ?RegExp(r'/games/(\d{4}/\d{2})$').firstMatch('$a')?[1],
  ]..sort();

  var nuevas = 0;
  final ultimos = disponibles.reversed.take(mesesChesscom).toList();
  for (final mes in tope == null ? ultimos.reversed : ultimos) {
    if (tope != null && nuevas >= tope) break;
    final antes = meses[mes] as String?;
    final (:texto, :etag) = await _pedir('/player/$u/games/$mes', etag: antes);
    if (texto == null) continue;
    final antiguas = await (db.select(db.games)..where((t) => t.source.equals(_origen))).get();
    final ya = {for (final g in antiguas) if (g.detail.contains('"tiempos"')) g.gameId};
    final conocidas = {for (final g in antiguas) g.gameId};
    List<PartidaGuardada> l;
    try {
      l = await _leerAparte(texto, u, ya);
    } on FormatException {
      throw const ErrorChesscom('Chess.com envió una respuesta que CIS no entiende.');
    }
    var enteras = true;
    if (tope != null) {
      final otras = l.where((g) => !conocidas.contains(g.gameId)).toList()..sort((a, b) => b.playedAt.compareTo(a.playedAt));
      final caben = otras.take(tope - nuevas).map((g) => g.gameId).toSet();
      enteras = caben.length == otras.length;
      l = [for (final g in l) if (conocidas.contains(g.gameId) || caben.contains(g.gameId)) g];
    }
    // La etiqueta se guarda junto con las partidas: si algo falla, el mes se vuelve a pedir.
    // Si no cupieron todas, el mes también se pedirá otra vez.
    enteras && etag != null ? meses[mes] = etag : meses.remove(mes);
    await db.transaction(() async {
      await db.batch((b) => b.insertAllOnConflictUpdate(db.games, l));
      await db.into(db.preferences).insertOnConflictUpdate(PreferencesCompanion.insert(key: _claveCache, value: jsonEncode({'usuario': u, 'v': 2, 'meses': meses})));
    });
    nuevas += l.where((g) => !conocidas.contains(g.gameId)).length;
  }
  return nuevas;
});

/// Fuera del hilo de la pantalla: un mes puede traer cientos de partidas.
Future<List<PartidaGuardada>> _leerAparte(String json, String usuario, Set<String> saltar) => Isolate.run(() => leerMes(json, usuario, saltar: saltar));

/// Partidas de ajedrez normal de un mes. Se saltan las variantes, las que ya están y las que no se pueden leer.
List<PartidaGuardada> leerMes(String json, String usuario, {Set<String> saltar = const {}}) {
  final d = jsonDecode(json);
  if (d is! Map || d['games'] is! List) throw const FormatException();
  final r = <PartidaGuardada>[];
  for (final g in d['games'] as List) {
    try {
      if (g['rules'] != 'chess' || saltar.contains(g['url'])) continue;
      final b = g['white'] as Map, n = g['black'] as Map;
      final p = leerPartida(g['pgn'] as String).partida;
      r.add(
        PartidaGuardada(
          gameId: g['url'] as String,
          source: _origen,
          white: b['username'] as String,
          black: n['username'] as String,
          result: b['result'] == 'win' ? '1-0' : n['result'] == 'win' ? '0-1' : '1/2-1/2',
          playedAt: DateTime.fromMillisecondsSinceEpoch((g['end_time'] as int) * 1000),
          startFen: p.inicial.fen,
          moves: p.uci.join(' '),
          detail: jsonEncode({'usuario': usuario, 'clase': g['time_class'], 'control': g['time_control'], 'blancas': b['rating'], 'negras': n['rating'], 'tiempos': p.tiempos}),
        ),
      );
    } catch (_) {
      // Una partida que no se entiende no debe impedir traer las demás.
    }
  }
  return r;
}

/// La partida de chess.com más reciente que ya está guardada.
Future<PartidaGuardada?> ultima(Repositorio repo) =>
    (repo.db.select(repo.db.games)
          ..where((t) => t.source.equals(_origen))
          ..orderBy([(t) => OrderingTerm.desc(t.playedAt)])
          ..limit(1))
        .getSingleOrNull();

/// Puntuación actual en cada ritmo que la persona haya jugado: «rapida», «blitz», «bala» y «diaria».
Future<Map<String, int>> valoraciones(String usuario) => _enSerie(() async {
  final d = _objeto((await _pedir('/player/${_limpio(usuario)}/stats')).texto!);
  return {
    for (final (clave, suya) in const [('rapida', 'chess_rapid'), ('blitz', 'chess_blitz'), ('bala', 'chess_bullet'), ('diaria', 'chess_daily')])
      if (d[suya] case {'last': {'rating': final int r}}) clave: r,
  };
});

/// Olvida la cuenta. Con [borrar] quita también las partidas traídas.
Future<void> desconectar(Repositorio repo, {required bool borrar}) => _enSerie(() async {
  final db = repo.db;
  await db.transaction(() async {
    await (db.delete(db.preferences)..where((t) => t.key.equals(_claveCache))).go();
    if (borrar) await (db.delete(db.games)..where((t) => t.source.equals(_origen))).go();
  });
});
