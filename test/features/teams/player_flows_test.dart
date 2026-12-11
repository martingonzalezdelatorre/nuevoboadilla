import 'package:banquillo/app/app.dart';
import 'package:banquillo/app/design/bq_theme.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider, syncRoleProvider;
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:banquillo/features/teams/presentation/player_form_dialog.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:banquillo/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> teardown(WidgetTester tester, AppDatabase db) async {
    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  testWidgets('importar una lista omite a quien ya está en otro equipo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late AppDatabase db;
    late DriftTeamRepository repo;
    late int a;
    late int b;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName('CD Prueba');
      repo = DriftTeamRepository(db);
      a = await repo.saveTeam(const d.Team(name: 'Infantil A'));
      b = await repo.saveTeam(const d.Team(name: 'Infantil B'));
      await repo.savePlayer(
        d.Player(
          teamId: a,
          firstName: 'Leo',
          lastName: 'Gil',
          defaultNumber: 9,
        ),
      );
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
    appRouter.go('/teams/$b');
    await settle(tester);

    final importButton = find.widgetWithText(OutlinedButton, 'Importar lista');
    await tester.ensureVisible(importButton);
    await tester.pump();
    await tester.tap(importButton);
    await settle(tester);
    await tester.enterText(
      find.byType(TextField),
      'GIL, LEO\nRUIZ, ANA\nSANZ, MARIO',
    );
    await settle(tester);

    expect(
      find.text('Leo Gil: ya está en el equipo Infantil A, no se importa'),
      findsOneWidget,
    );
    // Solo se importan los otros dos.
    await tester.tap(find.widgetWithText(FilledButton, 'Importar 2'));
    await settle(tester);
    final players = (await tester.runAsync(() => repo.watchPlayers(b).first))!;
    expect(players.map((p) => p.fullName), ['Ana Ruiz', 'Mario Sanz']);

    await teardown(tester, db);
  });

  testWidgets('el formulario avisa si el jugador ya está en otro equipo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late AppDatabase db;
    late DriftTeamRepository repo;
    late int b;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = DriftTeamRepository(db);
      final a = await repo.saveTeam(const d.Team(name: 'Infantil A'));
      b = await repo.saveTeam(const d.Team(name: 'Infantil B'));
      await repo.savePlayer(
        d.Player(
          teamId: a,
          firstName: 'Leo',
          lastName: 'Gil',
          defaultNumber: 9,
        ),
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: BqTheme.light,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPlayerForm(context, teamId: b),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await settle(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'leo');
    await tester.enterText(fields.at(1), 'GIL');
    // Ficha federativa: fecha de nacimiento y código (después del apellido).
    expect(find.text('Fecha de nacimiento'), findsOneWidget);
    await tester.enterText(fields.at(2), 'ABC1');
    await tester.enterText(fields.at(3), '7');
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    expect(
      find.text('leo GIL ya está dado de alta en el equipo Infantil A'),
      findsOneWidget,
    );
    expect((await tester.runAsync(() => repo.watchPlayers(b).first))!, isEmpty);

    // Con otro nombre se guarda, con el código de jugador.
    await tester.enterText(fields.at(1), 'Ruiz');
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    final saved = (await tester.runAsync(() => repo.watchPlayers(b).first))!;
    expect(saved.single.fullName, 'leo Ruiz');
    expect(saved.single.playerCode, 'ABC1');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  for (final role in ['trainer', 'coordinator']) {
    testWidgets('rol $role en Equipos', (tester) async {
      tester.view.physicalSize = const Size(600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final trainer = role == 'trainer';

      late AppDatabase db;
      await tester.runAsync(() async {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        await DriftClubRepository(db).setClubName('CD Prueba');
        await DriftTeamRepository(
          db,
        ).saveTeam(const d.Team(name: 'Infantil A', category: 'Infantil'));
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            loginAvailableProvider.overrideWithValue(false),
            syncRoleProvider.overrideWith((ref) => Stream.value(role)),
          ],
          child: const BanquilloApp(),
        ),
      );
      appRouter.go('/teams');
      await settle(tester);

      expect(find.text('Infantil A'), findsWidgets);
      expect(find.text('Nuevo equipo'), trainer ? findsNothing : findsWidgets);
      expect(
        find.byTooltip('Acciones de Infantil A'),
        trainer ? findsNothing : findsOneWidget,
      );

      // El formulario de equipo tampoco se abre para un entrenador.
      appRouter.go('/teams/new');
      await settle(tester);
      expect(
        find.textContaining('no permite crear ni editar equipos'),
        trainer ? findsOneWidget : findsNothing,
      );

      await teardown(tester, db);
    });
  }
}
