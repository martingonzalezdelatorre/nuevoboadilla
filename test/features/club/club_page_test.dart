import 'dart:convert';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'dart:typed_data';

import 'package:banquillo/app/app.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/club/presentation/club_crest.dart';
import 'package:banquillo/features/club/presentation/providers.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// PNG de 1x1 píxel: sirve de escudo de prueba.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  test('el escudo se guarda, se lee y se quita', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftClubRepository(db);
    expect(await repo.watchClubCrest().first, isNull);
    await repo.setClubCrest(_png);
    expect(await repo.watchClubCrest().first, _png);
    await repo.setClubCrest(null);
    expect(await repo.watchClubCrest().first, isNull);
  });

  group('vista del club', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<AppDatabase> mount(WidgetTester tester, {Uint8List? pick}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late AppDatabase db;
      await tester.runAsync(() async {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        await DriftClubRepository(db).setClubName('CD Boadilla');
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            loginAvailableProvider.overrideWithValue(false),
            crestPickerProvider.overrideWithValue(() async => pick),
          ],
          child: const BanquilloApp(),
        ),
      );
      appRouter.go('/settings');
      await settle(tester);
      // El club está en su pestaña.
      await tester.tap(find.text('Club'));
      await settle(tester);
      return db;
    }

    Future<void> close(WidgetTester tester, AppDatabase db) async {
      appRouter.go('/');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    }

    String path() => appRouter.routerDelegate.currentConfiguration.uri.path;

    testWidgets('cancelar vuelve a Ajustes sin errores ni cambios', (
      tester,
    ) async {
      final db = await mount(tester);
      await tester.tap(find.text('CD Boadilla'));
      await settle(tester);
      expect(path(), '/settings/club');

      await tester.enterText(find.byType(TextFormField), 'Otro nombre');
      await tester.tap(find.text('Cancelar'));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(path(), '/settings');
      expect(find.text('CD Boadilla'), findsOneWidget);
      expect(find.text('Otro nombre'), findsNothing);
      await close(tester, db);
    });

    testWidgets('guarda el nombre y el escudo elegidos', (tester) async {
      final db = await mount(tester, pick: _png);
      await tester.tap(find.text('CD Boadilla'));
      await settle(tester);

      await tester.tap(find.text('Elegir escudo'));
      await settle(tester);
      expect(find.text('Cambiar escudo'), findsOneWidget);
      expect(find.text('Quitar escudo'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '  Boadilla   FC ');
      await tester.tap(find.text('Guardar'));
      await settle(tester);

      expect(path(), '/settings');
      expect(find.text('Boadilla FC'), findsOneWidget);
      final saved = await tester.runAsync(
        () => DriftClubRepository(db).watchClubCrest().first,
      );
      expect(saved, _png);
      // La tarjeta de Ajustes muestra ya el escudo.
      expect(tester.widget<ClubCrest>(find.byType(ClubCrest)).bytes, _png);
      await close(tester, db);
    });

    testWidgets('no deja guardar un nombre vacío', (tester) async {
      final db = await mount(tester);
      await tester.tap(find.text('CD Boadilla'));
      await settle(tester);
      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text('Campo obligatorio'), findsOneWidget);
      expect(path(), '/settings/club');
      await close(tester, db);
    });
  });
}
