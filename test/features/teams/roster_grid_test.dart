import 'package:banquillo/app/app.dart';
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

/// Columnas de tarjetas de jugador según el ancho del dispositivo.
void main() {
  setUpAll(() => initializeDateFormatting('es'));

  const cases = {
    'móvil': (Size(360, 640), 1.0, 2),
    'móvil con letra grande': (Size(360, 640), 2.0, 2),
    'tablet vertical': (Size(834, 1210), 1.0, 4),
    // 1366 menos el menú lateral.
    'escritorio': (Size(1366, 768), 1.0, 6),
  };

  for (final MapEntry(key: name, value: (size, scale, columns))
      in cases.entries) {
    testWidgets('$name: $columns columnas sin desbordar', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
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
        final repo = DriftTeamRepository(db);
        teamId = await repo.saveTeam(const d.Team(name: 'Infantil A'));
        await repo.addPlayers([
          for (var i = 1; i <= 16; i++)
            d.Player(
              teamId: teamId,
              firstName: 'Guillermo Alejandro',
              lastName: 'Villafranca Perez',
              defaultNumber: i,
              position: 'Centrocampista',
              active: i != 2,
            ),
        ]);
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const BanquilloApp(),
        ),
      );
      appRouter.go('/teams/$teamId');
      await settle();

      // Tarjetas que comparten la primera fila.
      final cards = find.byType(Card);
      final top = tester.getTopLeft(cards.first).dy;
      final firstRow = [
        for (var i = 0; i < cards.evaluate().length; i++)
          if (tester.getTopLeft(cards.at(i)).dy == top) i,
      ];
      expect(firstRow.length, columns);
      expect(tester.takeException(), isNull);

      appRouter.go('/');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }
}
