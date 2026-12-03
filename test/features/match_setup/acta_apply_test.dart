import 'dart:io';

import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/acta_import.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/stats/domain/season_stats.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Aplicar un acta a un partido ya jugado que se importó del calendario.
void main() {
  late AppDatabase db;
  late DriftMatchRepository matches;
  late DriftLiveRepository live;
  late DriftTeamRepository teams;
  late int teamId;
  late int matchId;

  final juvenil = parseFederationActa(
    File('test/fixtures/rffm_acta_juvenil.html').readAsStringSync(),
  )!;
  final infantil = parseFederationActa(
    File('test/fixtures/rffm_acta_infantil.html').readAsStringSync(),
  )!;

  ActaImportPlan planFor(Acta acta, List<d.Player> roster) => buildActaPlan(
    acta: acta,
    ourIsHome: true,
    teamId: teamId,
    roster: roster,
    rules: ActaRules.forActa(
      competition: acta.competition,
      hasSubs: acta.home.subs.isNotEmpty,
      fallback: const MatchConfig(),
    ),
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    matches = DriftMatchRepository(db);
    live = DriftLiveRepository(db);
    teams = DriftTeamRepository(db);
    teamId = await teams.saveTeam(const d.Team(name: 'Juvenil H'));
    await teams.savePlayer(
      d.Player(
        teamId: teamId,
        firstName: 'Matias',
        lastName: 'Morales Cáceres',
        defaultNumber: 2,
      ),
    );
    // Partido jugado importado del calendario: solo trae el resultado.
    await matches.addMatches([
      MatchInfo(
        teamId: teamId,
        opponent: 'C.D. Newman',
        date: DateTime(2026, 11, 29, 13, 40),
        status: MatchStatus.finished,
        importedOurScore: 3,
        importedRivalScore: 9,
      ),
    ]);
    matchId = (await matches.watchMatches(teamId).first).single.id!;
  });
  tearDown(() => db.close());

  test('guarda convocatoria, minutos, goles y cambios del acta', () async {
    final roster = await teams.watchPlayers(teamId).first;
    await matches.applyActa(matchId, planFor(juvenil, roster));

    final m = await live.load(matchId);
    expect(m.info.status, MatchStatus.finished);
    expect(m.info.config.periodMinutes, 45);
    expect((m.ourScore, m.rivalScore), (3, 9));
    expect(m.players, hasLength(14));

    // Matías ya estaba en la plantilla: se reutiliza, no se duplica.
    final players = await teams.watchPlayers(teamId).first;
    expect(players, hasLength(14));
    expect(players.where((p) => p.firstName == 'Matias'), hasLength(1));

    int minutes(int number) =>
        m.players.firstWhere((p) => p.number == number).playedSeconds(0) ~/ 60;
    expect(minutes(25), 90);
    expect(minutes(2), 45);
    expect(minutes(14), 52);
    expect(minutes(9), 38);

    expect(m.events.where((e) => e.type == EventType.goal), hasLength(3));
    expect(
      m.events.where((e) => e.type == EventType.opponentGoal),
      hasLength(9),
    );
    final subs = m.events.where((e) => e.type == EventType.substitution);
    expect(subs, hasLength(3));
    // Los cambios enlazan con tramos que existen.
    final stintIds = {
      for (final p in m.players)
        for (final s in p.stints) s.id,
    };
    for (final s in subs) {
      expect(stintIds, containsAll([s.stintOutId, s.stintInId]));
    }
  });

  test('las estadísticas de la temporada suman esos minutos', () async {
    final roster = await teams.watchPlayers(teamId).first;
    await matches.applyActa(matchId, planFor(juvenil, roster));

    final all = await teams.watchPlayers(teamId).first;
    final stats = SeasonStatsCalculator.compute(all, [
      await live.load(matchId),
    ]);
    final portero = stats.firstWhere((s) => s.player.defaultNumber == 25);
    expect(portero.minutes, 90);
    expect(portero.starts, 1);
    final gol = stats.firstWhere((s) => s.player.defaultNumber == 12);
    expect(gol.goals, 1);
  });

  test('importar otra vez sustituye lo anterior, sin duplicar nada', () async {
    var roster = await teams.watchPlayers(teamId).first;
    await matches.applyActa(matchId, planFor(juvenil, roster));
    roster = await teams.watchPlayers(teamId).first;
    await matches.applyActa(matchId, planFor(juvenil, roster));

    final m = await live.load(matchId);
    expect(m.players, hasLength(14));
    expect(m.events.where((e) => e.type == EventType.goal), hasLength(3));
    expect(await teams.watchPlayers(teamId).first, hasLength(14));
  });

  test('un acta infantil da 25 minutos a los suplentes', () async {
    await matches.applyActa(matchId, planFor(infantil, const []));
    final m = await live.load(matchId);
    expect(m.players, hasLength(16));
    for (final p in m.players) {
      expect(
        p.playedSeconds(0) ~/ 60,
        p.role == PlayerRole.starter ? 70 : 25,
        reason: p.player.fullName,
      );
    }
    expect((m.ourScore, m.rivalScore), (2, 0));
  });

  test('un partido en juego no admite acta', () async {
    await db.customStatement("UPDATE matches SET status = 'inProgress'");
    expect(
      () => matches.applyActa(matchId, planFor(juvenil, const [])),
      throwsStateError,
    );
  });
}
