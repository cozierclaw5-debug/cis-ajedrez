import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../ajedrez/motor.dart';
import '../ajedrez/partida.dart';
import '../ajedrez/sesion.dart';
import 'base.dart';

class Resumen {
  Resumen(List<Intento> intentos, this.totalEjercicios) : intentos = [...intentos]..sort((a, b) => a.finishedAt.compareTo(b.finishedAt)) {
    for (final i in this.intentos) {
      ultimo[i.exerciseId] = i;
      primero.putIfAbsent(i.exerciseId, () => i);
    }
  }

  final List<Intento> intentos;
  final int totalEjercicios;
  final ultimo = <String, Intento>{};
  final primero = <String, Intento>{};

  int cuantos(Estado e) =>
      e == Estado.pendiente ? totalEjercicios - ultimo.length : ultimo.values.where((i) => i.status == e).length;

  /// Porcentaje de ejercicios aprobados en el primer intento. Nulo si no hay intentos.
  int? get precision => primero.isEmpty
      ? null
      : (100 * primero.values.where((i) => i.status == Estado.aprobado).length / primero.length).round();

  Set<Modo> modosDel(DateTime dia) => {
    for (final i in intentos)
      if (_dia(i.finishedAt) == _dia(dia)) i.mode,
  };

  /// Días seguidos con práctica. Hoy no rompe la racha hasta que termina.
  int racha(DateTime hoy) {
    var d = _dia(hoy);
    if (modosDel(d).isEmpty) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (modosDel(d).isNotEmpty) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  /// Tiempo de práctica desde el lunes, por modo.
  Duration semana(DateTime hoy, Modo modo) {
    final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
    return Duration(
      seconds: intentos
          .where((i) => i.mode == modo && !i.finishedAt.isBefore(lunes))
          .fold(0, (s, i) => s + i.seconds),
    );
  }

  static DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// Capítulo cargado, con su edición y su índice.
class Capitulo {
  const Capitulo(this.edicion, this.secciones);
  final Edicion edicion;
  final List<Ubicacion> secciones;
  int get volumen => secciones.first.volume;
  int get numero => secciones.first.chapter;
  String get titulo => secciones.first.topic;

  /// «V1-C04», como empiezan los identificadores de sus ejercicios.
  String get clave => claveCapitulo(volumen, numero);
}

String claveCapitulo(int volumen, int capitulo) => 'V$volumen-C${'$capitulo'.padLeft(2, '0')}';

/// Capítulo que se supone cuando no se dice ninguno: el primero que tuvo la app.
const edicionPiloto = 'piloto-2026-12-22', _capituloPiloto = 'V2-C17';

class Repositorio {
  Repositorio(this.db, {DateTime Function()? reloj}) : ahora = reloj ?? DateTime.now;

  final Base db;
  final DateTime Function() ahora;
  final _azar = Random.secure();

  String _id() => List.generate(16, (_) => _azar.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  /// Explicación breve de cada sección, por su identificador. Sale del libro y no se guarda en la base.
  final breves = <String, String>{};

  /// Volúmenes que da el plan. Nulo: todos. Lo de los demás no se borra, solo deja de verse.
  Set<int>? abiertos;
  bool abierto(int volumen) => abiertos?.contains(volumen) ?? true;
  bool edicionAbierta(String id) => abierto(id == edicionPiloto ? 2 : int.parse(id[1]));

  /// Capítulo que se supone cuando no se ha leído ninguno.
  String get edicionInicial => abierto(2) ? edicionPiloto : 'v1-c01';

  /// Carga o actualiza un capítulo de cualquier volumen. No toca intentos, notas ni lectura.
  Future<void> cargarLibro(String json) async {
    final d = jsonDecode(json) as Map<String, dynamic>;
    final e = d['edition'] as Map<String, dynamic>;
    final edicion = e['edition_id'] as String;
    final paginas = e['pages'] as int;
    final secciones = (d['sections'] as List).cast<Map<String, dynamic>>();
    final ejercicios = (d['exercises'] as List).cast<Map<String, dynamic>>();
    final clave = RegExp(r'^V(\d+)-C(\d+)').firstMatch(ejercicios.first['exercise_id'] as String)!;
    final ubicaciones = [
      for (final (i, s) in secciones.indexed)
        BookLocationsCompanion.insert(
          locationId: '$edicion/${clave[0]}-${'${i + 1}'.padLeft(2, '0')}',
          editionId: edicion,
          volume: int.parse(clave[1]!),
          part: d['part'] as String,
          chapter: int.parse(clave[2]!),
          topic: s['topic'] as String,
          pageStart: s['page'] as int,
          pageEnd: i + 1 < secciones.length ? max(s['page'] as int, (secciones[i + 1]['page'] as int) - 1) : paginas,
        ),
    ];
    for (final (i, s) in secciones.indexed) {
      if (s['intro'] case final String t) breves[ubicaciones[i].locationId.value] = t;
    }
    // La versión cambia con el contenido del capítulo: si ya está en la base, no se vuelve a escribir.
    final antes = await (db.select(db.bookEditions)..where((t) => t.editionId.equals(edicion))).getSingleOrNull();
    if (antes?.publicationVersion == e['publication_version'] && antes?.checksum == e['checksum']) return;
    await db.batch((b) {
      b.insertAllOnConflictUpdate(db.bookEditions, [
        BookEditionsCompanion.insert(
          editionId: edicion,
          title: e['title'] as String,
          language: e['language'] as String,
          format: e['format'] as String,
          publicationVersion: e['publication_version'] as String,
          fileUri: e['file_uri'] as String,
          checksum: e['checksum'] as String,
          pages: paginas,
        ),
      ]);
      b.insertAllOnConflictUpdate(db.bookLocations, ubicaciones);
      b.insertAllOnConflictUpdate(db.exercises, [
        for (final x in ejercicios)
          ExercisesCompanion.insert(
            exerciseId: x['exercise_id'] as String,
            locationId: ubicaciones.lastWhere((u) => u.pageStart.value <= (x['page'] as int) && (x['page'] as int) <= u.pageEnd.value).locationId.value,
            number: x['number'] as int,
            title: '${x['block']}, ${x['label'] ?? 'ejercicio ${x['number']}'}',
            pattern: x['pattern'] as String? ?? x['block'] as String,
            mateIn: x['mate_in'] as int? ?? 0,
            page: x['page'] as int,
            // Vacíos si el ejercicio no tiene posición.
            sideToMove: x['side_to_move'] as String? ?? '',
            positionFen: x['position_fen'] as String? ?? '',
            positionDescription: x['position_description'] as String? ?? '',
            solutionData: (x['main_line_uci'] as List? ?? [?x['solution_first_move_uci']]).join(' '),
            solutionExplanation: (x['solution_text'] as String).trim(),
            verificationStatus: x['verification_status'] as String,
            sourceReference: x['source_reference'] as String,
            kind: Value(x['kind'] as String? ?? 'mate'),
            statement: Value(x['statement'] as String? ?? ''),
            data: Value(jsonEncode(x)),
          ),
      ]);
    });
  }

  // Libro
  Future<Edicion> edicion([String id = edicionPiloto]) => (db.select(db.bookEditions)..where((t) => t.editionId.equals(id))).getSingle();
  Future<List<Ubicacion>> secciones([String edicion = edicionPiloto]) =>
      (db.select(db.bookLocations)
            ..where((t) => t.editionId.equals(edicion))
            ..orderBy([(t) => OrderingTerm(expression: t.locationId)]))
          .get();

  /// Todos los capítulos cargados, en el orden de la obra.
  Future<List<Capitulo>> capitulos() async {
    final u = await (db.select(db.bookLocations)..orderBy([(t) => OrderingTerm(expression: t.volume), (t) => OrderingTerm(expression: t.chapter), (t) => OrderingTerm(expression: t.locationId)])).get();
    return [
      for (final id in {for (final x in u) if (abierto(x.volume)) x.editionId}) Capitulo(await edicion(id), [for (final x in u) if (x.editionId == id) x]),
    ];
  }

  /// Hasta dónde se ha leído cada capítulo; primero, el último abierto.
  Stream<List<AvanceLectura>> lecturas() => (db.select(db.readingProgress)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();

  /// Lectura de una edición o, sin decir cuál, la última de los volúmenes abiertos.
  Future<AvanceLectura?> lecturaActual([String? edicion]) async {
    final l =
        await (db.select(db.readingProgress)
              ..where((t) => edicion == null ? const Constant(true) : t.editionId.equals(edicion))
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    return l.where((x) => edicionAbierta(x.editionId)).firstOrNull;
  }

  Stream<List<Marcador>> marcadores() =>
      (db.select(db.bookmarks)..orderBy([(t) => OrderingTerm(expression: t.editionId), (t) => OrderingTerm(expression: t.page)])).watch();

  Future<void> guardarPagina(String edicion, int pagina) async {
    final antes = await lecturaActual(edicion);
    await db.into(db.readingProgress).insertOnConflictUpdate(
      ReadingProgressCompanion.insert(
        editionId: edicion,
        lastPage: pagina,
        furthestPage: max(pagina, antes?.furthestPage ?? 0),
        updatedAt: ahora(),
      ),
    );
  }

  Future<void> alternarMarcador(String edicion, int pagina) async {
    final n = await (db.delete(db.bookmarks)..where((t) => t.editionId.equals(edicion) & t.page.equals(pagina))).go();
    if (n == 0) {
      await db.into(db.bookmarks).insert(BookmarksCompanion.insert(editionId: edicion, page: pagina, createdAt: ahora()));
    }
  }

  // Ejercicios
  /// Todos, en el orden de la obra: volumen, capítulo y número.
  Stream<List<Ejercicio>> ejercicios() => _porOrden().watch();
  Future<List<Ejercicio>> todosLosEjercicios() => _porOrden().get();
  SimpleSelectStatement<$ExercisesTable, Ejercicio> _porOrden() => db.select(db.exercises)
    ..where((t) => switch (abiertos) {
      null => const Constant(true),
      final v => t.exerciseId.substr(2, 1).isIn([for (final x in v) '$x']),
    })
    ..orderBy([(t) => OrderingTerm(expression: t.exerciseId)]);
  Future<Ejercicio?> ejercicio(String id) => (_porOrden()..where((t) => t.exerciseId.equals(id))).getSingleOrNull();
  Stream<List<Intento>> intentos() => db.select(db.trainingAttempts).watch();

  /// Acepta «V1-C04-T02-E0013», «37», «volumen 1, capítulo 4, ejercicio 13» o «P3».
  /// Si no se dice el capítulo, busca en [capitulo] («V1-C04») o, sin él, en el capítulo 17.
  Future<Ejercicio?> buscarEjercicio(String texto, {String? capitulo}) async {
    var t = texto.trim();
    final exacto = await ejercicio(t.toUpperCase());
    // Un identificador completo que no existe no se cambia por otro.
    if (exacto != null || RegExp(r'^v\d+-c\d+-', caseSensitive: false).hasMatch(t)) return exacto;
    int? quitar(String patron) {
      final m = RegExp('$patron(?:ulo|umen)?\\.?\\s*(\\d+)', caseSensitive: false).firstMatch(t);
      if (m != null) t = t.replaceRange(m.start, m.end, '');
      return m == null ? null : int.parse(m[1]!);
    }

    final vol = quitar('vol'), cap = quitar(r'cap[ií]?t?');
    final p = RegExp(r'^p\s*(\d+)$', caseSensitive: false).firstMatch(t.trim());
    final n = RegExp(r'(\d+)\D*$').firstMatch(t);
    if (n == null) return null;
    final todos = {for (final c in await capitulos()) c.clave: (c.volumen, c.numero)};
    final claves = vol == null && cap == null
        ? [p != null ? _capituloPiloto : capitulo ?? _capituloPiloto]
        : [for (final MapEntry(:key, value: (v, c)) in todos.entries) if ((vol ?? v) == v && (cap ?? c) == c) key];
    // Un número suelto puede estar en varios capítulos: no se adivina.
    if (claves.length != 1) return null;
    final numero = int.parse(n[1]!) + (p == null ? 0 : 95);
    return (_porOrden()..where((e) => e.exerciseId.like('${claves.single}-%') & e.number.equals(numero))).getSingleOrNull();
  }

  Future<void> guardarIntento({
    required String ejercicio,
    required Modo modo,
    required Sesion sesion,
    required DateTime inicio,
    required Duration tiempo,
  }) => db.into(db.trainingAttempts).insert(
    TrainingAttemptsCompanion.insert(
      attemptId: _id(),
      exerciseId: ejercicio,
      startedAt: inicio,
      finishedAt: ahora(),
      seconds: tiempo.inSeconds,
      mode: modo,
      status: sesion.estado,
      moves: sesion.jugadas.map((m) => m.uci).join(' '),
      hintsUsed: sesion.ayudas,
      errors: sesion.errores,
      selfAssessed: false,
    ),
  );

  /// Intento de un ejercicio que se responde sin mover hasta el mate.
  Future<void> guardarRespuesta({required String ejercicio, required Estado estado, required bool autocalificado, required DateTime inicio, required Duration tiempo}) => db.into(db.trainingAttempts).insert(
    TrainingAttemptsCompanion.insert(
      attemptId: _id(),
      exerciseId: ejercicio,
      startedAt: inicio,
      finishedAt: ahora(),
      seconds: tiempo.inSeconds,
      mode: Modo.digital,
      status: estado,
      moves: '',
      hintsUsed: 0,
      errors: estado == Estado.aprobado ? 0 : 1,
      selfAssessed: autocalificado,
    ),
  );

  // Notas
  Stream<List<Nota>> notas() =>
      (db.select(db.notes)..orderBy([(t) => OrderingTerm.desc(t.updatedAt), (t) => OrderingTerm.desc(t.noteId)])).watch();

  Future<void> crearNota(String contenido, {String? edicion, int? pagina, String? ejercicio}) {
    if (contenido.trim().isEmpty) throw ArgumentError('La nota está vacía');
    final t = ahora();
    return db.into(db.notes).insert(
      NotesCompanion.insert(
        noteId: _id(),
        content: contenido.trim(),
        createdAt: t,
        updatedAt: t,
        editionId: Value(edicion),
        page: Value(pagina),
        exerciseId: Value(ejercicio),
      ),
    );
  }

  Future<void> editarNota(String id, String contenido) {
    if (contenido.trim().isEmpty) throw ArgumentError('La nota está vacía');
    return (db.update(db.notes)..where((t) => t.noteId.equals(id))).write(
      NotesCompanion(content: Value(contenido.trim()), updatedAt: Value(ahora())),
    );
  }

  Future<void> borrarNota(String id) => (db.delete(db.notes)..where((t) => t.noteId.equals(id))).go();

  // Práctica, Camino y partidas
  Stream<List<Practica>> practicas() => db.select(db.practiceLogs).watch();
  Future<void> guardarPractica(String tipo, {required DateTime inicio, required Duration tiempo, String detalle = ''}) => db
      .into(db.practiceLogs)
      .insert(PracticeLogsCompanion.insert(practiceId: _id(), kind: tipo, startedAt: inicio, finishedAt: ahora(), seconds: tiempo.inSeconds, detail: detalle));

  Stream<List<Paso>> pasos() => db.select(db.stepProgress).watch();

  /// Guarda una parada superada. Repetirla solo cambia las estrellas si mejoran.
  Future<void> superarPaso(String id, int estrellas) async {
    final antes = await (db.select(db.stepProgress)..where((t) => t.stepId.equals(id))).getSingleOrNull();
    if (antes != null && antes.stars >= estrellas) return;
    await db.into(db.stepProgress).insertOnConflictUpdate(StepProgressCompanion.insert(stepId: id, completedAt: antes?.completedAt ?? ahora(), stars: estrellas));
  }

  Stream<List<PartidaGuardada>> partidas({String? origen}) =>
      (db.select(db.games)
            ..where((t) => origen == null ? const Constant(true) : t.source.equals(origen))
            ..orderBy([(t) => OrderingTerm.desc(t.playedAt)]))
          .watch();

  /// Guarda una partida. Con el mismo [id] la sustituye.
  Future<String> guardarPartida({String? id, required String origen, required String blancas, required String negras, required String resultado, DateTime? jugada, required Partida partida, String detalle = '{}'}) async {
    final clave = id ?? _id();
    await db.into(db.games).insertOnConflictUpdate(
      GamesCompanion.insert(gameId: clave, source: origen, white: blancas, black: negras, result: resultado, playedAt: jugada ?? ahora(), startFen: partida.inicial.fen, moves: partida.uci.join(' '), detail: Value(detalle)),
    );
    return clave;
  }

  // Análisis
  Stream<List<AnalisisGuardado>> analisis() =>
      (db.select(db.savedAnalyses)..orderBy([(t) => OrderingTerm.desc(t.createdAt), (t) => OrderingTerm.desc(t.analysisId)])).watch();

  Future<void> guardarAnalisis(String titulo, Partida p, {String? motor, Informe? informe}) {
    final linea = informe?.lineas.firstOrNull;
    return db.into(db.savedAnalyses).insert(
      SavedAnalysesCompanion.insert(
        analysisId: _id(),
        title: titulo.trim().isEmpty ? 'Análisis sin título' : titulo.trim(),
        createdAt: ahora(),
        startFen: p.inicial.fen,
        moves: p.uci.join(' '),
        ply: p.indice,
        engine: Value(linea == null ? null : motor),
        scoreCp: Value(linea?.valor.cp),
        scoreMate: Value(linea?.valor.mate),
        depth: Value(linea == null ? null : informe!.profundidad),
      ),
    );
  }

  Future<void> borrarAnalisis(String id) => (db.delete(db.savedAnalyses)..where((t) => t.analysisId.equals(id))).go();
}
