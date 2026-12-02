import 'package:banquillo/features/match_setup/domain/calendar_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const teams = [
    "C.D. Nuevo Boadilla 'M'",
    "C.D. Nuevo Boadilla 'B'",
    "Nuevo Boadilla 'F'",
    "C.D. Fuenlabrada Atlantis 'F'",
    "Deportivo Yuncos 'B'",
  ];

  test('filtra los equipos del club escrito de cualquier manera', () {
    const expected = [
      "C.D. Nuevo Boadilla 'M'",
      "C.D. Nuevo Boadilla 'B'",
      "Nuevo Boadilla 'F'",
    ];
    for (final club in [
      'Nuevo Boadilla',
      'CD Nuevo Boadilla',
      'C.D. NUEVO BOADILLA',
      'club deportivo  nuevo boadilla',
      'nuevo-boadilla',
    ]) {
      expect(clubTeams(teams, club), expected, reason: club);
    }
  });

  test('sin club o sin coincidencias no devuelve nada', () {
    expect(clubTeams(teams, null), isEmpty);
    expect(clubTeams(teams, '  '), isEmpty);
    expect(clubTeams(teams, 'Otro Club'), isEmpty);
  });

  group('detectTeam', () {
    test('un solo equipo del club: ese', () {
      expect(
        detectTeam(['Nuevo Boadilla', 'Atlantis'], club: 'CD Nuevo Boadilla'),
        'Nuevo Boadilla',
      );
    });

    test('varios: desempata la letra del nombre del equipo', () {
      expect(
        detectTeam(teams, club: 'Nuevo Boadilla', teamName: 'Infantil M'),
        "C.D. Nuevo Boadilla 'M'",
      );
      expect(
        detectTeam(teams, club: 'Nuevo Boadilla', teamName: 'Cadete F'),
        "Nuevo Boadilla 'F'",
      );
    });

    test('varios sin desempate, sin club o sin coincidencia: null', () {
      expect(detectTeam(teams, club: 'Nuevo Boadilla'), isNull);
      expect(
        detectTeam(teams, club: 'Nuevo Boadilla', teamName: 'Juvenil'),
        isNull,
      );
      expect(detectTeam(teams), isNull);
      expect(detectTeam(teams, club: 'Otro', teamName: 'Infantil M'), isNull);
    });
  });
}
