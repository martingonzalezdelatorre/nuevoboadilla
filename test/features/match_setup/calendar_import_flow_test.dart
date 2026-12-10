import 'package:banquillo/app/app.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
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
  detectionTests();

  testWidgets(
    'importa todos los partidos del equipo, jugados y pendientes, sin duplicar',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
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
        await DriftClubRepository(db).setClubName('CD Prueba');
        teamId = await DriftTeamRepository(
          db,
        ).saveTeam(const d.Team(name: 'Infantil M'));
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

      Future<void> paste() async {
        await tester.tap(find.byTooltip('Importar calendario'));
        await settle();
        await tester.enterText(find.byType(TextField), calendar);
        await settle();
        // Se pregunta el equipo en una ventana; el club guardado (CD Prueba)
        // no encaja con ninguno, así que salen todos.
        await tester.tap(find.widgetWithText(FilledButton, 'Elegir equipo'));
        await settle();
        expect(find.text('Tercero'), findsOneWidget);
        await tester.tap(find.text('Nuevo Boadilla').last);
        await settle();
        // Con el equipo elegido el resto del calendario deja de verse.
        expect(find.text('Calendario de Nuevo Boadilla'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      }

      appRouter.go('/matches');
      await settle();
      await paste();
      await tester.tap(find.widgetWithText(FilledButton, 'Importar 3'));
      await settle();

      final matches = (await tester.runAsync(
        () => DriftMatchRepository(db).watchMatches(teamId).first,
      ))!;
      expect(
        matches.reversed.map(
          (m) =>
              '${m.competition}|${m.opponent}|${m.isHome}|${m.date.day}|${m.date.hour}',
        ),
        [
          'Jornada 1|Otro|false|24|10',
          'Jornada 2|Moraleja|false|12|10',
          'Jornada 3|Atlantis|true|19|10',
        ],
      );

      // El jugado entra terminado y con su resultado (5 a favor, 0 en contra).
      final played = matches.reversed.first;
      expect(played.status, MatchStatus.finished);
      expect([played.importedOurScore, played.importedRivalScore], [5, 0]);
      expect(matches.reversed.last.status, MatchStatus.scheduled);

      // Pegarlo otra vez no ofrece nada nuevo.
      await paste();
      expect(find.text('Se omiten 3 ya cargados.'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Importar 0'), findsOneWidget);

      appRouter.go('/');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets("la ventana de equipo ofrece primero los del club guardado", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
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
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName("C.D. Nuevo Boadilla");
      await DriftTeamRepository(db).saveTeam(const d.Team(name: "Infantil M"));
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
    appRouter.go("/matches");
    await settle();
    await tester.tap(find.byTooltip("Importar calendario"));
    await settle();
    await tester.enterText(
      find.byType(TextField),
      // Dos equipos del club y la letra del equipo de la app («Infantil M»)
      // no distingue entre ellos: hay que preguntar.
      "JORNADA 11 (24-10-2026)\nOTRO\n-\nNUEVO BOADILLA 'A'\n"
      "JORNADA 22 (31-10-2026)\nATLANTIS\n-\nNUEVO BOADILLA 'B'\n"
      'JORNADA 33 (07-11-2026)\nTERCERO\n-\nOTRO\n',
    );
    await settle();
    await tester.tap(find.widgetWithText(FilledButton, "Elegir equipo"));
    await settle();

    expect(find.text("Equipos de C.D. Nuevo Boadilla"), findsOneWidget);
    expect(find.text("Atlantis"), findsNothing);
    expect(find.text("Tercero"), findsNothing);

    await tester.tap(find.text("Ver todos los equipos"));
    await settle();
    expect(find.text("Atlantis"), findsOneWidget);
    expect(find.text("Tercero"), findsOneWidget);

    appRouter.go("/");
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}

/// Monta la app con un club y un equipo, abre el diálogo del calendario y
/// pega el texto, para comprobar si el equipo se detecta solo.
Future<void> _openWith(
  WidgetTester tester, {
  required String club,
  required String teamName,
  required String calendar,
  required void Function(AppDatabase db) onDb,
}) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  late AppDatabase db;
  await tester.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await DriftClubRepository(db).setClubName(club);
    await DriftTeamRepository(db).saveTeam(d.Team(name: teamName));
  });
  onDb(db);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        loginAvailableProvider.overrideWithValue(false),
      ],
      child: const BanquilloApp(),
    ),
  );
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  appRouter.go('/matches');
  await settle();
  await tester.tap(find.byTooltip('Importar calendario'));
  await settle();
  await tester.enterText(find.byType(TextField), calendar);
  await settle();
  await tester.tap(find.widgetWithText(FilledButton, 'Elegir equipo'));
  await settle();
}

Future<void> _tearDown(WidgetTester tester, AppDatabase db) async {
  appRouter.go('/');
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(db.close);
}

void detectionTests() {
  testWidgets('con un solo equipo del club lo elige sin preguntar', (
    tester,
  ) async {
    late AppDatabase db;
    await _openWith(
      tester,
      club: 'C.D. Nuevo Boadilla',
      teamName: 'Infantil M',
      calendar:
          "JORNADA 11 (24-10-2026)\nOTRO\n-\nNUEVO BOADILLA 'M'\n"
          'JORNADA 22 (31-10-2026)\nATLANTIS\n-\nTERCERO\n',
      onDb: (d) => db = d,
    );
    expect(find.text('¿Cuál es tu equipo?'), findsNothing);
    expect(find.text("Calendario de Nuevo Boadilla 'M'"), findsOneWidget);
    await _tearDown(tester, db);
  });

  testWidgets('con varios del club usa la letra del equipo de la app', (
    tester,
  ) async {
    late AppDatabase db;
    await _openWith(
      tester,
      club: 'Nuevo Boadilla',
      teamName: 'Infantil B',
      calendar:
          "JORNADA 11 (24-10-2026)\nNUEVO BOADILLA 'M'\n-\nNUEVO BOADILLA 'B'\n"
          'JORNADA 22 (31-10-2026)\nATLANTIS\n-\nTERCERO\n',
      onDb: (d) => db = d,
    );
    expect(find.text('¿Cuál es tu equipo?'), findsNothing);
    expect(find.text("Calendario de Nuevo Boadilla 'B'"), findsOneWidget);
    await _tearDown(tester, db);
  });

  testWidgets('sin coincidencia con el club abre la ventana de selección', (
    tester,
  ) async {
    late AppDatabase db;
    await _openWith(
      tester,
      club: 'Otro Club',
      teamName: 'Infantil M',
      calendar:
          'JORNADA 11 (24-10-2026)\nOTRO\n-\nNUEVO BOADILLA\n'
          'JORNADA 22 (31-10-2026)\nATLANTIS\n-\nTERCERO\n',
      onDb: (d) => db = d,
    );
    expect(find.text('¿Cuál es tu equipo?'), findsOneWidget);
    expect(find.text('Atlantis'), findsOneWidget);
    await tester.tap(find.text('Atlantis'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Calendario de Atlantis'), findsOneWidget);
    await _tearDown(tester, db);
  });
}
