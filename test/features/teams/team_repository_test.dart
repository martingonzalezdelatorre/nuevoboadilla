import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftTeamRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftTeamRepository(db);
  });
  tearDown(() => db.close());

  test('crea equipo y jugadores, edita y borra', () async {
    final teamId = await repo.saveTeam(const Team(name: 'Infantil A'));
    final pid = await repo.savePlayer(
      Player(
        teamId: teamId,
        firstName: 'Leo',
        lastName: 'Gil',
        defaultNumber: 9,
      ),
    );

    var players = await repo.watchPlayers(teamId).first;
    expect(players.single.fullName, 'Leo Gil');

    await repo.savePlayer(players.single.copyWith(defaultNumber: 10));
    players = await repo.watchPlayers(teamId).first;
    expect(players.single.defaultNumber, 10);
    expect(pid, players.single.id);

    await repo.deletePlayer(pid);
    expect(await repo.watchPlayers(teamId).first, isEmpty);
  });

  test('borrar equipo elimina su plantilla (cascada)', () async {
    final teamId = await repo.saveTeam(const Team(name: 'Juvenil'));
    await repo.savePlayer(
      Player(teamId: teamId, firstName: 'Ana', defaultNumber: 1),
    );
    await repo.deleteTeam(teamId);
    expect(await repo.watchPlayers(teamId).first, isEmpty);
  });
}
