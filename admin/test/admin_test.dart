import 'dart:convert';
import 'dart:io';

import 'package:banquillo/app/widgets/page_frame.dart' show PageTabs;
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:banquillo/features/match_setup/domain/acta_import.dart';
import 'package:banquillo/features/stats/presentation/team_scope.dart';
import 'package:banquillo/features/teams/presentation/teams_visuals.dart'
    show TeamSectionTitle;
import 'package:banquillo_admin/app.dart';
import 'package:banquillo_admin/data/admin_repository.dart';
import 'package:banquillo_admin/data/models.dart';
import 'package:banquillo_admin/data/providers.dart';
import 'package:banquillo_admin/ui/shell.dart' show tabsFor;
import 'package:banquillo_admin/ui/team_page.dart' show TeamTab, teamTabsFor;
import 'package:banquillo_admin/ui/acta_import_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

class FakeRepo implements AdminRepository {
  FakeRepo({this.signedInAtStart = true, this.role = 'coordinator'});
  bool signedInAtStart;
  final String role;
  final clubsAsked = <String?>[];
  final teamClubsAsked = <String?>[];
  final created = <String>[];
  final approved = <String>[];
  final rejected = <String>[];

  /// Para probar con muchos equipos o partidos.
  List<Team>? teamsOverride;
  List<MatchInfo>? matchesOverride;
  final registered = <String>[];
  int? signInError;
  List<Club> extraClubs = const [];

  final actasApplied = <String>[];

  @override
  Future<void> applyActa(
    MatchInfo match, {
    required int ourScore,
    required int rivalScore,
    required List<ActaLineupEntry> lineup,
  }) async => actasApplied.add('${match.id}:$ourScore-$rivalScore');

  @override
  Future<List<Club>> listClubs() async => [
    const Club(id: 'c', name: 'CD Prueba'),
    const Club(id: 'd', name: 'CD Otro'),
    for (final c in extraClubs)
      if (!approved.contains(c.id) && !rejected.contains(c.id)) c,
  ];
  @override
  Future<void> saveTeam({
    String? id,
    required String name,
    required String category,
    String division = '',
  }) async => created.add(
    division.isEmpty
        ? 'equipo:$name|$category'
        : 'equipo:$name|$category|$division',
  );
  @override
  Future<List<Category>> listCategories() async => const [
    Category(id: 'k1', name: 'Alevín', football: 7),
    Category(id: 'k2', name: 'Infantil', football: 11),
  ];
  @override
  Future<void> saveCategory({
    String? id,
    required String name,
    required int football,
  }) async => created.add('categoria:$name|$football');
  @override
  Future<void> deleteCategory(String id) async {}
  List<RosterPlayer> roster = const [
    RosterPlayer(id: 'j1', firstName: 'Mario', lastName: 'Sanz', number: 7),
  ];
  String page = '';
  final updated = <RosterPlayer>[];
  List<StaffMember> staff = const [];
  @override
  Future<List<StaffMember>> listStaff(String teamId) async => staff;
  @override
  Future<void> saveStaff(String teamId, List<StaffMember> s) async => staff = s;
  @override
  Future<List<RosterPlayer>> listPlayers(String teamId) async => roster;

  /// Si no es null, el alta de jugadores falla como cuando ya existe en otro equipo.
  ApiException? addPlayersError;
  @override
  Future<void> addPlayers(String teamId, List<RosterPlayer> players) async {
    if (addPlayersError != null) throw addPlayersError!;
    roster = [...roster, ...players];
  }

  @override
  Future<void> updatePlayer(RosterPlayer player) async => updated.add(player);
  @override
  Future<void> deletePlayer(String id) async {}
  @override
  Future<String> federationPage(String url) async => page;
  @override
  Future<void> approveClub(String id) async => approved.add(id);
  @override
  Future<void> rejectClub(String id) async => rejected.add(id);
  @override
  Future<void> registerClub({
    required String clubName,
    required String fullName,
    required String email,
    required String password,
  }) async => registered.add('$clubName|$fullName|$email');
  @override
  Future<void> createClub(String name) async => created.add(name);
  @override
  Future<List<ClubUser>> listUsers(String clubId) async => [
    ClubUser(
      id: 'u-$clubId',
      email: 'mister@$clubId.test',
      fullName: '',
      role: 'trainer',
      teamIds: const ['t1'],
    ),
    ClubUser(
      id: 'u2-$clubId',
      email: 'otro@$clubId.test',
      fullName: 'Luis Gil',
      role: 'trainer',
      teamIds: const ['t2'],
    ),
  ];
  @override
  Future<void> createUser({
    required String clubId,
    required String email,
    required String password,
    required String role,
    required String fullName,
  }) async {}
  @override
  Future<void> updateUser(
    String id, {
    required String role,
    required String fullName,
    String? password,
  }) async {}
  @override
  Future<void> deleteUser(String id) async {}
  @override
  Future<void> setUserTeams(String id, List<String> teamIds) async =>
      assigned.add('$id:${(teamIds.toList()..sort()).join(',')}');
  final assigned = <String>[];

