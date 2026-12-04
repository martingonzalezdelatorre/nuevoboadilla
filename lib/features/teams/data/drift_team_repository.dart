import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'package:banquillo_core/banquillo_core.dart' as d;
import '../domain/team_repository.dart';

/// Implementación Drift (SQLite) del repositorio de equipos.
class DriftTeamRepository implements TeamRepository {
  DriftTeamRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<d.Team>> watchTeams() {
    final q = _db.select(_db.teams)..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return q.watch().map(
      (rows) => rows
          .map((r) => d.Team(id: r.id, name: r.name, category: r.category))
          .toList(),
    );
  }

  @override
  Future<int> saveTeam(d.Team team) async {
    final companion = TeamsCompanion(
      name: Value(team.name),
      category: Value(team.category),
    );
    if (team.id == null) return _db.into(_db.teams).insert(companion);
    await (_db.update(
      _db.teams,
    )..where((t) => t.id.equals(team.id!))).write(companion);
    return team.id!;
  }

  @override
  Future<void> deleteTeam(int id) =>
      (_db.delete(_db.teams)..where((t) => t.id.equals(id))).go();

  @override
  Stream<List<d.Player>> watchPlayers(int teamId) {
    final q = _db.select(_db.players)
      ..where((p) => p.teamId.equals(teamId))
      ..orderBy([
        (p) => OrderingTerm.asc(p.defaultNumber),
        (p) => OrderingTerm.asc(p.firstName),
      ]);
    return q.watch().map(
      (rows) => rows
          .map(
            (r) => d.Player(
              id: r.id,
              teamId: r.teamId,
              firstName: r.firstName,
              lastName: r.lastName,
              defaultNumber: r.defaultNumber,
              position: r.position,
              photo: r.photo,
              active: r.active,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<int> savePlayer(d.Player p) async {
    final companion = PlayersCompanion(
      teamId: Value(p.teamId),
      firstName: Value(p.firstName),
      lastName: Value(p.lastName),
      defaultNumber: Value(p.defaultNumber),
      position: Value(p.position),
      photo: Value(p.photo),
      active: Value(p.active),
    );
    if (p.id == null) return _db.into(_db.players).insert(companion);
    await (_db.update(
      _db.players,
    )..where((t) => t.id.equals(p.id!))).write(companion);
    return p.id!;
  }

  @override
  Future<void> addPlayers(List<d.Player> players) => _db.transaction(() async {
    for (final p in players) {
      await savePlayer(p);
    }
  });

  @override
  Future<void> deletePlayer(int id) =>
      (_db.delete(_db.players)..where((t) => t.id.equals(id))).go();
}
