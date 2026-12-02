import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftMatchRepository repo;
  late int teamId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftMatchRepository(db);
    final teams = DriftTeamRepository(db);
    teamId = await teams.saveTeam(const d.Team(name: 'Infantil'));
    for (var i = 1; i <= 3; i++) {
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'J$i', defaultNumber: i),
      );
    }
  });
  tearDown(() => db.close());

  test('guarda partido y convocatoria, y la recupera', () async {
    var setup = await repo.loadSetup(teamId, null);
    expect(setup.entries.length, 3);
    expect(setup.entries.every((e) => !e.called), isTrue);

    final entries = [
      setup.entries[0].copyWith(called: true, role: PlayerRole.starter),
      setup.entries[1].copyWith(called: true, matchNumber: 20),
      setup.entries[2],
    ];
    final id = await repo.saveSetup(
      setup.match.copyWith(
        opponent: 'Rival FC',
        config: const MatchConfig(playersOnField: 7, periodMinutes: 25),
      ),
      entries,
    );

    setup = await repo.loadSetup(teamId, id);
    expect(setup.match.opponent, 'Rival FC');
    expect(setup.match.config.playersOnField, 7);
    expect(setup.match.config.periodMinutes, 25);
    expect(setup.entries.where((e) => e.called).length, 2);
    expect(setup.entries[0].role, PlayerRole.starter);
    expect(setup.entries[1].number, 20); // dorsal del partido
    expect(setup.entries[1].player.defaultNumber, 2); // habitual intacto
  });

  test('desconvocar a un jugador lo elimina de la convocatoria', () async {
    var setup = await repo.loadSetup(teamId, null);
    final id = await repo.saveSetup(setup.match.copyWith(opponent: 'X'), [
      setup.entries[0].copyWith(called: true),
      setup.entries[1],
    ]);
    setup = await repo.loadSetup(teamId, id);
    await repo.saveSetup(setup.match, [
      setup.entries[0].copyWith(called: false),
      ...setup.entries.skip(1),
    ]);
    setup = await repo.loadSetup(teamId, id);
    expect(setup.entries.where((e) => e.called), isEmpty);
  });

  test('un partido en juego no admite editar la preparación', () async {
    final setup = await repo.loadSetup(teamId, null);
    final id = await repo.saveSetup(setup.match.copyWith(opponent: 'X'), []);
    await (db.update(db.matches)..where((m) => m.id.equals(id))).write(
      const MatchesCompanion(status: Value('inProgress')),
    );
    final s2 = await repo.loadSetup(teamId, id);
    expect(() => repo.saveSetup(s2.match, s2.entries), throwsStateError);
  });
}