  @override
  bool get signedIn => signedInAtStart;
  @override
  Stream<bool> authChanges() => const Stream.empty();
  @override
  Future<void> signIn(String e, String p) async {
    if (signInError != null) throw ApiException(signInError!);
  }

  final recovered = <String>[];
  @override
  Future<void> forgotPassword(String email) async => recovered.add(email);
  @override
  Future<void> resetPassword(String token, String password) async =>
      recovered.add('$token:$password');
  String? renamed;
  String? passwordChange;
  @override
  Future<void> updateName(String name) async => renamed = name;
  @override
  Future<void> changePassword(String current, String next) async =>
      passwordChange = '$current>$next';
  @override
  Future<void> signOut() async {}
  @override
  Future<Profile?> loadProfile() async => Profile(
    fullName: 'Ana',
    role: role,
    clubId: role == 'admin' ? null : 'c',
    clubName: role == 'admin' ? '' : 'CD Prueba',
  );
  @override
  Stream<List<Team>> watchTeams({String? clubId}) {
    teamClubsAsked.add(clubId);
    if (teamsOverride != null) return Stream.value(teamsOverride!);
    return Stream.value(const [
      Team(id: 't1', name: 'Infantil A', category: 'Infantil'),
      Team(id: 't2', name: 'Juvenil', category: 'Juvenil'),
    ]);
  }

  @override
  Stream<List<MatchInfo>> watchMatches({String? clubId}) {
    clubsAsked.add(clubId);
    return _matches();
  }

  Stream<List<MatchInfo>> _matches() => matchesOverride != null
      ? Stream.value(matchesOverride!)
      : Stream.value([
          MatchInfo(
            id: 'm1',
            teamId: 't1',
            opponent: 'Rival FC',
            date: DateTime(2026, 12, 6, 11),
            isHome: true,
            status: MatchStatus.inProgress,
            period: 0,
            ourScore: 2,
            rivalScore: 1,
            clockSeconds: 600,
            paused: true,
            updatedAt: DateTime(2026, 12, 6, 11, 10),
          ),
          MatchInfo(
            id: 'm2',
            teamId: 't2',
            opponent: 'Otro CF',
            date: DateTime(2026, 12, 13, 10),
            isHome: false,
            status: MatchStatus.scheduled,
            period: 0,
            ourScore: 0,
            rivalScore: 0,
            clockSeconds: 0,
            paused: false,
            updatedAt: DateTime(2026, 12, 1),
          ),
        ]);
  @override
  Future<List<LineupPlayer>> listLineup(String matchId) async => const [];
  final savedMatches = <String>[];
  @override
  Future<void> saveMatch({
    required String id,
    required String teamId,
    required String opponent,
    required DateTime date,
    required bool isHome,
    String? competition,
    bool finished = false,
    int ourScore = 0,
    int rivalScore = 0,
  }) async => savedMatches.add(
    '$teamId|$opponent|${isHome ? 'L' : 'V'}|$competition|'
    '${finished ? '$ourScore-$rivalScore' : '-'}',
  );
  @override
  Stream<List<LineupPlayer>> watchLineup(String matchId) => Stream.value([
    const LineupPlayer(
      id: 'p1',
      matchId: 'm1',
      number: 9,
      name: 'Pedro',
      starter: true,
      onField: true,
      sentOff: false,
    ),
    const LineupPlayer(
      id: 'p2',
      matchId: 'm1',
      number: 12,
      name: 'Luis',
      starter: false,
      onField: false,
      sentOff: false,
    ),
  ]);
}

Widget appFor(FakeRepo repo) => _app(repo);

