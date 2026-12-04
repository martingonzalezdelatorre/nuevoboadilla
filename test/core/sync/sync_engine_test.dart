
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/core/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'fake_sync_remote.dart';

const club = 'club-1';

AppDatabase newDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// Equipo con jugador, partido, convocatoria y un gol: toda la cadena de FKs.
Future<({int team, int player, int match, int mp, int event})> seed(
  AppDatabase db,
) async {
  final team = await db.into(db.teams).insert(
    TeamsCompanion.insert(name: 'Infantil A', category: const Value('Infantil')),
  );
  final player = await db.into(db.players).insert(
    PlayersCompanion.insert(
      teamId: team,
      firstName: 'Ana',
      defaultNumber: 9,
      photo: Value(Uint8List.fromList([1, 2, 3])),
    ),
  );
  final match = await db.into(db.matches).insert(
    MatchesCompanion.insert(
      teamId: team,
      opponent: 'Rival',
      date: DateTime.utc(2026, 5, 3, 10),
    ),
  );
  final mp = await db.into(db.matchPlayers).insert(
    MatchPlayersCompanion.insert(matchId: match, playerId: player),
  );
  final event = await db.into(db.matchEvents).insert(
    MatchEventsCompanion.insert(
      matchId: match,
      type: 'goal',
      second: 600,
      matchPlayer1Id: Value(mp),
    ),
  );
  return (team: team, player: player, match: match, mp: mp, event: event);
}

Future<int> count(AppDatabase db, String table, {String where = '1=1'}) async =>
    (await db.customSelect('SELECT COUNT(*) n FROM $table WHERE $where').getSingle())
        .read<int>('n');

