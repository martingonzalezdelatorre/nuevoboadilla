import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/auth/presentation/login_gate.dart';
import 'package:banquillo/features/sync/data/api_client.dart';
import 'package:banquillo/features/sync/presentation/providers.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));

  Future<void> pump(WidgetTester t, {bool available = true}) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          loginAvailableProvider.overrideWithValue(available),
        ],
        child: const MaterialApp(home: LoginGate(child: Text('dentro'))),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 1));
    await db.close();
  }

  testWidgets('sin servidor no hay login', (t) async {
    await pump(t, available: false);
    expect(find.text('dentro'), findsOneWidget);
    await close(t);
  });

  testWidgets('lo primero es el login y no deja pasar sin cuenta', (t) async {
    await pump(t);
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('dentro'), findsNothing);
    expect(find.text('Continuar sin cuenta'), findsNothing);
    expect(find.text('¿Has olvidado la contraseña?'), findsOneWidget);
    expect(
      find.text('¿Tu club no está dado de alta? Regístralo'),
      findsOneWidget,
    );
    await close(t);
  });

  testWidgets('el registro pide el club y los datos del usuario', (t) async {
    await pump(t);
    await t.ensureVisible(
      find.text('¿Tu club no está dado de alta? Regístralo'),
    );
    await t.tap(find.text('¿Tu club no está dado de alta? Regístralo'));
    await t.pumpAndSettle();
    expect(find.text('Registra tu club'), findsOneWidget);
    expect(find.text('Nombre del club'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    await t.ensureVisible(find.text('Enviar solicitud'));
    await t.tap(find.text('Enviar solicitud'));
    await t.pumpAndSettle();
    expect(find.text('Obligatorio'), findsWidgets);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('con sesión guardada entra; caducar el token no lo tapa', (
    t,
  ) async {
    await t.runAsync(
      () => ApiClient(db).setSetting(ApiClient.kClubName, 'CD Prueba'),
    );
    await pump(t);
    expect(find.text('dentro'), findsOneWidget);
    await close(t);
  });

  testWidgets('cerrar la sesión vuelve a pedir el login', (t) async {
    await t.runAsync(() async {
      await ApiClient(db).setSetting(ApiClient.kClubName, 'CD Prueba');
      await ApiClient(db).signOut();
    });
    await pump(t);
    expect(find.text('Bienvenido'), findsOneWidget);
    await close(t);
  });

  for (final size in const [
    Size(360, 640),
    Size(390, 844),
    Size(844, 390),
    Size(820, 1180),
    Size(1366, 768),
  ]) {
    testWidgets('el login no se desborda en $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await pump(t);
      // Con los avisos de validación, que alargan el formulario.
      await t.ensureVisible(find.text('Iniciar sesión'));
      await t.tap(find.text('Iniciar sesión'));
      await t.pumpAndSettle();
      expect(find.text('Introduce un correo válido'), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }
}
