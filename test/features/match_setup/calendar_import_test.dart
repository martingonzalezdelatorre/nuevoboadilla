import 'package:banquillo/features/match_setup/domain/calendar_import.dart';
import 'package:flutter_test/flutter_test.dart';

String block(String home, String score, String away) =>
    'Escudo equipo local\r\n$home\r\n$score\r\nVER ACTA\r\n$away\r\n'
    'Escudo equipo visitante\r\n';

void main() {
  test('lee jornadas, fechas, equipos y si está jugado', () {
    final r = parseCalendar(
      'JORNADA 11 (24-10-2026)\r\n\r\n'
      '${block("C.D. FUENLABRADA EL NARANJO 'B'", '0 - 5', "C.D. NUEVO BOADILLA 'M'")}'
      '${block("A.D. ILLESCAS 'E'", '2 - 2', "C.D. SP&AL FUENLABRADA 'B'")}'
      'JORNADA 1010 (23-01-2027)\r\n\r\n'
      '${block("FEPE GETAFE III 'F'", '-', "A.D. NUEVO VERSALLES-LORANCA 'C'")}',
    );

    expect(r.map((m) => '${m.round} ${m.played}'), [
      '1 true',
      '1 true',
      '10 false',
    ]);
    expect(r.first.date, DateTime(2026, 10, 24));
    expect(r.first.away, "C.D. Nuevo Boadilla 'M'");
    expect(r[1].away, "C.D. SP&AL Fuenlabrada 'B'");
    expect(r.last.home, "Fepe Getafe III 'F'");
    expect(r.last.away, "A.D. Nuevo Versalles-Loranca 'C'");
    expect(calendarTeams(r), hasLength(6));
  });

  test('respeta el número de jornada si no viene repetido', () {
    final r = parseCalendar(
      'JORNADA 11 (01-02-2027)\n${block('A', '-', 'B')}'
      'JORNADA 12 (08-02-2027)\n${block('B', '-', 'A')}',
    );
    expect(r.map((m) => m.round), [11, 12]);
  });

  test('un texto sin calendario no da partidos', () {
    expect(parseCalendar('hola\n-\nadiós'), isEmpty);
  });
}
