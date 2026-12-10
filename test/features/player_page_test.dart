import 'package:banquillo/app/app.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('tocar un jugador muestra sus estadísticas', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    late AppDatabase db;
    late int teamId;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName('CD Prueba');
      final teams = DriftTeamRepository(db);
      final matches = DriftMatchRepository(db);
      final live = DriftLiveRepository(db);
      teamId = await teams.saveTeam(const d.Team(name: 'Infantil A'));
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'Leo', defaultNumber: 9),
      );
      final setup = await matches.loadSetup(teamId, null);
      final matchId = await matches.saveSetup(
        setup.match.copyWith(
          opponent: 'Rival FC',
          config: const MatchConfig(playersOnField: 1),
        ),
        [setup.entries.single.copyWith(called: true, role: PlayerRole.starter)],
      );
      final start = DateTime(2026, 11, 1, 10);
      await live.startMatch(matchId, start);
      final leo = (await live.load(matchId)).players.single.matchPlayerId;
      await live.addGoal(
        matchId,
        leo,
        null,
        start.add(const Duration(minutes: 5)),
      );
      await live.finishMatch(matchId, start.add(const Duration(minutes: 30)));
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          loginAvailableProvider.overrideWithValue(false),
        ],
        child: const BanquilloApp(),
      ),
    );
    appRouter.go('/teams/$teamId');
    await settle();
    await tester.tap(find.text('Leo'));
    await settle();

    expect(find.text('Ficha del jugador'), findsOneWidget);
    expect(find.text('Rival FC'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    expect(find.textContaining('· Titular'), findsOneWidget);
    // El gol se indica con su minuto.
    expect(find.text("⚽ 5'"), findsOneWidget);

    await tester.tap(find.byTooltip('Editar jugador'));
    await settle();
    expect(find.byType(AlertDialog), findsOneWidget);

    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
