import 'package:banquillo/app/app.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'package:banquillo/app/main_shell.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/club/domain/club_repository.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  group('nombre del club', () {
    test('limpia espacios', () {
      expect(cleanClubName('  CD   Boadilla  '), 'CD Boadilla');
    });

    test('normaliza para comparar', () {
      expect(
        normalizeClubName('C.D. Boadilla'),
        normalizeClubName('cd  BOADILLA'),
      );
      expect(normalizeClubName('Atlético Peñalara'), 'atletico penalara');
    });

    test('se guarda, se actualiza y se limpia', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftClubRepository(db);
      expect(await repo.watchClubName().first, isNull);
      await repo.setClubName('  CD   Boadilla ');
      expect(await repo.watchClubName().first, 'CD Boadilla');
      await repo.setClubName('Boadilla FC');
      expect(await repo.watchClubName().first, 'Boadilla FC');
    });
  });

  group('pantalla inicial', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<AppDatabase> mount(WidgetTester tester, {String? club}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late AppDatabase db;
      await tester.runAsync(() async {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        if (club != null) await DriftClubRepository(db).setClubName(club);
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
      appRouter.go('/');
      await settle(tester);
      return db;
    }

    Future<void> close(WidgetTester tester, AppDatabase db) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    }

    testWidgets('sin club pide el nombre y lo guarda', (tester) async {
      final db = await mount(tester);
      expect(find.text('Introduzca Nombre del Club'), findsOneWidget);
      expect(find.text('Ajustes'), findsNothing);

      // Vacío: no deja continuar.
      await tester.tap(find.text('Continuar'));
      await tester.pump();
      expect(find.text('Campo obligatorio'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), ' CD  Boadilla ');
      await tester.tap(find.text('Continuar'));
      await settle(tester);
      expect(find.text('Introduzca Nombre del Club'), findsNothing);
      // Menú principal: la pestaña del menú inferior (los accesos de la portada van en una fila deslizable).
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      final saved = await tester.runAsync(
        () => DriftClubRepository(db).watchClubName().first,
      );
      expect(saved, 'CD Boadilla');
      await close(tester, db);
    });

    testWidgets('con club guardado entra directo a la app', (tester) async {
      final db = await mount(tester, club: 'CD Boadilla');
      expect(find.text('Introduzca Nombre del Club'), findsNothing);
      expect(find.text('Ajustes'), findsOneWidget);
      await close(tester, db);
    });

    testWidgets('el menú inferior navega entre sus 4 pestañas', (tester) async {
      final db = await mount(tester, club: 'CD Boadilla');
      final bar = find.byType(NavigationBar);
      for (final label in ['Inicio', 'Partido', 'Estadísticas', 'Ajustes']) {
        expect(
          find.descendant(of: bar, matching: find.text(label)),
          findsOneWidget,
        );
      }

      Future<void> tap(String label, String path) async {
        await tester.tap(find.descendant(of: bar, matching: find.text(label)));
        await settle(tester);
        expect(
          appRouter.routerDelegate.currentConfiguration.uri.path,
          path,
          reason: label,
        );
        expect(bar, findsOneWidget);
      }

      await tap('Partido', '/match');
      await tap('Estadísticas', '/stats');
      await tap('Ajustes', '/settings');
      await tap('Inicio', '/');

      // La barra no desaparece al salir de las 4 pestañas.
      appRouter.go('/teams');
      await settle(tester);
      expect(bar, findsOneWidget);
      expect(tabIndexFor('/teams'), 0);
      expect(tabIndexFor('/matches'), 1);
      expect(tabIndexFor('/teams/1/matches/2/live'), 1);
      expect(tabIndexFor('/teams/1/stats'), 2);
      expect(tabIndexFor('/settings'), 3);
      await close(tester, db);
    });
  });
}
