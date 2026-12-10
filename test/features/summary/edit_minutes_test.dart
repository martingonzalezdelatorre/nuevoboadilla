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

  testWidgets('en el resumen se pueden corregir los minutos de un jugador', (
    tester,
  ) async {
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
    late int matchId;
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
      matchId = await matches.saveSetup(
        setup.match.copyWith(
          opponent: 'Rival FC',
          config: const MatchConfig(playersOnField: 1),
        ),
        [setup.entries.single.copyWith(called: true, role: PlayerRole.starter)],
      );
      final start = DateTime(2026, 11, 1, 10);
      await live.startMatch(matchId, start);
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
    appRouter.go('/teams/$teamId/matches/$matchId/summary');
    await settle();
    expect(find.textContaining('30 min'), findsOneWidget);

    // Tocar al jugador abre sus tramos.
    await tester.tap(find.textContaining('Leo'));
    await settle();
    expect(find.text('Minutos de Leo'), findsOneWidget);

    // Una salida que no es posterior a la entrada no se guarda.
    final exit = find.widgetWithText(TextField, 'Sale (min)');
    await tester.enterText(exit, '0');
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await settle();
    expect(find.textContaining('Minutos no válidos'), findsOneWidget);
    expect(find.text('Minutos de Leo'), findsOneWidget);

    // Con una salida válida se guarda y el total cambia.
    await tester.enterText(exit, '20');
    await tester.pump();
    expect(find.text('20 min'), findsOneWidget); // total del diálogo
    await tester.tap(find.text('Guardar'));
    await settle();
    expect(find.text('Minutos de Leo'), findsNothing);
    expect(find.textContaining('20 min'), findsOneWidget);
    expect(find.textContaining('30 min'), findsNothing);

    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