Widget _app(FakeRepo repo) {
  final router = buildRouter(
    refresh: ValueNotifier(0),
    signedIn: () => repo.signedIn,
  );
  return ProviderScope(
    overrides: [repositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(theme: adminTheme(), routerConfig: router),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('sin sesión muestra el login', (t) async {
    await t.pumpWidget(_app(FakeRepo(signedInAtStart: false)));
    await t.pumpAndSettle();
    expect(find.text('Bienvenido'), findsOneWidget);
  });

  testWidgets('dashboard: partido en juego con su campo y próximos', (t) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(FakeRepo()));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('En juego ahora'), findsWidgets);
    expect(find.textContaining('Rival FC'), findsWidgets);
    expect(
      find.text('En el campo'),
      findsOneWidget,
    ); // solo el partido en juego
    expect(find.text('Pedro'), findsWidgets);
    expect(find.textContaining('Otro CF'), findsWidgets);
  });

  testWidgets('navega por Equipos, Partidos y Ajustes', (t) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(FakeRepo()));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Equipos'),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(
      find.textContaining('Jugando ahora contra Rival FC'),
      findsOneWidget,
    );
    await t.tap(
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Partidos'),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Resultados'), findsOneWidget);
    await t.tap(
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Ajustes'),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
    // El club sale en el pie del menú y en los datos de la cuenta.
    expect(find.text('CD Prueba'), findsWidgets);
    expect(find.text('Coordinador'), findsWidgets);
  });

  testWidgets('solo el administrador ve la gestión y elige club', (t) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    final coordinator = FakeRepo();
    await t.pumpWidget(_app(coordinator));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Administración'), findsNothing);
    expect(coordinator.clubsAsked.toSet(), {null});

    await t.pumpWidget(const SizedBox());
    final admin = FakeRepo(role: 'admin');
    await t.pumpWidget(_app(admin));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Administración'),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 200));
    await goTab(t, 'Usuarios');
    expect(find.textContaining('mister@c.test'), findsWidgets);

    await t.tap(find.text('CD Prueba'));
    await t.pumpAndSettle();
    await t.tap(find.text('CD Otro').last);
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('mister@d.test'), findsWidgets);
    expect(find.textContaining('mister@c.test'), findsNothing);
    expect(admin.teamClubsAsked.last, 'd');

    // Al volver a Partidos también se piden los del club elegido.
    await t.tap(
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Partidos'),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(admin.clubsAsked.last, 'd');
  });

  testWidgets('registro: exige la privacidad y envía la solicitud', (t) async {
    t.view.physicalSize = const Size(1280, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final repo = FakeRepo(signedInAtStart: false);
    await t.pumpWidget(_app(repo));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Regístralo'));
    await t.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'CD Nuevo');
    await t.enterText(fields.at(1), 'Ana Ruiz');
    await t.enterText(fields.at(2), 'ana@club.test');
    await t.enterText(fields.at(3), 'x' * 8);
    await t.tap(find.text('Enviar solicitud'));
    await t.pumpAndSettle();
    expect(repo.registered, isEmpty);
    expect(find.text('Acepta la política de privacidad.'), findsOneWidget);

    await t.tap(find.byType(CheckboxListTile));
    await t.tap(find.text('Enviar solicitud'));
    await t.pumpAndSettle();
    expect(repo.registered, ['CD Nuevo|Ana Ruiz|ana@club.test']);
    expect(find.text('Solicitud enviada'), findsOneWidget);
  });

  testWidgets('login de un club pendiente lo explica', (t) async {
    final repo = FakeRepo(signedInAtStart: false)..signInError = 403;
    await t.pumpWidget(_app(repo));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).at(0), 'ana@club.test');
    await t.enterText(find.byType(TextFormField).at(1), 'x' * 8);
    await t.tap(find.text('Iniciar sesión'));
    await t.pumpAndSettle();
    expect(find.textContaining('pendiente de aprobación'), findsOneWidget);
  });

  testWidgets('recuperar contraseña: pide el correo y avisa', (t) async {
    final repo = FakeRepo(signedInAtStart: false);
    await t.pumpWidget(_app(repo));
    await t.pumpAndSettle();
    await t.tap(find.text('¿Has olvidado la contraseña?'));
    await t.pumpAndSettle();
    expect(find.text('Recupera tu contraseña'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), 'ana@club.test');
    await t.tap(find.text('Enviar enlace'));
    await t.pumpAndSettle();
    expect(repo.recovered, ['ana@club.test']);
    expect(find.text('Revisa tu correo'), findsOneWidget);
  });

  Future<void> open(WidgetTester t, FakeRepo repo, String tab) async {
    t.view.physicalSize = const Size(1280, 1500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(repo));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(
      find.descendant(of: find.byType(SideMenu), matching: find.text(tab)),
    );
    await t.pump(const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 200));
  }

  testWidgets('ajustes: cambia el nombre y la contraseña', (t) async {
    final repo = FakeRepo();
    await open(t, repo, 'Ajustes');
    await t.tap(find.text('Editar nombre'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Ana María');
    await t.tap(find.text('Guardar'));
    await t.pumpAndSettle();
    expect(repo.renamed, 'Ana María');

    await t.tap(find.text('Cambiar contraseña'));
    await t.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'vieja1234');
    await t.enterText(fields.at(1), 'nueva1234');
    await t.enterText(fields.at(2), 'nueva1234');
    await t.tap(find.text('Cambiar'));
    await t.pumpAndSettle();
    expect(repo.passwordChange, 'vieja1234>nueva1234');
    expect(t.takeException(), isNull);
  });

  testWidgets('estadísticas: se elige equipo o categoría en un buscador', (
    t,
  ) async {
    await open(t, FakeRepo(), 'Estadísticas');
    expect(find.text('Todo el club'), findsOneWidget);

    // Con muchos equipos no hay un botón por equipo: se abre el buscador.
    expect(find.text('Infantil A'), findsNothing);
    await t.tap(find.text('Todo el club'));
    await t.pump(const Duration(milliseconds: 500));
    await t.enterText(find.byType(TextField), 'infantil');
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Juvenil'), findsNothing);
    await t.tap(find.text('Infantil A'));
    await t.pump(const Duration(seconds: 1));
    expect(
      find.descendant(
        of: find.byType(TeamScopeField),
        matching: find.text('Infantil A'),
      ),
      findsOneWidget,
    );
    expect(find.text('Todo el club'), findsNothing);

    // Quitar el filtro vuelve a todo el club.
    await t.tap(find.byTooltip('Ver todo el club'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Todo el club'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('informes: sin partidos terminados no se exporta', (t) async {
    await open(t, FakeRepo(), 'Informes');
    expect(find.text('Informe de resultados'), findsOneWidget);
    final button = t.widget<FilledButton>(
      find.ancestor(
        of: find.text('Descargar CSV'),
        matching: find.bySubtype<FilledButton>(),
      ),
    );
    expect(button.onPressed, isNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('el administrador aprueba una solicitud', (t) async {
    final repo = FakeRepo(role: 'admin')
      ..extraClubs = const [
        Club(
          id: 'p',
          name: 'CD Nuevo',
          pending: true,
          contactName: 'Ana',
          contactEmail: 'ana@club.test',
        ),
      ];
    await open(t, repo, 'Administración');
    expect(find.text('CD Nuevo'), findsOneWidget);
    await t.tap(find.text('Aprobar'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Aprobar').last);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 200));
    expect(repo.approved, ['p']);
    expect(find.text('No hay solicitudes pendientes.'), findsOneWidget);
  });

  testWidgets('el administrador de club solo gestiona su club', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Usuarios');
    expect(find.textContaining('mister@c.test'), findsWidgets);
    expect(find.text('Nuevo usuario'), findsOneWidget);
    expect(find.text('Nuevo club'), findsNothing);
    expect(find.text('Solicitudes pendientes'), findsNothing);
    expect(repo.clubsAsked.toSet(), {null});
  });

  testWidgets('la administración se reparte en pestañas', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    for (final label in ['Resumen', 'Equipos', 'Usuarios']) {
      expect(
        find.descendant(of: find.byType(TabBar), matching: find.text(label)),
        findsOneWidget,
      );
    }
    // Solo se ve el contenido de la pestaña elegida.
    expect(find.text('Nuevo equipo'), findsNothing);
    await goTab(t, 'Equipos');
    expect(find.text('Nuevo equipo'), findsOneWidget);
    // La lista de usuarios (con su botón de editar) es de otra pestaña.
    expect(find.byTooltip('Editar'), findsNothing);
  });
  testWidgets('importa los equipos del club desde la federación', (t) async {
    final repo = FakeRepo(role: 'club_admin')..page = _clubPage;
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Importar de la federación'));
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(
      find.byType(TextField).last,
      'https://www.rffm.es/fichaclub/334015',
    );
    await t.tap(find.byTooltip('Buscar equipos'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text("AFICIONADO C.D. NUEVO BOADILLA 'A'"), findsOneWidget);
    expect(find.textContaining('División: PREFERENTE'), findsOneWidget);
    // Los que no están en competición llegan sin marcar.
    expect(find.text('Importar 2'), findsOneWidget);
    await t.tap(find.text('Importar 2'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 200));
    expect(repo.created, [
      "equipo:AFICIONADO C.D. NUEVO BOADILLA 'A'|Aficionado|PREFERENTE",
      "equipo:JUVENIL C.D. NUEVO BOADILLA 'A'|Juvenil|PRIMERA DIVISION AUTONOMICA",
    ]);
  });
  testWidgets('el administrador de club da de alta un equipo', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Nuevo equipo'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextFormField).at(0), 'Alevín B');
    await t.tap(find.byType(DropdownButtonFormField<String>));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Alevín · Fútbol 7').last);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Guardar'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.created, ['equipo:Alevín B|Alevín']);
  });

  testWidgets('el administrador general crea una categoría', (t) async {
    final repo = FakeRepo(role: 'admin');
    await open(t, repo, 'Administración');
    await goTab(t, 'Categorías');
    await t.tap(find.text('Nueva categoría'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextFormField), 'Femenino');
    await t.tap(find.text('Guardar'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.created, ['categoria:Femenino|7']);
  });

  Future<void> openRoster(WidgetTester t, FakeRepo repo) async {
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await teamMenu(t, 'Jugadores');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.tap(find.text('Importar jugadores'));
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('importa una lista pegada sin repetir jugadores', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await openRoster(t, repo);
    await t.enterText(
      find.byType(TextField).last,
      'SANZ, MARIO\n9 GARCIA RUIZ, MARCOS',
    );
    await t.pump();
    expect(find.textContaining('ya está'), findsOneWidget);
    await t.tap(find.text('Importar 1'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 200));
    expect(repo.roster.last.fullName, 'Marcos Garcia Ruiz');
    expect(repo.roster.last.number, 9);
    expect(find.text('Marcos Garcia Ruiz'), findsOneWidget);
  });

  testWidgets('asigna entrenadores a un equipo desde el equipo', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    expect(find.textContaining('Entrenadores: mister@c.test'), findsOneWidget);
    expect(find.textContaining('Entrenadores: Luis Gil'), findsOneWidget);
    await teamMenu(t, 'Entrenadores');
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Entrenadores de Infantil A'), findsOneWidget);
    // Quita al que lo llevaba y añade al otro.
    await t.tap(find.text('mister@c.test').last);
    await t.tap(find.text('Luis Gil').last);
    await t.pump();
    await t.tap(find.text('Guardar'));
    await t.pump(const Duration(seconds: 1));
    // Cada entrenador conserva sus otros equipos; solo se llama a los que cambian.
    expect(repo.assigned, ['u-c:', 'u2-c:t1,t2']);
  });

  testWidgets('el coordinador gestiona equipos pero no cuentas', (t) async {
    final repo = FakeRepo(); // coordinador
    await open(t, repo, 'Gestión de equipos');
    final menu = find.byType(SideMenu);
    for (final label in ['Administración', 'Mi club', 'Usuarios']) {
      expect(
        find.descendant(of: menu, matching: find.text(label)),
        findsNothing,
      );
    }
    expect(find.text('Nuevo equipo'), findsOneWidget);
    expect(find.text('Importar de la federación'), findsOneWidget);
    expect(find.byTooltip('Acciones de Infantil A'), findsOneWidget);
    expect(find.text('Nuevo usuario'), findsNothing);
    await t.tap(find.text('Nuevo equipo'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextFormField).at(0), 'Alevín B');
    await t.tap(find.byType(DropdownButtonFormField<String>));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Alevín · Fútbol 7').last);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Guardar'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.created, ['equipo:Alevín B|Alevín']);
  });

  test(
    'menús por perfil: solo coordinador y administradores gestionan equipos',
    () {
      Profile p(String role) =>
          Profile(fullName: '', role: role, clubId: 'c', clubName: 'CD');
      bool manages(String role) =>
          tabsFor(p(role)).any((t) => t.$1 == '/manage-teams');
      expect(manages('coordinator'), isTrue);
      expect(manages('trainer'), isFalse);
      expect(manages('club_admin'), isFalse);
      expect(manages('admin'), isFalse);
      expect(tabsFor(p('coordinator')).any((t) => t.$1 == '/admin'), isFalse);
      expect(tabsFor(p('trainer')).any((t) => t.$1 == '/admin'), isFalse);
    },
  );

  test('la respuesta 409 player_exists se lee con equipo y jugador', () {
    final e = ApiException.fromResponse(
      409,
      '{"error":"player_exists","team":"Infantil B","player":"Mario Sanz"}',
    );
    expect(e.playerExists, isTrue);
    expect(
      e.playerExistsMessage,
      'Mario Sanz ya está dado de alta en el equipo Infantil B.',
    );
    expect(ApiException.fromResponse(409, '').playerExists, isFalse);
  });

  testWidgets('importar un jugador ya dado de alta en otro equipo avisa', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin')
      ..addPlayersError = const ApiException(
        409,
        error: 'player_exists',
        team: 'Infantil B',
        player: 'Marcos Garcia Ruiz',
      );
    await openRoster(t, repo);
    await t.enterText(find.byType(TextField).last, '9 GARCIA RUIZ, MARCOS');
    await t.pump();
    await t.tap(find.text('Importar 1'));
    await t.pump(const Duration(seconds: 1));
    expect(
      find.text(
        'Marcos Garcia Ruiz ya está dado de alta en el equipo Infantil B.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('dar de alta un jugador repetido muestra el equipo donde está', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin')
      ..addPlayersError = const ApiException(
        409,
        error: 'player_exists',
        team: 'Infantil B',
        player: 'Ana Pérez',
      );
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await teamMenu(t, 'Jugadores');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.tap(find.text('Nuevo jugador'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextFormField).at(0), 'Ana');
    await t.enterText(find.byType(TextFormField).at(1), 'Pérez');
    await t.enterText(find.byType(TextFormField).at(2), '4');
    await t.tap(find.text('Guardar'));
    await t.pump(const Duration(seconds: 1));
    expect(
      find.text('Ana Pérez ya está dado de alta en el equipo Infantil B.'),
      findsOneWidget,
    );
  });

  testWidgets('pulsar un equipo abre su página con todas las pestañas', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Infantil A').first);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    for (final label in [
      'Datos',
      'Entrenadores',
      'Plantilla',
      'Partidos',
      'Estadísticas',
    ]) {
      expect(inTabs(label), findsOneWidget);
    }
    expect(find.text('Guardar datos'), findsOneWidget);
    expect(find.text('Mi club'), findsWidgets); // botón volver
  });

  testWidgets('guarda los datos del equipo en su página', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await teamMenu(t, 'Editar equipo');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.enterText(find.byType(TextFormField).at(0), 'Infantil Z');
    await t.enterText(find.byType(TextFormField).at(1), 'Preferente');
    await t.tap(find.text('Guardar datos'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.created, ['equipo:Infantil Z|Infantil|Preferente']);
  });

  testWidgets('desasigna y asigna entrenadores desde la página del equipo', (
    t,
  ) async {
    final repo = FakeRepo(role: 'coordinator');
    await open(t, repo, 'Gestión de equipos');
    await teamMenu(t, 'Editar equipo');
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.tap(inTabs('Entrenadores'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('mister@c.test'), findsWidgets);
    await t.tap(find.byTooltip('Quitar'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.assigned, ['u-c:']);
    await t.tap(find.byType(DropdownButtonFormField<String>));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Luis Gil').last);
    await t.pump();
    await t.tap(find.text('Añadir'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.assigned.last, 'u2-c:t1,t2');
  });

  testWidgets('el entrenador ve su equipo sin datos ni entrenadores', (
    t,
  ) async {
    final repo = FakeRepo(role: 'trainer');
    await open(t, repo, 'Equipos');
    await t.tap(find.text('Infantil A').first);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    for (final label in ['Plantilla', 'Partidos', 'Estadísticas']) {
      expect(inTabs(label), findsOneWidget);
    }
    expect(inTabs('Datos'), findsNothing);
    expect(inTabs('Entrenadores'), findsNothing);
    // Sí puede dar de alta e importar jugadores.
    expect(find.text('Importar jugadores'), findsOneWidget);
    expect(find.text('Nuevo jugador'), findsOneWidget);
  });

  testWidgets('la lista de equipos del panel filtra por categoría y agrupa', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin')
      ..teamsOverride = [
        for (var i = 0; i < 6; i++)
          Team(id: 'i$i', name: 'Infantil ${i + 1}', category: 'Infantil'),
        for (var i = 0; i < 4; i++)
          Team(
            id: 'j$i',
            name: 'Juvenil ${i + 1}',
            category: 'Juvenil',
            division: 'Preferente',
          ),
      ];
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    // Más de ocho equipos: títulos de sección por categoría.
    expect(find.byType(TeamSectionTitle), findsNWidgets(2));
    expect(find.text('JUVENIL · PREFERENTE'), findsWidgets);
    await t.tap(find.widgetWithText(ChoiceChip, 'Juvenil'));
    await t.pump();
    expect(find.text('Juvenil 1'), findsOneWidget);
    expect(find.text('Infantil 1'), findsNothing);
    expect(find.byType(TeamSectionTitle), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await t.pump();
    expect(find.text('Infantil 1'), findsOneWidget);
  });

  testWidgets('la ficha del equipo muestra datos y resumen a un lado', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Infantil A').first);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('FICHA DEL EQUIPO'), findsOneWidget);
    for (final label in ['CATEGORÍA', 'DIVISIÓN', 'FÚTBOL', 'JUGADORES']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('ENTRENADORES'), findsWidgets);
    // Columna de resumen (escritorio): a la derecha de la ficha.
    final header = t.getTopLeft(find.text('FICHA DEL EQUIPO'));
    final summary = t.getTopLeft(find.text('PARTIDOS'));
    expect(summary.dx, greaterThan(header.dx + 400));
    expect(find.text('GOLES'), findsOneWidget);
    expect(find.text('Media por partido'), findsOneWidget);
  });

  testWidgets('en móvil el resumen del equipo va debajo de la ficha', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Infantil A').first);
    t.view.physicalSize = const Size(390, 1800);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    final header = t.getTopLeft(find.text('FICHA DEL EQUIPO'));
    final summary = t.getTopLeft(find.text('PARTIDOS'));
    expect(summary.dy, greaterThan(header.dy));
    expect(summary.dx, lessThan(60));
    expect(t.takeException(), isNull);
  });

  test('pestañas del equipo por perfil', () {
    Profile p(String role) =>
        Profile(fullName: '', role: role, clubId: 'c', clubName: 'CD');
    expect(teamTabsFor(p('club_admin')).length, 5);
    expect(teamTabsFor(p('coordinator')).length, 5);
    expect(teamTabsFor(p('trainer')), [
      TeamTab.roster,
      TeamTab.matches,
      TeamTab.stats,
    ]);
  });

  testWidgets('importa el calendario de la federación al equipo', (t) async {
    final repo = FakeRepo(role: 'club_admin');
    await open(t, repo, 'Mi club');
    await goTab(t, 'Equipos');
    await t.tap(find.text('Infantil A').first);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.tap(inTabs('Partidos'));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Importar calendario de la federación'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextField).last, _calendarPage);
    await t.tap(find.byTooltip('Cargar calendario'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Importar 2'), findsOneWidget);
    await t.tap(find.text('Importar 2'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.savedMatches, [
      't1|Otro CF|L|Jornada 1|-',
      't1|Rival Fc|V|Jornada 2|3-1',
    ]);
  });

  testWidgets('importa desde el acta de la federación', (t) async {
    final repo = FakeRepo(role: 'club_admin')
      ..page = File('../test/fixtures/rffm_acta_juvenil.html')
          .readAsStringSync();
    final acta = readActa(repo.page)!;
    await openRoster(t, repo);
    await t.enterText(find.byType(TextField).first, 'rffm.es/acta');
    await t.tap(find.byTooltip('Cargar enlace'));
    await t.pump(const Duration(seconds: 1));
    final side = '${acta.home.team} (${acta.home.players.length})';
    await t.ensureVisible(find.text(side));
    await t.tap(find.text(side));
    await t.pump();
    await t.tap(find.text('Importar ${acta.home.players.length}'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.roster.length, 1 + acta.home.players.length);
  });
  testWidgets('importar un acta guarda el resultado y actualiza los dorsales', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin')
      ..page = File('../test/fixtures/rffm_acta_juvenil.html')
          .readAsStringSync()
      ..roster = const [
        RosterPlayer(
          id: 'j1',
          firstName: 'Pablo',
          lastName: 'Monreal Roberto',
          number: 1,
        ),
      ];
    final acta = readActa(repo.page)!;
    final match = MatchInfo(
      id: 'm1',
      teamId: 't1',
      opponent: acta.away.team,
      date: DateTime(2026, 11, 29, 13, 40),
      isHome: true,
      status: MatchStatus.scheduled,
      period: 0,
      ourScore: 0,
      rivalScore: 0,
      clockSeconds: 0,
      paused: false,
      updatedAt: DateTime(2026, 11, 29),
    );
    t.view.physicalSize = const Size(1280, 1500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => showActaImport(c, match: match),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('abrir'));
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byType(TextField).first, 'https://www.rffm.es/acta');
    await t.tap(find.byTooltip('Leer acta'));
    await t.pump(const Duration(seconds: 1));
    expect(
      find.textContaining('Se actualizará el dorsal de 1 jugadores'),
      findsOneWidget,
    );
    await t.tap(find.text('Guardar acta'));
    await t.pump(const Duration(seconds: 1));
    final ours = acta.home;
    expect(repo.actasApplied.single, 'm1:${ours.score}-${acta.away.score}');
    expect(repo.updated.single.id, 'j1');
    expect(repo.updated.single.number, 25);
  });

  testWidgets('importa la lista de jugadores de la página de un equipo', (
    t,
  ) async {
    final repo = FakeRepo(role: 'club_admin')..page = _teamPage;
    await openRoster(t, repo);
    await t.enterText(
      find.byType(TextField).first,
      'rffm.es/fichaequipo/334288',
    );
    await t.tap(find.byTooltip('Cargar enlace'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Importar 2 y cuerpo técnico'));
    await t.pump(const Duration(seconds: 1));
    expect(repo.roster.length, 1 + 2);
    expect(repo.staff.map((s) => '${s.role}:${s.name}'), [
      'coach:RUIZ CRISTOBAL, CARLOS',
      'assistant:PEREZ LOPEZ, ANA',
      'delegate:RUIZ CRISTOBAL, CARLOS',
    ]);
  });
}

/// Página de un equipo de rffm.es reducida a su lista de jugadores.
final _teamPage =
    '<html><script id="__NEXT_DATA__" type="application/json">'
    '${jsonEncode({
      'props': {
        'pageProps': {
          'team': {
            'codigo_club': 334015,
            'tecnicos_equipo': [
              {'cod_tecnico': '9', 'nombre': 'RUIZ CRISTOBAL, CARLOS'},
            ],
            'auxiliares_equipo': [
              {'cod_tecnico': '8', 'nombre': 'PEREZ LOPEZ, ANA'},
            ],
            'delegados_equipo': [
              {'cod_delegado': '7', 'nombre': 'RUIZ CRISTOBAL, CARLOS'},
            ],
            'jugadores_equipo': [
              {'cod_jugador': '1', 'nombre': 'ALMENAR PEIQUE, GAEL'},
              {'cod_jugador': '2', 'nombre': 'SANZ ROMERO, MARIO'},
            ],
          },
        },
      },
    })}</script></html>';

/// Página de un club de rffm.es reducida a lo que lee la importación.
final _clubPage =
    '<html><script id="__NEXT_DATA__" type="application/json">'
    '${jsonEncode({
      'props': {
        'pageProps': {
          'club': {
            'equipos_club': [
              {'codigo_equipo': '1', 'categoria': 'PREFERENTE AFICIONADO', 'nombre_equipo': "C.D. NUEVO BOADILLA 'A'", 'en_competicion': '1'},
              {'codigo_equipo': '2', 'categoria': 'PRIMERA DIVISION AUTONOMICA JUVENIL', 'nombre_equipo': "C.D. NUEVO BOADILLA 'A'", 'en_competicion': '1'},
              {'codigo_equipo': '3', 'categoria': 'SEGUNDA AFICIONADO', 'nombre_equipo': "C.D. NUEVO BOADILLA 'Z'", 'en_competicion': '0'},
            ],
          },
        },
      },
    })}</script></html>';