void main() {
  late AppDatabase db;
  late FakeSyncRemote remote;
  late SyncEngine engine;

  setUp(() {
    db = newDb();
    remote = FakeSyncRemote();
    engine = SyncEngine(db, remote, club);
  });
  tearDown(() => db.close());

  test('las filas nuevas nacen pendientes y con uuid', () async {
    await seed(db);
    expect(await count(db, 'teams', where: 'dirty = 1 AND uuid IS NOT NULL'), 1);
    expect(await SyncEngine.pendingCount(db), greaterThan(0));
  });

  test('subida: filas con claves ajenas por uuid, club_id y fotos en base64', () async {
    final ids = await seed(db);
    final r = await engine.syncOnce();

    expect(r.pushed, 5);
    expect(await SyncEngine.pendingCount(db), 0);

    final team = remote.live('teams').single;
    final player = remote.live('players').single;
    final match = remote.live('matches').single;
    final mp = remote.live('match_players').single;
    final ev = remote.live('match_events').single;

    expect(team['club_id'], club);
    expect(team['name'], 'Infantil A');
    expect(player['team_id'], team['id']); // uuid, no el id entero local
    expect(player['photo_b64'], 'AQID');
    expect(match['team_id'], team['id']);
    expect(match['date'], '2026-05-03T10:00:00.000Z');
    expect(mp['match_id'], match['id']);
    expect(mp['player_id'], player['id']);
    expect(ev['match_player1_id'], mp['id']);
    expect(ev['match_player2_id'], isNull);
    expect(ids.team, isPositive);
  });

  test('una segunda pasada sin cambios no sube nada', () async {
    await seed(db);
    await engine.syncOnce();
    final calls = remote.upsertCalls;
    final r = await engine.syncOnce();
    expect(r.isEmpty, isTrue);
    expect(remote.upsertCalls, calls);
  });

  test('editar una fila vuelve a marcarla pendiente y se sube', () async {
    final ids = await seed(db);
    await engine.syncOnce();

    await (db.update(db.players)..where((p) => p.id.equals(ids.player)))
        .write(const PlayersCompanion(firstName: Value('Ana María')));
    expect(await count(db, 'players', where: 'dirty = 1'), 1);
    expect(await count(db, 'teams', where: 'dirty = 1'), 0);

    final r = await engine.syncOnce();
    expect(r.pushed, 1);
    expect(remote.live('players').single['first_name'], 'Ana María');
  });

  test('borrar un equipo sube también los borrados en cascada', () async {
    final ids = await seed(db);
    await engine.syncOnce();

    await (db.delete(db.teams)..where((t) => t.id.equals(ids.team))).go();
    expect(await count(db, 'players'), 0); // cascada local
    // El trigger de borrado se dispara también en cascada.
    expect(await count(db, 'sync_tombstones'), 5);

    final r = await engine.syncOnce();
    expect(r.deleted, 5);
    for (final t in [
      'teams',
      'players',
      'matches',
      'match_players',
      'match_events',
    ]) {
      expect(remote.live(t), isEmpty, reason: t);
    }
    expect(await count(db, 'sync_tombstones'), 0);
  });

  test('un dispositivo nuevo baja todo con sus relaciones resueltas', () async {
    await seed(db);
    await engine.syncOnce();

    final db2 = newDb();
    addTearDown(db2.close);
    final r = await SyncEngine(db2, remote, club).syncOnce();

    expect(r.pulled, 5);
    expect(await count(db2, 'teams'), 1);
    expect(await count(db2, 'players'), 1);
    // Todo lo bajado queda limpio: no se vuelve a subir.
    expect(await SyncEngine.pendingCount(db2), 0);

    final p = await (db2.select(db2.players)).getSingle();
    final t = await (db2.select(db2.teams)).getSingle();
    expect(p.teamId, t.id);
    expect(p.photo, Uint8List.fromList([1, 2, 3]));
    final ev = await (db2.select(db2.matchEvents)).getSingle();
    final mp = await (db2.select(db2.matchPlayers)).getSingle();
    expect(ev.matchPlayer1Id, mp.id);
    final m = await (db2.select(db2.matches)).getSingle();
    expect(m.date.toUtc(), DateTime.utc(2026, 5, 3, 10));
  });

  test('los cambios de otro dispositivo y sus borrados llegan', () async {
    await seed(db);
    await engine.syncOnce();
    final db2 = newDb();
    addTearDown(db2.close);
    final e2 = SyncEngine(db2, remote, club);
    await e2.syncOnce();

    // El dispositivo 2 renombra al jugador y borra el partido.
    await db2.customStatement("UPDATE players SET first_name = 'Lucía'");
    await db2.customStatement('DELETE FROM matches');
    await e2.syncOnce();

    final r = await engine.syncOnce();
    expect(r.pulled, greaterThan(0));
    expect((await db.select(db.players).getSingle()).firstName, 'Lucía');
    expect(await count(db, 'matches'), 0);
    expect(await count(db, 'match_players'), 0);
    expect(await SyncEngine.pendingCount(db), 0);
  });

  test('un cambio local pendiente no se pisa al bajar', () async {
    final ids = await seed(db);
    await engine.syncOnce();
    final db2 = newDb();
    addTearDown(db2.close);
    final e2 = SyncEngine(db2, remote, club);
    await e2.syncOnce();

    await db2.customStatement("UPDATE players SET first_name = 'Remoto'");
    await e2.syncOnce();

    // En el dispositivo 1, sin red, se edita lo mismo.
    await (db.update(db.players)..where((p) => p.id.equals(ids.player)))
        .write(const PlayersCompanion(firstName: Value('Local')));
    remote.offline = true;
    await expectLater(engine.syncOnce(), throwsException);
    expect(await count(db, 'players', where: 'dirty = 1'), 1);

    remote.offline = false;
    await engine.syncOnce();
    // Gana la última escritura: la local, que se subió antes de bajar.
    expect(remote.live('players').single['first_name'], 'Local');
    expect((await db.select(db.players).getSingle()).firstName, 'Local');
  });

  test('sin red no se pierde nada y se reintenta', () async {
    await seed(db);
    remote.offline = true;
    await expectLater(engine.syncOnce(), throwsException);
    expect(await SyncEngine.pendingCount(db), greaterThan(0));

    remote.offline = false;
    final r = await engine.syncOnce();
    expect(r.pushed, 5);
    expect(await SyncEngine.pendingCount(db), 0);
  });

  test('nombre y escudo del club suben y bajan', () async {
    await db.customStatement(
      "INSERT INTO app_settings(\"key\", value) VALUES ('club_name', 'CD Boadilla')",
    );
    await engine.syncOnce();
    expect(remote.club['name'], 'CD Boadilla');

    // Otro dispositivo lo recibe.
    final db2 = newDb();
    addTearDown(db2.close);
    await SyncEngine(db2, remote, club).syncOnce();
    final row = await db2
        .customSelect("SELECT value, dirty FROM app_settings WHERE \"key\" = 'club_name'")
        .getSingle();
    expect(row.read<String>('value'), 'CD Boadilla');
    expect(row.read<int>('dirty'), 0);
  });

  test('quitar el escudo sube el borrado', () async {
    await db.customStatement(
      "INSERT INTO app_settings(\"key\", value) VALUES ('club_crest', 'AAAA')",
    );
    await engine.syncOnce();
    expect(remote.club['crest'], 'AAAA');
    await db.customStatement("DELETE FROM app_settings WHERE \"key\" = 'club_crest'");
    await engine.syncOnce();
    expect(remote.club['crest'], isNull);
  });

  test('más filas que el tamaño de página se bajan todas', () async {
    final team = await db.into(db.teams).insert(TeamsCompanion.insert(name: 'T'));
    for (var i = 0; i < 25; i++) {
      await db.into(db.players).insert(
        PlayersCompanion.insert(teamId: team, firstName: 'J$i', defaultNumber: i),
      );
    }
    await engine.syncOnce();
    final db2 = newDb();
    addTearDown(db2.close);
    final r = await SyncEngine(db2, remote, club, pageSize: 10).syncOnce();
    expect(r.pulled, 26);
    expect(await count(db2, 'players'), 25);
  });

  test('borrar los datos locales no genera borrados que subir', () async {
    await seed(db);
    await engine.syncOnce();
    await SyncEngine.wipeLocalData(db);
    expect(await count(db, 'teams'), 0);
    expect(await count(db, 'sync_tombstones'), 0);
    // La nube sigue intacta.
    expect(remote.live('teams'), hasLength(1));
  });

  test('migración v5 → v6 conserva los datos y los deja listos para subir', () async {
    // Base con el esquema v5 (sin columnas de sincronización) y datos reales.
    final raw = sql.sqlite3.openInMemory();
    for (final ddl in _v5Schema) {
      raw.execute(ddl);
    }
    raw.execute('PRAGMA user_version = 5');
    raw.execute("INSERT INTO teams(name, category, created_at) VALUES ('Juvenil', 'Juvenil', 1700000000)");
    raw.execute("INSERT INTO players(team_id, first_name, last_name, default_number, active) VALUES (1, 'Leo', 'Gil', 10, 1)");
    raw.execute("INSERT INTO players(team_id, first_name, last_name, default_number, active) VALUES (1, 'Eva', 'Ruiz', 7, 1)");
    raw.execute("INSERT INTO matches(team_id, opponent, date) VALUES (1, 'Rival', 1780000000)");
    raw.execute("INSERT INTO app_settings(\"key\", value) VALUES ('club_name', 'CD Test')");

    final migrated = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(migrated.close);

    expect(await count(migrated, 'players'), 2);
    expect(await count(migrated, 'players', where: 'uuid IS NOT NULL'), 2);
    expect(await count(migrated, 'players', where: 'dirty = 1'), 2);
    final uuids = await migrated.customSelect('SELECT uuid FROM players').get();
    expect(uuids.map((r) => r.read<String>('uuid')).toSet(), hasLength(2));
    expect(
      uuids.first.read<String>('uuid'),
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );

    // Los triggers funcionan tras migrar y todo sube a la nube.
    final remote2 = FakeSyncRemote();
    final r = await SyncEngine(migrated, remote2, club).syncOnce();
    expect(r.pushed, greaterThanOrEqualTo(5)); // equipo, 2 jugadores, partido, ajuste
    expect(remote2.live('players'), hasLength(2));
    expect(remote2.club['name'], 'CD Test');
    expect(await SyncEngine.pendingCount(migrated), 0);

    await migrated.customStatement("UPDATE teams SET name = 'Juvenil A'");
    expect(await count(migrated, 'teams', where: 'dirty = 1'), 1);
  });
}

