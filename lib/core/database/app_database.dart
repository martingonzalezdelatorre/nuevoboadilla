import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Base de datos local (SQLite vía Drift) para todas las plataformas.
@DriftDatabase(
  tables: [
    Teams,
    Players,
    Matches,
    MatchPlayers,
    MatchPeriods,
    PeriodPauses,
    PlayerStints,
    MatchEvents,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());

  /// Constructor para tests (BBDD en memoria).
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2: la parte (periodo) de cada tramo/evento y el marcador de
      // tramos cerrados por fin de parte.
      if (from < 2) {
        await m.addColumn(playerStints, playerStints.period);
        await m.addColumn(playerStints, playerStints.closedByPeriod);
        await m.addColumn(matchEvents, matchEvents.period);
      }
      // v3: ajustes clave-valor (nombre oficial del club).
      if (from < 3) {
        await m.createTable(appSettings);
      }
      // v4: resultado de los partidos jugados importados del calendario.
      if (from < 4) {
        await m.addColumn(matches, matches.importedOurScore);
        await m.addColumn(matches, matches.importedRivalScore);
      }
      // v5: ficha del jugador (fecha de nacimiento y código de jugador).
      if (from < 5) {
        await m.addColumn(players, players.birthDate);
        await m.addColumn(players, players.playerCode);
      }
    },
    beforeOpen: (details) async {
      // Necesario para que funcionen los borrados en cascada.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _open() {
    return driftDatabase(
      name: 'banquillo',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
