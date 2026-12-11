import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../teams/data/drift_team_repository.dart';
import '../../teams/domain/player_identity.dart';
import '../../teams/domain/team.dart' as d;
import '../domain/acta_import.dart';
import '../domain/match_repository.dart';
import '../domain/match_setup.dart';

/// Implementación Drift del repositorio de partidos.
class DriftMatchRepository implements MatchRepository {
  DriftMatchRepository(this._db);
  final AppDatabase _db;

  static MatchInfo toInfo(MatchRow r) => MatchInfo(
    id: r.id,
    teamId: r.teamId,
    opponent: r.opponent,
    date: r.date,
    isHome: r.isHome,
    competition: r.competition,
    status: MatchStatus.parse(r.status),
    config: MatchConfig(
      playersOnField: r.playersOnField,
      numPeriods: r.numPeriods,
      periodMinutes: r.periodMinutes,
      unlimitedSubs: r.unlimitedSubs,
    ),
    importedOurScore: r.importedOurScore,
    importedRivalScore: r.importedRivalScore,
  );

  @override
  Stream<List<MatchInfo>> watchMatches(int teamId) {
    final q = _db.select(_db.matches)
      ..where((m) => m.teamId.equals(teamId))
      ..orderBy([(m) => OrderingTerm.desc(m.date)]);
    return q.watch().map((rows) => rows.map(toInfo).toList());
  }

