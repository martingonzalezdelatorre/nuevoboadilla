import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_live/domain/live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/stats/domain/season_stats.dart';
import 'package:banquillo/features/summary/domain/match_summary.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftLiveRepository live;
  late DriftMatchRepository matches;
  late int teamId;
  late List<d.Player> roster;
  final t0 = DateTime(2026, 1, 1, 10);
  DateTime at(int min, [int sec = 0]) =>
      t0.add(Duration(minutes: min, seconds: sec));

  /// Crea un partido (dorsales 1..10, titulares 1..7, 7 en el campo).
  Future<int> newMatch(String rival) async {
    final setup = await matches.loadSetup(teamId, null);
    final entries = [
      for (var i = 0; i < setup.entries.length; i++)
        setup.entries[i].copyWith(
          called: true,
          role: i < 7 ? PlayerRole.starter : PlayerRole.substitute,
        ),
    ];
    return matches.saveSetup(
      setup.match.copyWith(
        opponent: rival,
        config: const MatchConfig(playersOnField: 7, periodMinutes: 35),
      ),
      entries,
    );
  }

  Future<int> mp(int matchId, int number) async => (await live.load(
    matchId,
  )).players.firstWhere((p) => p.number == number).matchPlayerId;

  /// Partido completo: 2-1 con cambios, una amarilla y una roja.
  Future<int> playFullMatch() async {
    final id = await newMatch('Rival FC');
    await live.startMatch(id, t0);
    await live.addGoal(id, await mp(id, 7), await mp(id, 2), at(12));
    await live.substitute(id, await mp(id, 3), await mp(id, 8), at(22));
    await live.addOpponentGoal(id, at(25));
    await live.addCard(id, await mp(id, 4), CardType.yellow, at(28));
    await live.endPeriod(id, at(37)); // 1.ª parte con 2 min añadidos
    await live.startNextPeriod(id, at(52));
    await live.substitute(
      id,
      await mp(id, 8),
      await mp(id, 3),
      at(52 + 5),
    ); // 3 reentra
    await live.addGoal(id, await mp(id, 3), null, at(52 + 8));
    await live.addCard(id, await mp(id, 5), CardType.red, at(52 + 20));
    await live.finishMatch(id, at(52 + 35));
    return id;
  }

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    live = DriftLiveRepository(db);
    matches = DriftMatchRepository(db);
    final teams = DriftTeamRepository(db);
    teamId = await teams.saveTeam(const d.Team(name: 'Infantil'));
    for (var i = 1; i <= 10; i++) {
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'J$i', defaultNumber: i),
      );
    }
    roster = await teams.watchPlayers(teamId).first;
  });
  tearDown(() => db.close());

  group('MatchSummary', () {
    test('resultado, goleadores, tarjetas y línea de tiempo', () async {
      final id = await playFullMatch();
      final s = MatchSummary.build(await live.load(id), 'Infantil', at(200));
      expect(s.finished, isTrue);
      expect(s.ourScore, 2);
      expect(s.rivalScore, 1);
      expect(s.resultText, '2 - 1'); // local: nosotros
      expect(s.scorers.map((x) => '${x.number}:${x.minutes}'), [
        "7:[12']",
        "3:[43']",
      ]); // 52 + 8 -> 60 min de reloj = 35 + 8 = 43'
      expect(s.cards.map((c) => '${c.number}${c.red ? 'R' : 'A'}'), [
        '4A',
        '5R',
      ]);
      expect(s.timeline.length, 7);
      expect(s.timeline.first.type, EventType.goal);
      expect(s.timeline.first.other, '2 J2'); // asistencia
    });

    test('visitante: el marcador muestra primero al local (rival)', () async {
      final id = await playFullMatch();
      await (db.update(
        db.matches,
      )..where((m) => m.id.equals(id))).write(const MatchesCompanion());
      final l = await live.load(id);
      final away = LiveMatch(
        info: MatchInfo(
          teamId: teamId,
          opponent: 'Rival FC',
          date: l.info.date,
          isHome: false,
          status: MatchStatus.finished,
          config: l.info.config,
        ),
        clock: l.clock,
        players: l.players,
        events: l.events,
      );
      final s = MatchSummary.build(away, 'Infantil', at(200));
      expect(s.resultText, '1 - 2');
      expect(s.homeName, 'Rival FC');
    });

    test(
      'tabla de minutos: tramos y suma, con reentrada y tiempo añadido',
      () async {
        final id = await playFullMatch();
        final s = MatchSummary.build(await live.load(id), 'Infantil', at(200));
        PlayerMinutes row(int n) => s.rows.firstWhere((r) => r.number == n);

        // Dorsal 1: todo el partido: 37 min reales + 35 min = 72.
        expect(row(1).minutes, 72);
        expect(row(1).stints.map((t) => "${t.enter}-${t.exit}"), [
          "0'-35+2'",
          "35'-70'",
        ]);
        expect(row(1).starter, isTrue);

        // Dorsal 3: sale a los 22', reentra en la 2.ª parte (5 min -> 40').
        // 22 + (35 - 5) = 52 minutos.
        expect(row(3).minutes, 52);
        expect(row(3).stints.length, 2);

        // Dorsal 8: entra 22' - sale en el 2.º tiempo; 15 min (22'-37') + 5.
        expect(row(8).minutes, 20);
        expect(row(8).starter, isFalse);

        // Goles, asistencias y tarjetas por jugador.
        expect(row(7).goals, 1);
        expect(row(2).assists, 1);
        expect(row(4).yellows, 1);
        expect(row(5).red, isTrue);
        // El expulsado (60-15=... roja a los 20' de la 2.ª): 37 + 20 = 57.
        expect(row(5).minutes, 57);

        // Suplente que no jugó: 0 minutos y sin tramos.
        expect(row(10).minutes, 0);
        expect(row(10).stints, isEmpty);
      },
    );
  });

  group('SeasonStats', () {
    test(
      'acumula varios partidos terminados e ignora los no terminados',
      () async {
        await playFullMatch();
        // Segundo partido: solo empieza (no terminado): no debe contar.
        final unfinished = await newMatch('Otro');
        await live.startMatch(unfinished, t0);

        // Tercer partido corto: terminado con 1 gol del 9 tras entrar.
        final id3 = await newMatch('Tercero');
        await live.startMatch(id3, t0);
        await live.substitute(id3, await mp(id3, 1), await mp(id3, 9), at(10));
        await live.addGoal(id3, await mp(id3, 9), null, at(15));
        await live.finishMatch(id3, at(30));

        final all = [
          for (final m in await matches.watchMatches(teamId).first)
            await live.load(m.id!),
        ];
        final stats = SeasonStatsCalculator.compute(roster, all);
        d.Player byN(int n) => roster.firstWhere((p) => p.defaultNumber == n);
        PlayerSeasonStats st(int n) =>
            stats.firstWhere((s) => s.player.id == byN(n).id);

        expect(stats.length, 10);
        // Dorsal 1: partido 1 (72') + partido 3 (10' hasta su cambio) = 82.
        expect(st(1).called, 2);
        expect(st(1).starts, 2);
        expect(st(1).minutes, 82);
        expect(st(1).avgMinutes, closeTo(41.0, 0.001));
        // Dorsal 9: suplente: no jugó el 1.º (0'), jugó 20' en el 3.º.
        expect(st(9).called, 2);
        expect(st(9).starts, 0);
        expect(st(9).minutes, 20);
        expect(st(9).goals, 1);
        // Dorsal 7: 1 gol; 2: 1 asistencia; 4: 1 amarilla; 5: 1 roja.
        expect(st(7).goals, 1);
        expect(st(2).assists, 1);
        expect(st(4).yellows, 1);
        expect(st(5).reds, 1);
        // El partido no terminado no cuenta (3 partidos, 2 terminados).
        expect(st(10).called, 2);
      },
    );

    test('un jugador inactivo sin partidos no aparece', () async {
      final teams = DriftTeamRepository(db);
      final inactive = await teams.savePlayer(
        d.Player(
          teamId: teamId,
          firstName: 'Baja',
          defaultNumber: 20,
          active: false,
        ),
      );
      expect(inactive, isNonZero);
      final r = await teams.watchPlayers(teamId).first;
      final stats = SeasonStatsCalculator.compute(r, []);
      expect(stats.length, 10);
    });
  });
}
