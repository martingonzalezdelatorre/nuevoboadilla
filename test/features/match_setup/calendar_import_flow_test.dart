import 'package:banquillo/app/app.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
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

  testWidgets('importa solo los pendientes del equipo y no los duplica',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    const calendar = '''
JORNADA 11 (24-10-2026)
OTRO
0 - 5
NUEVO BOADILLA
JORNADA 22 (12-12-2026)
MORALEJA
-
NUEVO BOADILLA
OTRO
-
TERCERO
JORNADA 33 (19-12-2026)
NUEVO BOADILLA
-
ATLANTIS
''';

    late AppDatabase db;
    late int teamId;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      teamId = await DriftTeamRepository(db)
          .saveTeam(const d.Team(name: 'Infantil M'));
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const BanquilloApp(),
    ));

    Future<void> paste() async {
      await tester.tap(find.byTooltip('Importar calendario'));
      await settle();
      await tester.enterText(find.byType(TextField), calendar);
      await settle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await settle();
      await tester.tap(find.text('Nuevo Boadilla').last);
      await settle();
    }

    appRouter.go('/matches');
    await settle();
    await paste();
    await tester.tap(find.widgetWithText(FilledButton, 'Importar 2'));
    await settle();

    final matches = (await tester.runAsync(
        () => DriftMatchRepository(db).watchMatches(teamId).first))!;
    expect(
        matches.reversed.map((m) =>
            '${m.competition}|${m.opponent}|${m.isHome}|${m.date.day}|${m.date.hour}'),
        ['Jornada 2|Moraleja|false|12|10', 'Jornada 3|Atlantis|true|19|10']);

    // Pegarlo otra vez no ofrece nada nuevo.
    await paste();
    expect(find.text('Se omiten 1 ya jugados y 2 ya cargados.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Importar 0'), findsOneWidget);

    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
