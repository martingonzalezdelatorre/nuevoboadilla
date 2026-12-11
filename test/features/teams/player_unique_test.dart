import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/player_identity.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftTeamRepository repo;
  late int a;
  late int b;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftTeamRepository(db);
    a = await repo.saveTeam(const Team(name: 'Infantil A'));
    b = await repo.saveTeam(const Team(name: 'Infantil B'));
  });
  tearDown(() => db.close());

  Player p(int team, String first, [String last = '', int n = 1]) =>
      Player(teamId: team, firstName: first, lastName: last, defaultNumber: n);

  test('la clave de nombre ignora mayúsculas, tildes y espacios', () {
    expect(
      playerNameKey('  JOSÉ  Luis ', 'Peña   Ruiz'),
      playerNameKey('jose luis', 'pena ruiz'),
    );
    expect(playerNameKey('Ana', ''), 'ana');
  });

  test('un jugador no se puede dar de alta en otro equipo', () async {
    await repo.savePlayer(p(a, 'José', 'Gil Peña'));
    await expectLater(
      repo.savePlayer(p(b, '  jose', 'GIL  PENA')),
      throwsA(
        isA<PlayerExistsException>()
            .having((e) => e.teamName, 'equipo', 'Infantil A')
            .having((e) => e.playerName, 'nombre', 'jose GIL  PENA'),
      ),
    );
    expect(await repo.watchPlayers(b).first, isEmpty);
    // Otro jugador distinto sí.
    await repo.savePlayer(p(b, 'José', 'Gil Ruiz'));
    expect(await repo.watchPlayers(b).first, hasLength(1));
  });

  test('el mismo equipo no cuenta como «otro equipo»', () async {
    await repo.savePlayer(p(a, 'Leo', 'Gil'));
    expect(
      await repo.findPlayerConflict(
        teamId: a,
        firstName: 'Leo',
        lastName: 'Gil',
      ),
      isNull,
    );
    final c = await repo.findPlayerConflict(
      teamId: b,
      firstName: 'leo',
      lastName: 'gil',
    );
    expect(c?.teamName, 'Infantil A');
  });

  test('renombrar a un jugador de otro equipo también se bloquea', () async {
    await repo.savePlayer(p(a, 'Leo', 'Gil'));
    final id = await repo.savePlayer(p(b, 'Mario', 'Sanz', 2));
    final mario = (await repo.watchPlayers(b).first).single;
    expect(mario.id, id);
    await expectLater(
      repo.savePlayer(mario.copyWith(firstName: 'Leo', lastName: 'Gil')),
      throwsA(isA<PlayerExistsException>()),
    );
    // Cambiar otros datos sin tocar el nombre sigue permitido.
    await repo.savePlayer(mario.copyWith(defaultNumber: 5));
    expect((await repo.watchPlayers(b).first).single.defaultNumber, 5);
  });

  test('un duplicado antiguo no impide editar otros datos', () async {
    await repo.savePlayer(p(a, 'Leo', 'Gil'));
    await repo.savePlayer(p(b, 'Leo', 'Gil'), checkUnique: false);
    final leo = (await repo.watchPlayers(b).first).single;
    await repo.savePlayer(leo.copyWith(active: false));
    expect((await repo.watchPlayers(b).first).single.active, isFalse);
  });

  test('el alta en bloque es todo o nada', () async {
    await repo.savePlayer(p(a, 'Leo', 'Gil'));
    await expectLater(
      repo.addPlayers([p(b, 'Ana', 'Ruiz', 1), p(b, 'Leo', 'Gil', 2)]),
      throwsA(isA<PlayerExistsException>()),
    );
    expect(await repo.watchPlayers(b).first, isEmpty);
  });

  test('fecha de nacimiento y código se guardan y se conservan', () async {
    final id = await repo.savePlayer(
      Player(
        teamId: a,
        firstName: 'Leo',
        defaultNumber: 9,
        birthDate: DateTime(2014, 5, 20),
        playerCode: 'ABC123',
      ),
    );
    var leo = (await repo.watchPlayers(a).first).single;
    expect(leo.id, id);
    expect(leo.birthDate, DateTime(2014, 5, 20));
    expect(leo.playerCode, 'ABC123');
    leo = leo.copyWith(clearBirthDate: true, clearPlayerCode: true);
    await repo.savePlayer(leo);
    leo = (await repo.watchPlayers(a).first).single;
    expect(leo.birthDate, isNull);
    expect(leo.playerCode, isNull);
  });

  test('la edad se calcula a una fecha y es nula sin fecha', () {
    final leo = Player(
      teamId: 1,
      firstName: 'Leo',
      defaultNumber: 9,
      birthDate: DateTime(2014, 5, 20),
    );
    expect(leo.ageOn(DateTime(2026, 5, 19)), 11);
    expect(leo.ageOn(DateTime(2026, 5, 20)), 12);
    expect(
      const Player(
        teamId: 1,
        firstName: 'Ana',
        defaultNumber: 1,
      ).ageOn(DateTime(2026)),
      isNull,
    );
  });

  test('migración v4 -> v5 conserva los jugadores', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final old = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE teams (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            "name TEXT NOT NULL, category TEXT NOT NULL DEFAULT '')",
          );
          raw.execute(
            'CREATE TABLE players (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'team_id INTEGER NOT NULL, first_name TEXT NOT NULL, '
            "last_name TEXT NOT NULL DEFAULT '', default_number INTEGER NOT NULL, "
            'position TEXT, photo BLOB, active INTEGER NOT NULL DEFAULT 1)',
          );
          raw.execute("INSERT INTO teams (name) VALUES ('Veteranos')");
          raw.execute(
            'INSERT INTO players (team_id, first_name, default_number) '
            "VALUES (1, 'Leo', 9)",
          );
          raw.execute('PRAGMA user_version = 4');
        },
      ),
    );
    addTearDown(old.close);
    final rows = await old.select(old.players).get();
    expect(rows.single.firstName, 'Leo');
    expect(rows.single.birthDate, isNull);
    expect(rows.single.playerCode, isNull);
    final v = await old.customSelect('PRAGMA user_version').getSingle();
    expect(v.data['user_version'], 5);
  });
}