  /// Jugadores en el campo según la categoría del equipo (11 si no se sabe).
  Future<int> _footballOf(int teamId) async {
    final team = await (_db.select(
      _db.teams,
    )..where((t) => t.id.equals(teamId))).getSingleOrNull();
    final saved = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(d.categoriesSettingKey))).getSingleOrNull();
    return d.footballFor(
          team?.category ?? '',
          d.decodeCategories(saved?.value),
        ) ??
        11;
  }

  @override
  Future<MatchSetupData> loadSetup(int teamId, int? matchId) async {
    final players =
        await (_db.select(_db.players)
              ..where((p) => p.teamId.equals(teamId))
              ..orderBy([
                (p) => OrderingTerm.asc(p.defaultNumber),
                (p) => OrderingTerm.asc(p.firstName),
              ]))
            .get();

    MatchInfo match;
    final called = <int, MatchPlayerRow>{}; // playerId -> convocatoria
    if (matchId == null) {
      match = MatchInfo(
        teamId: teamId,
        opponent: '',
        date: _defaultDate(),
        config: MatchConfig(playersOnField: await _footballOf(teamId)),
      );
    } else {
      final row = await (_db.select(
        _db.matches,
      )..where((m) => m.id.equals(matchId))).getSingle();
      match = toInfo(row);
      final mps = await (_db.select(
        _db.matchPlayers,
      )..where((m) => m.matchId.equals(matchId))).get();
      for (final mp in mps) {
        called[mp.playerId] = mp;
      }
    }

    // Candidatos: jugadores activos y los ya convocados (aunque estén inactivos).
    final entries = <CallupEntry>[
      for (final p in players)
        if (p.active || called.containsKey(p.id))
          CallupEntry(
            player: d.Player(
              id: p.id,
              teamId: p.teamId,
              firstName: p.firstName,
              lastName: p.lastName,
              defaultNumber: p.defaultNumber,
              position: p.position,
              photo: p.photo,
              active: p.active,
            ),
            called: called.containsKey(p.id),
            matchNumber: called[p.id]?.matchNumber,
            role: called[p.id] == null
                ? PlayerRole.substitute
                : PlayerRole.parse(called[p.id]!.role),
          ),
    ];
    return MatchSetupData(match: match, entries: entries);
  }

  /// Fecha por defecto: hoy a la hora en punto siguiente.
  DateTime _defaultDate() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, n.hour + 1);
  }

  @override
  Future<int> saveSetup(MatchInfo m, List<CallupEntry> entries) {
    return _db.transaction(() async {
      final comp = MatchesCompanion(
        teamId: Value(m.teamId),
        opponent: Value(m.opponent),
        date: Value(m.date),
        isHome: Value(m.isHome),
        competition: Value(m.competition),
        playersOnField: Value(m.config.playersOnField),
        numPeriods: Value(m.config.numPeriods),
        periodMinutes: Value(m.config.periodMinutes),
        unlimitedSubs: Value(m.config.unlimitedSubs),
      );

      late final int matchId;
      if (m.id == null) {
        matchId = await _db.into(_db.matches).insert(comp);
      } else {
        matchId = m.id!;
        final current = await (_db.select(
          _db.matches,
        )..where((t) => t.id.equals(matchId))).getSingle();
        if (MatchStatus.parse(current.status) != MatchStatus.scheduled) {
          throw StateError('El partido ya ha empezado: no se puede editar.');
        }
        await (_db.update(
          _db.matches,
        )..where((t) => t.id.equals(matchId))).write(comp);
      }

      // Sincroniza la convocatoria: borra los que ya no van y guarda el resto.
      final existing = await (_db.select(
        _db.matchPlayers,
      )..where((t) => t.matchId.equals(matchId))).get();
      final calledIds = {
        for (final e in entries)
          if (e.called) e.player.id!,
      };
      for (final mp in existing) {
        if (!calledIds.contains(mp.playerId)) {
          await (_db.delete(
            _db.matchPlayers,
          )..where((t) => t.id.equals(mp.id))).go();
        }
      }
      final existingByPlayer = {for (final mp in existing) mp.playerId: mp};
      for (final e in entries.where((e) => e.called)) {
        final c = MatchPlayersCompanion(
          matchId: Value(matchId),
          playerId: Value(e.player.id!),
          matchNumber: Value(e.matchNumber),
          role: Value(e.role.name),
        );
        final prev = existingByPlayer[e.player.id];
        if (prev == null) {
          await _db.into(_db.matchPlayers).insert(c);
        } else {
          await (_db.update(
            _db.matchPlayers,
          )..where((t) => t.id.equals(prev.id))).write(c);
        }
      }
      return matchId;
    });
  }

  @override
  Future<void> addMatches(List<MatchInfo> matches) => _db.transaction(() async {
    for (final m in matches) {
      // Los jugados ya terminados (con su resultado) entran cerrados; los
      // pendientes, programados y sin convocatoria.
      final played = m.status == MatchStatus.finished;
      // El calendario no dice cuántos juegan: lo marca la categoría.
      final football = await _footballOf(m.teamId);
      await _db
          .into(_db.matches)
          .insert(
            MatchesCompanion(
              teamId: Value(m.teamId),
              opponent: Value(m.opponent),
              date: Value(m.date),
              isHome: Value(m.isHome),
              competition: Value(m.competition),
              status: Value(m.status.name),
              finishedAt: Value(played ? m.date : null),
              playersOnField: Value(football),
              numPeriods: Value(m.config.numPeriods),
              periodMinutes: Value(m.config.periodMinutes),
              unlimitedSubs: Value(m.config.unlimitedSubs),
              importedOurScore: Value(m.importedOurScore),
              importedRivalScore: Value(m.importedRivalScore),
            ),
          );
    }
  });

  @override
  Future<void> applyActa(
    int matchId,
    ActaImportPlan plan,
  ) => _db.transaction(() async {
    final match = await (_db.select(
      _db.matches,
    )..where((t) => t.id.equals(matchId))).getSingle();
    if (MatchStatus.parse(match.status) == MatchStatus.inProgress) {
      throw StateError('El partido está en juego: no se puede importar.');
    }

    // Un jugador nuevo del acta no puede estar ya en otro equipo.
    final teams = DriftTeamRepository(_db);
    for (final p in plan.players.where((p) => p.isNew)) {
      final c = await teams.findPlayerConflict(
        teamId: match.teamId,
        firstName: p.created!.firstName,
        lastName: p.created!.lastName,
      );
      if (c != null) {
        throw PlayerExistsException(p.created!.fullName, c.teamName);
      }
    }

    // Se parte de cero: fuera la convocatoria, los tramos (en cascada) y
    // los eventos anteriores.
    await (_db.delete(
      _db.matchEvents,
    )..where((t) => t.matchId.equals(matchId))).go();
    await (_db.delete(
      _db.matchPlayers,
    )..where((t) => t.matchId.equals(matchId))).go();

    // Jugador de la plantilla (o recién dado de alta) → convocatoria.
    final matchPlayerIds = <int>[];
    final stintIds = <PlannedStint, int>{};
    for (final p in plan.players) {
      final playerId =
          p.existing?.id ??
          await _db
              .into(_db.players)
              .insert(
                PlayersCompanion.insert(
                  teamId: match.teamId,
                  firstName: p.created!.firstName,
                  lastName: Value(p.created!.lastName),
                  defaultNumber: p.created!.defaultNumber,
                ),
              );
      final mpId = await _db
          .into(_db.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: matchId,
              playerId: playerId,
              // El dorsal solo se guarda si ese día fue distinto del habitual.
              matchNumber: Value(
                p.number == p.player.defaultNumber ? null : p.number,
              ),
              role: Value(p.role.name),
              sentOff: Value(p.sentOff),
              yellowCount: Value(p.yellowCount),
            ),
          );
      matchPlayerIds.add(mpId);
      for (final s in p.stints) {
        stintIds[s] = await _db
            .into(_db.playerStints)
            .insert(
              PlayerStintsCompanion.insert(
                matchPlayerId: mpId,
                enterSecond: s.enter,
                exitSecond: Value(s.exit),
                period: Value(s.period),
                closedByPeriod: Value(s.closedByPeriod),
              ),
            );
      }
    }

    for (final e in plan.events) {
      await _db
          .into(_db.matchEvents)
          .insert(
            MatchEventsCompanion.insert(
              matchId: matchId,
              type: e.type.name,
              second: e.second,
              period: Value(e.period),
              matchPlayer1Id: Value(
                e.player1 == null ? null : matchPlayerIds[e.player1!],
              ),
              matchPlayer2Id: Value(
                e.player2 == null ? null : matchPlayerIds[e.player2!],
              ),
              stintOutId: Value(stintIds[e.stintOut]),
              stintInId: Value(stintIds[e.stintIn]),
            ),
          );
    }

    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      MatchesCompanion(
        status: const Value('finished'),
        currentPeriod: const Value(0),
        finishedAt: Value(match.finishedAt ?? match.date),
        playersOnField: Value(plan.config.playersOnField),
        numPeriods: Value(plan.config.numPeriods),
        periodMinutes: Value(plan.config.periodMinutes),
        importedOurScore: Value(plan.ourScore),
        importedRivalScore: Value(plan.rivalScore),
      ),
    );
  });

  @override
  Future<void> deleteMatch(int id) =>
      (_db.delete(_db.matches)..where((t) => t.id.equals(id))).go();
}
