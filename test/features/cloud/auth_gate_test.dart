import 'dart:async';

import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/core/sync/cloud.dart';
import 'package:banquillo/core/sync/sync_remote.dart';
import 'package:banquillo/features/cloud/presentation/auth_gate.dart';
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/sync/fake_sync_remote.dart';

/// Nube falsa: la sesión y los clubes los controla el test.
class FakeCloud implements CloudAuth {
  FakeCloud({this.clubs = const []});

  final _user = StreamController<String?>.broadcast();
  String? _uid;
  List<ClubMembership> clubs;
  final fakeRemote = FakeSyncRemote();
  final created = <String>[];
  bool failSignIn = false;

  @override
  bool get configured => true;
  @override
  Stream<String?> watchUserId() async* {
    yield _uid;
    yield* _user.stream;
  }

  @override
  String? get userId => _uid;
  @override
  String? get userEmail => _uid == null ? null : 'entrenador@club.test';

  @override
  Future<void> signIn(String email, String password) async {
    if (failSignIn) throw Exception('Invalid login credentials');
    _uid = 'user-1';
    _user.add(_uid);
  }

  @override
  Future<bool> signUp(String email, String password) async => true;

  @override
  Future<void> signOut() async {
    _uid = null;
    _user.add(null);
  }

  @override
  Future<List<ClubMembership>> memberships() async => clubs;

  @override
  Future<String> createClub(String name) async {
    created.add(name);
    clubs = [ClubMembership(clubId: 'club-new', name: name, role: 'admin')];
    return 'club-new';
  }

  @override
  SyncRemote get remote => fakeRemote;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late AppDatabase db;

  Future<void> mount(WidgetTester tester, CloudAuth cloud) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          cloudProvider.overrideWithValue(cloud),
        ],
        child: const MaterialApp(
          home: AuthGate(child: Scaffold(body: Text('DENTRO'))),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    // Desmonta para que se cancelen los temporizadores de la sincronización.
    // La base en memoria no se cierra: cerrar con el reloj falso aún en marcha
    // deja `close()` esperando a un temporizador que nadie avanza.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('sin nube configurada la app entra directa', (tester) async {
    await mount(tester, const NoCloud());
    expect(find.text('DENTRO'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsNothing);
    await unmount(tester);
  });

  testWidgets('sin sesión pide iniciar sesión y valida el formulario', (
    tester,
  ) async {
    await mount(tester, FakeCloud());
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('DENTRO'), findsNothing);

    await tester.tap(find.text('Entrar'));
    await settle(tester);
    expect(find.text('Escribe un correo válido'), findsOneWidget);
    expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('credenciales incorrectas muestran el error en español', (
    tester,
  ) async {
    await mount(tester, FakeCloud()..failSignIn = true);
    await tester.enterText(find.byType(TextFormField).first, 'a@b.es');
    await tester.enterText(find.byType(TextFormField).last, 'secreto1');
    await tester.tap(find.text('Entrar'));
    await settle(tester);
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('entrar, elegir club, primera sincronización y dentro', (
    tester,
  ) async {
    final cloud = FakeCloud(
      clubs: const [
        ClubMembership(clubId: 'club-1', name: 'CD Boadilla', role: 'coach'),
      ],
    );
    cloud.fakeRemote.club = {'name': 'CD Boadilla', 'crest': null};
    await mount(tester, cloud);

    await tester.enterText(find.byType(TextFormField).first, 'a@b.es');
    await tester.enterText(find.byType(TextFormField).last, 'secreto1');
    await tester.tap(find.text('Entrar'));
    await settle(tester);

    // Elige club (entrenador).
    expect(find.text('Elige tu club'), findsOneWidget);
    expect(find.text('CD Boadilla'), findsOneWidget);
    expect(find.text('Entrenador'), findsOneWidget);
    await tester.tap(find.text('CD Boadilla'));
    await settle(tester);

    expect(find.text('DENTRO'), findsOneWidget);
    // La primera sincronización bajó el nombre del club a la base local.
    final name = await tester.runAsync(
      () => db
          .customSelect("SELECT value FROM app_settings WHERE \"key\"='club_name'")
          .getSingle(),
    );
    expect(name!.read<String>('value'), 'CD Boadilla');
    await unmount(tester);
  });

  testWidgets('sin clubes se explica y se puede crear uno', (tester) async {
    final cloud = FakeCloud();
    await mount(tester, cloud);
    await tester.enterText(find.byType(TextFormField).first, 'a@b.es');
    await tester.enterText(find.byType(TextFormField).last, 'secreto1');
    await tester.tap(find.text('Entrar'));
    await settle(tester);

    expect(find.textContaining('Todavía no perteneces'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Nuevo CF');
    await tester.tap(find.text('Crear club'));
    await settle(tester);

    expect(cloud.created, ['Nuevo CF']);
    expect(find.text('DENTRO'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('al cambiar de cuenta pide confirmar el borrado local', (
    tester,
  ) async {
    final cloud = FakeCloud(
      clubs: const [
        ClubMembership(clubId: 'club-1', name: 'Club 1', role: 'admin'),
      ],
    );
    await mount(tester, cloud);
    // Dispositivo ya enlazado con otro usuario y con datos locales.
    await tester.runAsync(() async {
      await db.customStatement(
        "INSERT INTO sync_meta(key,value) VALUES ('bound_user','otro'),('bound_club','club-x'),('first_sync_done','1')",
      );
      await db.customStatement("INSERT INTO teams(name) VALUES ('Del otro')");
    });
    // Se reconstruye el árbol para que el gate lea el enlace guardado.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          cloudProvider.overrideWithValue(cloud),
        ],
        child: const MaterialApp(
          home: AuthGate(child: Scaffold(body: Text('DENTRO'))),
        ),
      ),
    );
    await tester.runAsync(() => cloud.signIn('a@b.es', 'secreto1'));
    await settle(tester);

    expect(find.text('Elige tu club'), findsOneWidget);
    await tester.tap(find.text('Club 1'));
    await settle(tester);
    expect(find.text('Cambiar de cuenta'), findsOneWidget);

    await tester.tap(find.text('Borrar y continuar'));
    await settle(tester);
    expect(find.text('DENTRO'), findsOneWidget);
    final n = await tester.runAsync(
      () => db.customSelect("SELECT COUNT(*) n FROM teams WHERE name='Del otro'").getSingle(),
    );
    expect(n!.read<int>('n'), 0);
    await unmount(tester);
  });
}
