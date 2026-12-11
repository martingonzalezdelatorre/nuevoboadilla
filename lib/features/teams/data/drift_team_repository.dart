import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/player_identity.dart';
import '../domain/team.dart' as d;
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

  d.Player _toPlayer(PlayerRow r) => d.Player(
    id: r.id,
    teamId: r.teamId,
    firstName: r.firstName,
    lastName: r.lastName,
    defaultNumber: r.defaultNumber,
    position: r.position,
    photo: r.photo,
    active: r.active,
    birthDate: r.birthDate,
    playerCode: r.playerCode,
  );

  @override
  Stream<List<d.Player>> watchPlayers(int teamId) {
    final q = _db.select(_db.players)
      ..where((p) => p.teamId.equals(teamId))
      ..orderBy([
        (p) => OrderingTerm.asc(p.defaultNumber),
        (p) => OrderingTerm.asc(p.firstName),
      ]);
    return q.watch().map((rows) => rows.map(_toPlayer).toList());
  }

  @override
  Future<PlayerConflict?> findPlayerConflict({
    required int teamId,
    required String firstName,
    required String lastName,
  }) async {
    final rows = await (_db.select(_db.players).join([
      innerJoin(_db.teams, _db.teams.id.equalsExp(_db.players.teamId)),
    ])..where(_db.players.teamId.equals(teamId).not())).get();
    return firstPlayerConflict(
      rows.map(
        (r) => PlayerConflict(
          player: _toPlayer(r.readTable(_db.players)),
          teamName: r.readTable(_db.teams).name,
        ),
      ),
      firstName,
      lastName,
    );
  }

  Future<void> _ensureUnique(d.Player p) async {
    final c = await findPlayerConflict(
      teamId: p.teamId,
      firstName: p.firstName,
      lastName: p.lastName,
    );
    if (c != null) throw PlayerExistsException(p.fullName, c.teamName);
  }

  @override
  Future<int> savePlayer(d.Player p, {bool checkUnique = true}) async {
    if (checkUnique) {
      // Al editar solo se comprueba si cambia el nombre: así un dato antiguo
      // duplicado no impide activar/desactivar o corregir otros campos.
      var renamed = true;
      if (p.id != null) {
        final old = await (_db.select(
          _db.players,
        )..where((t) => t.id.equals(p.id!))).getSingleOrNull();
        renamed =
            old == null ||
            playerNameKey(old.firstName, old.lastName) !=
                playerNameKey(p.firstName, p.lastName);
      }
      if (renamed) await _ensureUnique(p);
    }
    final companion = PlayersCompanion(
      teamId: Value(p.teamId),
      firstName: Value(p.firstName),
      lastName: Value(p.lastName),
      defaultNumber: Value(p.defaultNumber),
      position: Value(p.position),
      photo: Value(p.photo),
      active: Value(p.active),
      birthDate: Value(p.birthDate),
      playerCode: Value(p.playerCode),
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
