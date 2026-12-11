import 'dart:io';
import 'package:banquillo/app/design/bq_button.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;

import 'package:banquillo/app/app.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('importa el acta pegada en un partido ya jugado', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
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

    // El portapapeles trae la página del acta.
    final page = File(
      'test/fixtures/rffm_acta_juvenil.html',
    ).readAsStringSync();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, dynamic>{'text': page}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    late AppDatabase db;
    late int teamId;
    late int matchId;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName('C.D. Nuevo Boadilla');
      teamId = await DriftTeamRepository(
        db,
      ).saveTeam(const d.Team(name: 'Juvenil H', category: 'Juvenil'));
      await DriftMatchRepository(db).addMatches([
        MatchInfo(
          teamId: teamId,
          opponent: 'C.D. Newman',
          date: DateTime(2026, 11, 29, 13, 40),
          isHome: false, // el calendario manda, pero el rival decide
          status: MatchStatus.finished,
          importedOurScore: 3,
          importedRivalScore: 9,
        ),
      ]);
      matchId = (await DriftMatchRepository(
        db,
      ).watchMatches(teamId).first).single.id!;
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
    // El botón está dentro del partido: en su resumen.
    appRouter.go('/teams/$teamId/matches/$matchId/summary');
    await settle();

    await tester.tap(find.byTooltip('Importar acta'));
    await settle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Pegar'));
    await settle();

    // Vista previa: resultado, equipo propio detectado por el rival, reglas y
    // minutos por jugador.
    expect(
      find.text("C.D. NUEVO BOADILLA 'H' 3 - 9 C.D. NEWMAN"),
      findsOneWidget,
    );
    expect(find.text("Tu equipo: C.D. NUEVO BOADILLA 'H'"), findsOneWidget);
    expect(
      find.text('Minutos según los cambios del acta · 2 × 45 min'),
      findsOneWidget,
    );
    expect(find.text('Pablo Monreal Roberto'), findsOneWidget);
    expect(find.text("38'"), findsOneWidget); // Óscar, entra en el 52'

    Future<int> savedPlayers() async {
      late int n;
      await tester.runAsync(() async {
        n = (await DriftLiveRepository(db).load(matchId)).players.length;
      });
      return n;
    }

    await tester.tap(find.widgetWithText(FilledButton, 'Importar acta'));
    await settle();
    // El diálogo se ha cerrado y el acta queda pendiente: aún no se guarda.
    expect(find.text("Tu equipo: C.D. NUEVO BOADILLA 'H'"), findsNothing);
    expect(find.textContaining('pendiente de guardar'), findsOneWidget);
    expect(await savedPlayers(), 0);

    // Cancelar la descarta sin tocar el partido.
    await tester.tap(find.widgetWithText(BqButton, 'Cancelar'));
    await settle();
    expect(find.textContaining('pendiente de guardar'), findsNothing);
    expect(await savedPlayers(), 0);

    // Cargarla de nuevo y Guardar la persiste.
    await tester.tap(find.byTooltip('Importar acta'));
    await settle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Pegar'));
    await settle();
    await tester.tap(find.widgetWithText(FilledButton, 'Importar acta'));
    await settle();
    await tester.tap(find.widgetWithText(BqButton, 'Guardar'));
    await settle();

    late int goals;
    await tester.runAsync(() async {
      goals = (await DriftLiveRepository(db).load(matchId)).ourScore;
    });
    expect(await savedPlayers(), 14);
    expect(goals, 3);
    expect(find.textContaining('pendiente de guardar'), findsNothing);

    appRouter.go('/');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
}
