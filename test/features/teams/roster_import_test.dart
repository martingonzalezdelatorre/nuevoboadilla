import 'package:banquillo/features/teams/domain/roster_import.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lee APELLIDOS, NOMBRE y asigna dorsales correlativos', () {
    final r = parseRoster(
      'ADSUAR DE CEPEDA, MARCOS\r\n\nMA , DING\n'
      'VILLAFRANCA PEREZ, GUILLERMO ALEJANDRO\n',
    );
    expect(r.map((e) => '${e.number}|${e.firstName}|${e.lastName}'), [
      '1|Marcos|Adsuar de Cepeda',
      '2|Ding|Ma',
      '3|Guillermo Alejandro|Villafranca Perez',
    ]);
  });

  test('respeta dorsales dados y los ya usados', () {
    final r = parseRoster(
      'Leo Jiménez\n1 SANZ ROMERO, MARIO\nTeo',
      roster: [const Player(teamId: 1, firstName: 'Ana', defaultNumber: 2)],
    );
    expect(r.map((e) => '${e.number} ${e.fullName}'), [
      '3 Leo Jiménez',
      '1 Mario Sanz Romero',
      '4 Teo',
    ]);
  });

  test('marca los repetidos sin distinguir mayúsculas ni tildes', () {
    final r = parseRoster(
      'JIMENEZ, LEO\nSUAREZ, TEO\nSuarez, Teo',
      roster: [
        const Player(
          teamId: 1,
          firstName: 'Leo',
          lastName: 'Jiménez',
          defaultNumber: 9,
        ),
      ],
    );
    expect(r.map((e) => e.alreadyInRoster), [true, false, true]);
    expect(r[1].number, 1);
  });
}
