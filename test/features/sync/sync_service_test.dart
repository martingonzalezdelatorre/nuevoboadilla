import 'dart:convert';

import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/sync/data/api_client.dart';
import 'package:banquillo/features/sync/data/sync_service.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late AppDatabase db;
  late List<http.Request> requests;
  late ApiClient rest;

  var role = 'trainer';
  var remoteTeams = <Map<String, String>>[];
  var remotePlayers = <Map<String, Object?>>[];

  http.Response handle(http.Request r) {
    requests.add(r);
    if (r.url.path == '/auth/login') {
      return http.Response(
        jsonEncode({
          'access_token': 'a',
          'refresh_token': 'r',
          'expires_at': 4102444800,
          'profile': {
            'club_id': 'club-1',
            'club_name': 'CD Prueba',
            'role': role,
          },
        }),
        200,
      );
    }
    if (r.method == 'GET') {
      final list = r.url.path.endsWith('/players')
          ? remotePlayers
          : remoteTeams;
      return http.Response.bytes(utf8.encode(jsonEncode(list)), 200);
    }
    return http.Response('', 204);
  }

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    requests = [];
    role = 'trainer';
    remoteTeams = [];
    remotePlayers = [];
    rest = ApiClient(
      db,
      client: MockClient((r) async => handle(r)),
      baseUrl: 'http://api.test',
    );
  });
  tearDown(() => db.close());

  test('iniciar sesión guarda el club y permite subir datos', () async {
    await rest.signIn('a@b.com', 'x');
    expect(await rest.getSetting(ApiClient.kClub), 'club-1');
    expect(await rest.getSetting(ApiClient.kClubName), 'CD Prueba');
    expect(await rest.signedIn, isTrue);
    await rest.signOut();
    expect(await rest.signedIn, isFalse);
  });

  test('una cuenta de coordinador no puede conectar la app', () async {
    role = 'coordinator';
    await expectLater(
      rest.signIn('a@b.com', 'x'),
      throwsA(isA<SyncException>()),
    );
    expect(await rest.signedIn, isFalse);
    expect(requests.last.url.path, '/auth/logout');
  });

  test('syncAll sube equipo, partido y alineación con ids estables', () async {
    final teams = DriftTeamRepository(db);
    final matches = DriftMatchRepository(db);
    final live = DriftLiveRepository(db);
    final teamId = await teams.saveTeam(
      const d.Team(name: 'Infantil', category: 'Infantil'),
    );
    for (var i = 1; i <= 8; i++) {
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'J$i', defaultNumber: i),
      );
    }
    final setup = await matches.loadSetup(teamId, null);
    await matches.saveSetup(setup.match.copyWith(opponent: 'Rival'), [
      for (var i = 0; i < setup.entries.length; i++)
        setup.entries[i].copyWith(
          called: true,
          role: i < 7 ? PlayerRole.starter : PlayerRole.substitute,
        ),
    ]);

    await rest.signIn('a@b.com', 'x');
    final service = SyncService(rest);
    expect(await service.syncAll(teams: teams, matches: matches, live: live), (
      added: 0,
      matches: 1,
      skipped: 0,
    ));

    List<http.Request> puts(String kind) => requests
        .where((r) => r.method == 'PUT' && r.url.path.startsWith('/api/$kind/'))
        .toList();
    final first = puts('matches').last;
    final body = jsonDecode(first.body) as Map;
    expect(first.headers['Authorization'], 'Bearer a');
    expect(body['opponent'], 'Rival');
    expect(puts('teams').last.url.pathSegments.last, body['team_id']);
    final lineup = body['lineup'] as List;
    expect(lineup, hasLength(8));
    expect(lineup.where((p) => p['role'] == 'starter'), hasLength(7));

    // Segunda subida: mismos ids remotos (se actualiza, no se duplica).
    await service.syncAll(teams: teams, matches: matches, live: live);
    expect(puts('matches').last.url, first.url);

    // Con una cuenta de otro club no se sube nada de ese equipo.
    await rest.setSetting(ApiClient.kClub, 'club-2');
    final before = requests.length;
    expect(await service.syncAll(teams: teams, matches: matches, live: live), (
      added: 0,
      matches: 0,
      skipped: 1,
    ));
    // Solo las descargas (equipos y categorías); no se sube nada.
    expect(requests.skip(before).map((r) => r.method), ['GET', 'GET']);
  });

  group('equipos creados por el club', () {
    late DriftTeamRepository teams;
    late SyncService service;

    setUp(() async {
      teams = DriftTeamRepository(db);
      await rest.signIn('a@b.com', 'x');
      service = SyncService(rest);
    });

    Future<List<d.Team>> local() => teams.watchTeams().first;
    List<http.Request> puts() =>
        requests.where((r) => r.method == 'PUT').toList();

    test('se descargan una sola vez y no se vuelven a subir', () async {
      remoteTeams = [
        {'id': 'remoto-1', 'name': 'Alevín B', 'category': 'Alevín'},
      ];
      expect(await service.pullTeams(teams), 1);
      expect(await service.pullTeams(teams), 0);
      final team = (await local()).single;
      expect(team.name, 'Alevín B');
      expect(await service.pushTeam(team), 'remoto-1');
      expect(puts(), isEmpty);
    });

    test('se enlazan con el que el entrenador ya había creado', () async {
      final id = await teams.saveTeam(const d.Team(name: 'alevín b '));
      remoteTeams = [
        {'id': 'remoto-1', 'name': 'Alevín B', 'category': 'Alevín'},
      ];
      expect(await service.pullTeams(teams), 0);
      final team = (await local()).single;
      expect(team.id, id);
      expect(team.category, 'Alevín');
      expect(await service.pushTeam(team), 'remoto-1');
    });

    test('un cambio del panel llega al móvil, y uno del móvil sube', () async {
      remoteTeams = [
        {'id': 'remoto-1', 'name': 'Alevín B', 'category': 'Alevín'},
      ];
      await service.pullTeams(teams);

      remoteTeams.single['name'] = 'Alevín C';
      await service.pullTeams(teams);
      expect((await local()).single.name, 'Alevín C');

      final id = (await local()).single.id;
      await teams.saveTeam(
        d.Team(id: id, name: 'Alevín D', category: 'Alevín'),
      );
      await service.pullTeams(teams);
      expect((await local()).single.name, 'Alevín D');
      await service.pushTeam((await local()).single);
      expect(jsonDecode(puts().single.body)['name'], 'Alevín D');
    });

    test('la plantilla del club llega sin duplicar y con bajas', () async {
      remoteTeams = [
        {'id': 'remoto-1', 'name': 'Alevín B', 'category': 'Alevín'},
      ];
      final teamId = await teams.saveTeam(const d.Team(name: 'Alevín B'));
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'Mario', defaultNumber: 4),
      );
      Map<String, Object?> player(String id, String name, int number) => {
        'id': id,
        'first_name': name,
        'last_name': '',
        'number': number,
        'position': null,
      };
      remotePlayers = [player('j1', 'MARIO', 7), player('j2', 'Lucía', 9)];
      Future<List<d.Player>> roster() => teams.watchPlayers(teamId).first;

      await service.pullTeams(teams);
      await service.pullTeams(teams);
      expect((await roster()).map((p) => p.defaultNumber), [7, 9]);

      // Cambio de dorsal en el panel y baja de la otra jugadora.
      remotePlayers = [player('j1', 'MARIO', 10)];
      await service.pullTeams(teams);
      final after = await roster();
      expect(after.firstWhere((p) => p.firstName == 'MARIO').defaultNumber, 10);
      expect(after.firstWhere((p) => p.firstName == 'Lucía').active, isFalse);
    });
  });
}
