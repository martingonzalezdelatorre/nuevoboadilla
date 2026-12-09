import 'dart:convert';

import 'package:banquillo_admin/data/admin_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('renueva la sesión una sola vez, consulta y sale si caduca', () async {
    SharedPreferences.setMockInitialValues({
      'access': 'viejo',
      'refresh': 'r1',
      'expires': 0,
    });
    var refreshes = 0;
    var expired = false;
    final repo = ApiAdminRepository(
      'http://api.test',
      await SharedPreferences.getInstance(),
      pollEvery: const Duration(milliseconds: 10),
      client: MockClient((r) async {
        if (r.url.path == '/auth/refresh') {
          refreshes++;
          if (expired) return http.Response('', 401);
          return http.Response(
            jsonEncode({
              'access_token': 'nuevo',
              'refresh_token': 'r2',
              'expires_at': 4102444800,
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode([
            {'id': 't1', 'name': 'Infantil', 'category': ''},
          ]),
          200,
        );
      }),
    );

    final results = await Future.wait([
      repo.watchTeams().first,
      repo.watchTeams().first,
    ]);
    expect(results.first.single.name, 'Infantil');
    expect(refreshes, 1);

    // Se repite la consulta sin que nadie la pida.
    expect(await repo.watchTeams().take(2).length, 2);

    expired = true;
    (await SharedPreferences.getInstance()).setInt('expires', 0);
    // La recarga lee lo guardado, igual que entre pestañas.
    await expectLater(repo.watchTeams().first, throwsException);
    expect(repo.signedIn, isFalse);
  });
}
