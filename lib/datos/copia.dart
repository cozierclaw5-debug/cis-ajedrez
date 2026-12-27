import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../ajedrez/notacion.dart';
import '../ajedrez/partida.dart';
import 'base.dart';
import 'repositorio.dart';
import '../idioma/idioma.dart';

class CopiaInvalida implements Exception {
  const CopiaInvalida(this._motivo, [this._datos = const []]);
  final String _motivo;
  final List<Object?> _datos;
  String get motivo => trf(_motivo, _datos);
  @override
  String toString() => motivo;
}

typedef ContenidoCopia = ({DateTime creada, List<Intento> intentos, List<Nota> notas, List<AvanceLectura> lectura, List<Marcador> marcadores, List<AnalisisGuardado> analisis, List<Preferencia> ajustes, List<Paso> pasos, List<Practica> practicas, List<PartidaGuardada> partidas});

const _formato = 'cis-copia';

/// La versión 2 añade los análisis y la 3, los ajustes, el Camino, la práctica y las partidas. Las anteriores se siguen leyendo.
const _version = 3;

/// Exporta los datos de la persona. El libro no se incluye: viene con la app.
Future<String> exportarCopia(Repositorio r) => r.db.transaction(() async {
  final db = r.db;
  final datos = {
    'intentos': [for (final x in await db.select(db.trainingAttempts).get()) x.toJson()],
    'notas': [for (final x in await db.select(db.notes).get()) x.toJson()],
    'lectura': [for (final x in await db.select(db.readingProgress).get()) x.toJson()],
    'marcadores': [for (final x in await db.select(db.bookmarks).get()) x.toJson()],
    'analisis': [for (final x in await db.select(db.savedAnalyses).get()) x.toJson()],
    'ajustes': [for (final x in await db.select(db.preferences).get()) x.toJson()],
    'pasos': [for (final x in await db.select(db.stepProgress).get()) x.toJson()],
    'practicas': [for (final x in await db.select(db.practiceLogs).get()) x.toJson()],
    'partidas': [for (final x in await db.select(db.games).get()) x.toJson()],
  };
  return const JsonEncoder.withIndent(' ').convert({
    'formato': _formato,
    'version': _version,
    'creada': r.ahora().toUtc().toIso8601String(),
    'sha256': _suma(datos),
    'datos': datos,
  });
});

String _suma(Object? datos) => sha256.convert(utf8.encode(jsonEncode(datos))).toString();

