import 'package:drift/drift.dart';

import '../ajedrez/sesion.dart';

part 'base.g.dart';

@DataClassName('Edicion')
class BookEditions extends Table {
  TextColumn get editionId => text()();
  TextColumn get title => text()();
  TextColumn get language => text()();
  TextColumn get format => text()();
  TextColumn get publicationVersion => text()();
  TextColumn get fileUri => text()();
  TextColumn get checksum => text()();
  IntColumn get pages => integer()();
  @override
  Set<Column> get primaryKey => {editionId};
}

@DataClassName('Ubicacion')
class BookLocations extends Table {
  TextColumn get locationId => text()();
  TextColumn get editionId => text().references(BookEditions, #editionId)();
  IntColumn get volume => integer()();
  TextColumn get part => text()();
  IntColumn get chapter => integer()();
  TextColumn get topic => text()();
  IntColumn get pageStart => integer()();
  IntColumn get pageEnd => integer()();
  @override
  Set<Column> get primaryKey => {locationId};
}

@DataClassName('Ejercicio')
class Exercises extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get locationId => text().references(BookLocations, #locationId)();
  IntColumn get number => integer()();
  TextColumn get title => text()();
  TextColumn get pattern => text()();
  /// 0 si no es un ejercicio de mate.
  IntColumn get mateIn => integer()();
  IntColumn get page => integer()();
  TextColumn get sideToMove => text()();
  TextColumn get positionFen => text()();
  TextColumn get positionDescription => text()();

  /// Línea principal en UCI, separada por espacios.
  TextColumn get solutionData => text()();
  TextColumn get solutionExplanation => text()();
  TextColumn get verificationStatus => text()();
  TextColumn get sourceReference => text()();

  /// Tipo de ejercicio: «mate» o uno de los demás del libro.
  TextColumn get kind => text().withDefault(const Constant('mate'))();
  TextColumn get statement => text().withDefault(const Constant(''))();

  /// Ejercicio original completo en JSON, con la respuesta y los datos propios de cada tipo.
  TextColumn get data => text().withDefault(const Constant('{}'))();
  @override
  Set<Column> get primaryKey => {exerciseId};
}

@DataClassName('Intento')
class TrainingAttempts extends Table {
  TextColumn get attemptId => text()();
  TextColumn get exerciseId => text().references(Exercises, #exerciseId)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();

  /// Tiempo activo, sin contar las pausas.
  IntColumn get seconds => integer()();
  TextColumn get mode => textEnum<Modo>()();
  TextColumn get status => textEnum<Estado>()();
  TextColumn get moves => text()();
  IntColumn get hintsUsed => integer()();
  IntColumn get errors => integer()();
  BoolColumn get selfAssessed => boolean()();
  @override
  Set<Column> get primaryKey => {attemptId};
}

@DataClassName('Nota')
class Notes extends Table {
  TextColumn get noteId => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get editionId => text().nullable().references(BookEditions, #editionId)();
  IntColumn get page => integer().nullable()();
  TextColumn get exerciseId => text().nullable().references(Exercises, #exerciseId)();
  @override
  Set<Column> get primaryKey => {noteId};
}

@DataClassName('AvanceLectura')
class ReadingProgress extends Table {
  TextColumn get editionId => text().references(BookEditions, #editionId)();
  IntColumn get lastPage => integer()();
  IntColumn get furthestPage => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {editionId};
}

@DataClassName('Marcador')
class Bookmarks extends Table {
  TextColumn get editionId => text().references(BookEditions, #editionId)();
  IntColumn get page => integer()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {editionId, page};
}

/// Análisis guardado: la partida completa y la última evaluación, siempre desde el lado de las blancas.
@DataClassName('AnalisisGuardado')
class SavedAnalyses extends Table {
  TextColumn get analysisId => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get startFen => text()();

  /// Jugadas en UCI, separadas por espacios.
  TextColumn get moves => text()();

  /// Jugadas ya hechas en la posición que se estaba mirando.
  IntColumn get ply => integer()();
  TextColumn get engine => text().nullable()();
  IntColumn get scoreCp => integer().nullable()();
  IntColumn get scoreMate => integer().nullable()();
  IntColumn get depth => integer().nullable()();
  @override
  Set<Column> get primaryKey => {analysisId};
}

/// Ajustes de la persona, por clave.
@DataClassName('Preferencia')
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

/// Paradas superadas del Camino y lecciones terminadas.
@DataClassName('Paso')
class StepProgress extends Table {
  TextColumn get stepId => text()();
  DateTimeColumn get completedAt => dateTime()();

  /// De 1 a 3 según los errores del reto final.
  IntColumn get stars => integer()();
  @override
  Set<Column> get primaryKey => {stepId};
}

/// Práctica que no es un ejercicio del libro: partidas, colores, a ciegas, lecciones. Cuenta en el calendario.
@DataClassName('Practica')
class PracticeLogs extends Table {
  TextColumn get practiceId => text()();
  TextColumn get kind => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();
  IntColumn get seconds => integer()();
  TextColumn get detail => text()();
  @override
  Set<Column> get primaryKey => {practiceId};
}

/// Partidas jugadas contra Nieve o traídas de chess.com.
@DataClassName('PartidaGuardada')
class Games extends Table {
  TextColumn get gameId => text()();

  /// «nieve» o «chesscom».
  TextColumn get source => text()();
  TextColumn get white => text()();
  TextColumn get black => text()();
  TextColumn get result => text()();
  DateTimeColumn get playedAt => dateTime()();
  TextColumn get startFen => text()();
  TextColumn get moves => text()();

  /// Datos propios del origen, en JSON.
  TextColumn get detail => text().withDefault(const Constant('{}'))();
  @override
  Set<Column> get primaryKey => {gameId};
}

@DriftDatabase(tables: [BookEditions, BookLocations, Exercises, TrainingAttempts, Notes, ReadingProgress, Bookmarks, SavedAnalyses, Preferences, StepProgress, PracticeLogs, Games])
class Base extends _$Base {
  Base(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, de, a) async {
      if (a != 3) throw StateError('No hay migración de la versión $de a la $a');
      if (de < 2) await m.createTable(savedAnalyses);
      if (de < 3) {
        for (final c in [exercises.kind, exercises.statement, exercises.data]) {
          await m.addColumn(exercises, c);
        }
        for (final TableInfo t in [preferences, stepProgress, practiceLogs, games]) {
          await m.createTable(t);
        }
      }
    },
    beforeOpen: (d) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}
