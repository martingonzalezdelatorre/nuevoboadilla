import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

// Tablas de la base de datos (Drift). Los tiempos de partido se guardan
// siempre en SEGUNDOS enteros del reloj global del partido.

/// Columnas de sincronización con la nube. Las rellenan los triggers que
/// crea `installSyncSchema` (ver `lib/core/sync/sync_schema.dart`): `dirty`
/// marca los cambios pendientes de subir y `rev` evita perder ediciones
/// hechas mientras se sube.
mixin SyncColumns on Table {
  TextColumn get uuid =>
      text().nullable().clientDefault(() => const Uuid().v4())();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  IntColumn get rev => integer().withDefault(const Constant(0))();
}

/// Como [SyncColumns] pero para tablas sin identificador propio (ajustes).
mixin SyncFlags on Table {
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();
  IntColumn get rev => integer().withDefault(const Constant(0))();
}

/// Ajustes de la app en formato clave-valor (p. ej. el nombre del club).
@DataClassName('SettingRow')
class AppSettings extends Table with SyncFlags {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Equipo (p. ej. infantil, juvenil).
@DataClassName('TeamRow')
class Teams extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get category => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Jugador de la plantilla de un equipo.
@DataClassName('PlayerRow')
class Players extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get teamId =>
      integer().references(Teams, #id, onDelete: KeyAction.cascade)();
  TextColumn get firstName => text().withLength(min: 1, max: 80)();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  IntColumn get defaultNumber => integer()(); // dorsal habitual
  TextColumn get position => text().nullable()();
  BlobColumn get photo => blob().nullable()(); // bytes reducidos (~256 px)
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// Partido. La configuración (MatchConfig) va embebida en estas columnas.
@DataClassName('MatchRow')
class Matches extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get teamId =>
      integer().references(Teams, #id, onDelete: KeyAction.cascade)();
  TextColumn get opponent => text()();
  DateTimeColumn get date => dateTime()();
  BoolColumn get isHome => boolean().withDefault(const Constant(true))();
  TextColumn get competition => text().nullable()();
  // scheduled | inProgress | finished
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  IntColumn get currentPeriod => integer().withDefault(const Constant(0))();
  // --- MatchConfig embebida ---
  IntColumn get playersOnField => integer().withDefault(const Constant(11))();
  IntColumn get numPeriods => integer().withDefault(const Constant(2))();
  IntColumn get periodMinutes => integer().withDefault(const Constant(35))();
  BoolColumn get unlimitedSubs => boolean().withDefault(const Constant(true))();
  // Duración del descanso entre partes (minutos) y táctica ("4-4-2").
  IntColumn get breakMinutes => integer().withDefault(const Constant(10))();
  TextColumn get formation => text().nullable()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  // Resultado (nuestros goles / goles del rival) de un partido ya jugado que
  // se importó del calendario: no tiene eventos de los que sacarlo.
  IntColumn get importedOurScore => integer().nullable()();
  IntColumn get importedRivalScore => integer().nullable()();
}

/// Convocatoria: jugador convocado a un partido.
@DataClassName('MatchPlayerRow')
class MatchPlayers extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get playerId =>
      integer().references(Players, #id, onDelete: KeyAction.cascade)();
  IntColumn get matchNumber => integer().nullable()(); // null = dorsal habitual
  TextColumn get role => text().withDefault(const Constant('substitute'))();
  BoolColumn get sentOff => boolean().withDefault(const Constant(false))();
  IntColumn get yellowCount => integer().withDefault(const Constant(0))();
  // Posición fijada en la táctica (null = automática).
  IntColumn get fieldSlot => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {matchId, playerId},
  ];
}

/// Parte del partido (1.ª, 2.ª…). Guarda marcas de tiempo reales.
@DataClassName('PeriodRow')
class MatchPeriods extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get index => integer()(); // 0, 1, …
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
}

/// Pausa dentro de una parte.
@DataClassName('PauseRow')
class PeriodPauses extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get periodId =>
      integer().references(MatchPeriods, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get pausedAt => dateTime()();
  DateTimeColumn get resumedAt => dateTime().nullable()();
}

/// Tramo de un jugador en el campo. exitSecond == null => tramo abierto.
@DataClassName('StintRow')
class PlayerStints extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchPlayerId =>
      integer().references(MatchPlayers, #id, onDelete: KeyAction.cascade)();
  IntColumn get enterSecond => integer()();
  IntColumn get exitSecond => integer().nullable()();
  IntColumn get period => integer().withDefault(const Constant(0))(); // parte
  // true si se cerró por fin de parte (el jugador sigue en el campo).
  BoolColumn get closedByPeriod =>
      boolean().withDefault(const Constant(false))();
}

/// Evento del partido.
/// type: substitution | goal | opponentGoal | ownGoal | yellow | red
@DataClassName('EventRow')
class MatchEvents extends Table with SyncColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  IntColumn get second => integer()();
  IntColumn get period => integer().withDefault(const Constant(0))(); // parte
  // substitution: p1 = sale, p2 = entra; goal: p1 = goleador, p2 = asistente
  IntColumn get matchPlayer1Id => integer().nullable()();
  IntColumn get matchPlayer2Id => integer().nullable()();
  IntColumn get stintOutId => integer().nullable()();
  IntColumn get stintInId => integer().nullable()();
}