/// Lee y comprueba una copia completa sin cambiar nada.
Future<ContenidoCopia> leerCopia(Repositorio r, String texto) async {
  final Map<String, dynamic> raiz;
  try {
    raiz = jsonDecode(texto) as Map<String, dynamic>;
  } catch (_) {
    throw const CopiaInvalida('El archivo no es una copia de CIS o está dañado.');
  }
  if (raiz['formato'] != _formato) throw const CopiaInvalida('El archivo no es una copia de CIS.');
  final v = raiz['version'];
  if (v is! int || v < 1) throw const CopiaInvalida('La copia no indica una versión válida.');
  if (v > _version) throw const CopiaInvalida('La copia es de una versión más nueva de la app. Actualice CIS para restaurarla.');
  if (raiz['sha256'] != _suma(raiz['datos'])) throw const CopiaInvalida('La copia está dañada: no coincide la suma de comprobación.');

  final ContenidoCopia c;
  try {
    final d = raiz['datos'] as Map<String, dynamic>;
    List<T> lista<T>(String k, T Function(Map<String, dynamic>) f) =>
        [for (final x in d[k] as List) f(x as Map<String, dynamic>)];
    c = (
      creada: DateTime.parse(raiz['creada'] as String).toLocal(),
      intentos: lista('intentos', Intento.fromJson),
      notas: lista('notas', Nota.fromJson),
      lectura: lista('lectura', AvanceLectura.fromJson),
      marcadores: lista('marcadores', Marcador.fromJson),
      analisis: v < 2 ? const <AnalisisGuardado>[] : lista('analisis', AnalisisGuardado.fromJson),
      ajustes: v < 3 ? const <Preferencia>[] : lista('ajustes', Preferencia.fromJson),
      pasos: v < 3 ? const <Paso>[] : lista('pasos', Paso.fromJson),
      practicas: v < 3 ? const <Practica>[] : lista('practicas', Practica.fromJson),
      partidas: v < 3 ? const <PartidaGuardada>[] : lista('partidas', PartidaGuardada.fromJson),
    );
  } catch (_) {
    throw const CopiaInvalida('La copia contiene datos que la app no entiende.');
  }

  final db = r.db;
  final ejercicios = {for (final e in await db.select(db.exercises).get()) e.exerciseId: e};
  final ediciones = {for (final e in await db.select(db.bookEditions).get()) e.editionId: e.pages};
  bool pagina(String? e, int? p) => e == null ? p == null : ediciones.containsKey(e) && (p == null || p >= 1 && p <= ediciones[e]!);
  for (final i in c.intentos) {
    final e = ejercicios[i.exerciseId];
    if (e == null && !r.abierto(int.tryParse(i.exerciseId.substring(1, 2)) ?? 0)) throw const CopiaInvalida(bool.fromEnvironment('CIS_GRATIS') ? 'La copia tiene ejercicios de los volúmenes II a IV, que no están en la app gratis.' : 'La copia tiene ejercicios de los volúmenes II a IV. Active antes el Caballo de plata en Cuenta y plan.');
    if (e == null) throw CopiaInvalida('La copia menciona un ejercicio que no está en esta edición: {0}.', [i.exerciseId]);
    if (i.seconds < 0 || i.errors < 0 || i.hintsUsed < 0) throw const CopiaInvalida('La copia contiene un intento con valores imposibles.');
    if (i.moves.isEmpty) continue; // Hay ejercicios sin posición.
    var p = posicionDesdeFen(e.positionFen);
    for (final u in i.moves.split(' ').where((u) => u.isNotEmpty)) {
      final m = jugadasLegales(p).where((m) => m.uci == u).firstOrNull;
      if (m == null) throw CopiaInvalida('La copia contiene una jugada ilegal en {0}.', [i.exerciseId]);
      p = p.play(m);
    }
  }
  for (final a in c.analisis) {
    try {
      final p = Partida.desdeUci(a.startFen, a.moves);
      if (a.ply < 0 || a.ply > p.jugadas.length) throw const PartidaInvalida('');
    } catch (_) {
      throw const CopiaInvalida('La copia contiene un análisis con jugadas imposibles.');
    }
  }
  for (final g in c.partidas) {
    try {
      Partida.desdeUci(g.startFen, g.moves);
    } catch (_) {
      throw const CopiaInvalida('La copia contiene una partida con jugadas imposibles.');
    }
  }
  if (c.practicas.any((p) => p.seconds < 0) || c.pasos.any((p) => p.stars < 0 || p.stars > 3)) throw const CopiaInvalida('La copia contiene valores imposibles.');
  final notasBien = c.notas.every((n) => n.content.isNotEmpty && pagina(n.editionId, n.page) && (n.exerciseId == null || ejercicios.containsKey(n.exerciseId)));
  final librosBien = c.lectura.every((l) => pagina(l.editionId, l.lastPage) && pagina(l.editionId, l.furthestPage)) && c.marcadores.every((m) => pagina(m.editionId, m.page));
  if (!notasBien || !librosBien) throw const CopiaInvalida('La copia contiene referencias al libro que no existen.');
  return c;
}

/// Sustituye los datos actuales por los de la copia. Si algo falla, no cambia nada.
Future<void> restaurarCopia(Repositorio r, ContenidoCopia c) => r.db.transaction(() async {
  final db = r.db;
  for (final t in <TableInfo>[db.trainingAttempts, db.notes, db.readingProgress, db.bookmarks, db.savedAnalyses, db.preferences, db.stepProgress, db.practiceLogs, db.games]) {
    await db.delete(t).go();
  }
  await db.batch((b) {
    b.insertAll(db.trainingAttempts, c.intentos);
    b.insertAll(db.notes, c.notas);
    b.insertAll(db.readingProgress, c.lectura);
    b.insertAll(db.bookmarks, c.marcadores);
    b.insertAll(db.savedAnalyses, c.analisis);
    b.insertAll(db.preferences, c.ajustes);
    b.insertAll(db.stepProgress, c.pasos);
    b.insertAll(db.practiceLogs, c.practicas);
    b.insertAll(db.games, c.partidas);
  });
});