/// Abre el menú del primer equipo de la lista y elige [item].
Future<void> teamMenu(WidgetTester t, String item) async {
  await t.tap(find.byTooltip('Acciones de Infantil A').first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 600));
  await t.tap(find.text(item).last);
}

Future<void> goTab(WidgetTester t, String label) async {
  await t.tap(
    find.descendant(of: find.byType(TabBar), matching: find.text(label)),
  );
  await t.pump(const Duration(milliseconds: 400));
}

/// Calendario de rffm.es reducido a lo que lee la importación.
final _calendarPage =
    '<html><script id="__NEXT_DATA__" type="application/json">'
    '${jsonEncode({
      'props': {
        'pageProps': {
          'calendar': {
            'rounds': [
              {
                'codjornada': '1',
                'jornada': '10-01-2027',
                'equipos': [
                  {'equipo_local': "C.D. PRUEBA 'A'", 'equipo_visitante': 'OTRO CF', 'fecha': '10-01-2027', 'hora': '11:00', 'goles_casa': '', 'goles_visitante': ''},
                ],
              },
              {
                'codjornada': '2',
                'jornada': '17-01-2027',
                'equipos': [
                  {'equipo_local': 'RIVAL FC', 'equipo_visitante': "C.D. PRUEBA 'A'", 'fecha': '17-01-2027', 'hora': '12:00', 'goles_casa': '1', 'goles_visitante': '3'},
                ],
              },
            ],
          },
        },
      },
    })}</script></html>';

/// Una pestaña de la página de un equipo (el menú lateral repite algunos nombres).
Finder inTabs(String label) =>
    find.descendant(of: find.byType(PageTabs), matching: find.text(label));