/// Esquema de la versión 5 (antes de la sincronización), como lo dejó Drift.
const _v5Schema = [
  'CREATE TABLE teams (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, category TEXT NOT NULL DEFAULT \'\', created_at INTEGER NOT NULL DEFAULT (CAST(strftime(\'%s\', CURRENT_TIMESTAMP) AS INTEGER)))',
  'CREATE TABLE players (id INTEGER PRIMARY KEY AUTOINCREMENT, team_id INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE, first_name TEXT NOT NULL, last_name TEXT NOT NULL DEFAULT \'\', default_number INTEGER NOT NULL, position TEXT NULL, photo BLOB NULL, active INTEGER NOT NULL DEFAULT 1)',
  'CREATE TABLE matches (id INTEGER PRIMARY KEY AUTOINCREMENT, team_id INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE, opponent TEXT NOT NULL, date INTEGER NOT NULL, is_home INTEGER NOT NULL DEFAULT 1, competition TEXT NULL, status TEXT NOT NULL DEFAULT \'scheduled\', current_period INTEGER NOT NULL DEFAULT 0, players_on_field INTEGER NOT NULL DEFAULT 11, num_periods INTEGER NOT NULL DEFAULT 2, period_minutes INTEGER NOT NULL DEFAULT 35, unlimited_subs INTEGER NOT NULL DEFAULT 1, break_minutes INTEGER NOT NULL DEFAULT 10, formation TEXT NULL, finished_at INTEGER NULL, imported_our_score INTEGER NULL, imported_rival_score INTEGER NULL)',
  'CREATE TABLE match_players (id INTEGER PRIMARY KEY AUTOINCREMENT, match_id INTEGER NOT NULL REFERENCES matches(id) ON DELETE CASCADE, player_id INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE, match_number INTEGER NULL, role TEXT NOT NULL DEFAULT \'substitute\', sent_off INTEGER NOT NULL DEFAULT 0, yellow_count INTEGER NOT NULL DEFAULT 0, field_slot INTEGER NULL, UNIQUE (match_id, player_id))',
  'CREATE TABLE match_periods (id INTEGER PRIMARY KEY AUTOINCREMENT, match_id INTEGER NOT NULL REFERENCES matches(id) ON DELETE CASCADE, "index" INTEGER NOT NULL, started_at INTEGER NOT NULL, ended_at INTEGER NULL)',
  'CREATE TABLE period_pauses (id INTEGER PRIMARY KEY AUTOINCREMENT, period_id INTEGER NOT NULL REFERENCES match_periods(id) ON DELETE CASCADE, paused_at INTEGER NOT NULL, resumed_at INTEGER NULL)',
  'CREATE TABLE player_stints (id INTEGER PRIMARY KEY AUTOINCREMENT, match_player_id INTEGER NOT NULL REFERENCES match_players(id) ON DELETE CASCADE, enter_second INTEGER NOT NULL, exit_second INTEGER NULL, period INTEGER NOT NULL DEFAULT 0, closed_by_period INTEGER NOT NULL DEFAULT 0)',
  'CREATE TABLE match_events (id INTEGER PRIMARY KEY AUTOINCREMENT, match_id INTEGER NOT NULL REFERENCES matches(id) ON DELETE CASCADE, type TEXT NOT NULL, second INTEGER NOT NULL, period INTEGER NOT NULL DEFAULT 0, match_player1_id INTEGER NULL, match_player2_id INTEGER NULL, stint_out_id INTEGER NULL, stint_in_id INTEGER NULL)',
  'CREATE TABLE app_settings ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
];
