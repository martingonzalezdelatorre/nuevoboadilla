import 'package:banquillo/app/design/bq_theme.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/stats/domain/season_stats.dart';
import 'package:banquillo/features/stats/presentation/player_sheet.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/season.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:banquillo/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  test(
    'doble amarilla: segunda amarilla seguida de roja, no la roja directa',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final teams = DriftTeamRepository(db);
      final matches = DriftMatchRepository(db);
      final live = DriftLiveRepository(db);
      final teamId = await teams.saveTeam(const d.Team(name: 'Infantil'));
      for (var i = 1; i <= 3; i++) {
        await teams.savePlayer(
          d.Player(teamId: teamId, firstName: 'J$i', defaultNumber: i),
        );
      }
      final roster = await teams.watchPlayers(teamId).first;
      final setup = await matches.loadSetup(teamId, null);
      final id = await matches.saveSetup(
        setup.match.copyWith(
          opponent: 'Rival',
          config: const MatchConfig(playersOnField: 3),
        ),
        [
          for (final e in setup.entries)
            e.copyWith(called: true, role: PlayerRole.starter),
        ],
      );
      final t0 = DateTime(2026, 11, 1, 10);
      DateTime at(int m) => t0.add(Duration(minutes: m));
      Future<int> mp(int n) async => (await live.load(
        id,
      )).players.firstWhere((p) => p.number == n).matchPlayerId;
      await live.startMatch(id, t0);
      await live.addCard(id, await mp(1), CardType.yellow, at(5));
      await live.addCard(id, await mp(1), CardType.yellow, at(20)); // doble
      await live.addCard(id, await mp(2), CardType.red, at(10)); // directa
      await live.addCard(id, await mp(3), CardType.yellow, at(12)); // una
      await live.finishMatch(id, at(30));

      final stats = SeasonStatsCalculator.compute(roster, [
        await live.load(id),
      ]);
      final byName = {for (final s in stats) s.player.firstName: s};
      expect(byName['J1']!.doubleYellows, 1);
      expect(byName['J1']!.yellows, 2);
      expect(byName['J1']!.reds, 1);
      expect(byName['J2']!.doubleYellows, 0);
      expect(byName['J2']!.reds, 1);
      expect(byName['J3']!.doubleYellows, 0);
      expect(byName['J3']!.yellows, 1);
    },
  );

  group('ficha', () {
    const player = d.Player(
      id: 1,
      teamId: 1,
      firstName: 'Leo',
      lastName: 'Gil Ruiz',
      defaultNumber: 9,
      position: 'Delantero',
    );
    const team = d.Team(id: 1, name: 'Infantil A', category: 'Infantil');

    PlayerMatchLine line(DateTime date, {int goals = 0, int dy = 0}) => (
      match: MatchInfo(
        id: 1,
        teamId: 1,
        opponent: 'Rival ${date.month}',
        date: date,
        status: MatchStatus.finished,
      ),
      stats: PlayerSeasonStats(
        player: player,
        called: 1,
        starts: 1,
        seconds: 1800,
        goals: goals,
        yellows: dy > 0 ? 2 : 1,
        reds: dy,
        doubleYellows: dy,
      ),
      goalMinutes: const <String>[],
    );

    Future<void> pump(
      WidgetTester tester,
      Size size,
      ThemeData theme, {
      d.Player p = player,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: PlayerSheetView(
                player: p,
                team: team,
                today: DateTime(2026, 12, 1),
                lines: [
                  line(DateTime(2026, 11, 8), goals: 2, dy: 1),
                  line(DateTime(2026, 10, 4), goals: 1),
                  line(DateTime(2025, 3, 2), goals: 5),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    test('cifras de la temporada: la doble amarilla va aparte', () {
      final f = SheetFigures([
        line(DateTime(2026, 11, 8), goals: 2, dy: 1),
        line(DateTime(2026, 10, 4), goals: 1),
      ]);
      expect(f.called, 2);
      expect(f.played, 2);
      expect(f.goals, 3);
      expect(f.goalsPerMatch, 1.5);
      expect(f.doubleYellows, 1);
      expect(f.yellows, 1); // solo la amarilla suelta del otro partido
      expect(f.reds, 0); // la roja de la doble amarilla no es directa
      expect(f.minutes, 60);
      expect(SheetFigures(const []).goalsPerMatch, 0);
    });

    for (final (name, size) in [
      ('móvil', const Size(360, 800)),
      ('tablet', const Size(1024, 768)),
    ]) {
      for (final dark in [false, true]) {
        testWidgets('estructura en $name ${dark ? 'oscuro' : 'claro'}', (
          tester,
        ) async {
          await pump(tester, size, dark ? BqTheme.dark : BqTheme.light);
          expect(tester.takeException(), isNull);
          expect(find.text('FICHA DEL JUGADOR'), findsOneWidget);
          for (final s in [
            'NOMBRE',
            'EQUIPO',
            'EDAD',
            'CATEGORÍA',
            'CÓDIGO DE JUGADOR',
            'COMPETICIÓN',
            'NOMBRE DE GRUPO',
            'NOMBRE DE EQUIPO',
            'PUNTOS DE EQUIPO',
            'TEMPORADA',
            'PARTIDOS',
            'GOLES',
            'TARJETAS',
          ]) {
            expect(find.text(s), findsWidgets, reason: s);
          }
          expect(find.text('Leo Gil Ruiz'), findsOneWidget);
          // Sin fecha de nacimiento ni código: guiones.
          expect(find.text('—'), findsWidgets);
          expect(find.text('2026-2027'), findsOneWidget);
          // Solo los dos partidos de la temporada elegida.
          expect(find.text('Rival 11'), findsOneWidget);
          expect(find.text('Rival 3'), findsNothing);
          expect(find.text('Doble amarilla'), findsWidgets);
        });
      }
    }

    testWidgets('edad calculada y cambio de temporada', (tester) async {
      await pump(
        tester,
        const Size(1024, 768),
        BqTheme.light,
        p: player.copyWith(
          birthDate: DateTime(2014, 5, 20),
          playerCode: 'FED-123',
        ),
      );
      expect(find.text('12 años'), findsOneWidget);
      expect(find.text('FED-123'), findsOneWidget);

      await tester.tap(find.text('2026-2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(seasonRangeLabel(2024)).last);
      await tester.pumpAndSettle();
      expect(find.text('Rival 3'), findsOneWidget);
      expect(find.text('Rival 11'), findsNothing);
    });
  });
}
