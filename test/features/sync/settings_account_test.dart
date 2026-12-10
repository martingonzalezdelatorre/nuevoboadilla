import 'package:banquillo/app/widgets/settings_layout.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/settings/presentation/settings_page.dart';
import 'package:banquillo/features/sync/data/api_client.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:banquillo/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('con sesión muestra los datos de la cuenta', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final api = ApiClient(db);
    await t.runAsync(() async {
      await api.setSetting(ApiClient.kClubName, 'CD Prueba');
      await api.setSetting(ApiClient.kUserName, 'Ana Ruiz');
      await api.setSetting(ApiClient.kEmail, 'ana@club.test');
      await api.setSetting(ApiClient.kRole, 'trainer');
    });
    await t.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('es'),
          home: SettingsPage(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Datos de la cuenta'), findsOneWidget);
    expect(find.text('ana@club.test'), findsWidgets);
    expect(find.text('AR'), findsOneWidget);
    expect(find.text('Entrenador'), findsOneWidget);
    expect(find.text('Editar nombre'), findsOneWidget);
    expect(find.text('Cambiar contraseña'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(t.takeException(), isNull);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 1));
    await t.runAsync(db.close);
  });

  test('iniciales del nombre', () {
    expect(AccountHeader.initials(' juan  díaz pérez '), 'JD');
    expect(AccountHeader.initials(''), '');
  });
}
