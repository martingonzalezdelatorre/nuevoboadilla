import 'package:banquillo/app/app.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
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

  testWidgets('pegar una lista crea los jugadores en la plantilla', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    late AppDatabase db;
    late DriftTeamRepository repo;
    late int teamId;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName('CD Prueba');
      repo = DriftTeamRepository(db);
      teamId = await repo.saveTeam(const d.Team(name: 'Infantil A'));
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

    // La cabecera del plantel empuja el botón fuera de un móvil pequeño.
    final importButton = find.widgetWithText(OutlinedButton, 'Importar lista');
    await tester.ensureVisible(importButton);
    await tester.pump();
    await tester.tap(importButton);
    await settle();
    await tester.enterText(
      find.byType(TextField),
      [for (var i = 0; i < 20; i++) 'APELLIDO$i, NOMBRE$i'].join('\n'),
    );
    await settle();
    await tester.tap(find.widgetWithText(FilledButton, 'Importar 20'));
    await settle();

    final players = (await tester.runAsync(
      () => repo.watchPlayers(teamId).first,
    ))!;
    expect(
      players.map((p) => p.defaultNumber),
      List.generate(20, (i) => i + 1),
    );
    expect(players.first.fullName, 'Nombre0 Apellido0');
    expect(find.byType(AlertDialog), findsNothing);

    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
