import 'dart:io';

import 'package:banquillo/features/match_setup/domain/calendar_import.dart';
import 'package:flutter_test/flutter_test.dart';

/// Páginas de calendario de la RFFM (datos reales, reducidos a dos jornadas).
void main() {
  final page = File('test/fixtures/rffm_calendar.html').readAsStringSync();

  test(
    'lee los partidos del JSON de la página con su hora y fecha propias',
    () {
      final r = parseFederationPage(page);
      expect(r, isNotEmpty);

      final first = r.first;
      expect(first.round, 1);
      expect(first.home, "C.D. Fuenlabrada El Naranjo 'B'");
      expect(first.away, "C.D. Nuevo Boadilla 'M'");
      expect(first.played, isTrue);
      expect(first.score, '0 - 5');
      expect(first.time, (hour: 9, minute: 0));

      // Aplazados: la fecha del partido no es la de la jornada (24-10).
      expect(
        r.where((m) => m.round == 1 && m.date == DateTime(2026, 10, 25)),
        isNotEmpty,
      );

      // Sin jugar y sin hora fijada todavía.
      final pending = r.where((m) => m.round == 7 && !m.played);
      expect(pending, isNotEmpty);
      expect(pending.any((m) => m.time == null), isTrue);
      expect(pending.every((m) => m.score == '-'), isTrue);
    },
  );

  test('readCalendar usa la página y devuelve texto legible', () {
    final c = readCalendar(page);
    expect(c.matches, isNotEmpty);
    expect(c.text, startsWith('JORNADA 1 (24-10-2026)'));
    expect(c.text, contains("C.D. Nuevo Boadilla 'M'"));
  });

  test('readCalendar sigue leyendo texto copiado y páginas sin JSON', () {
    const copied = 'JORNADA 1 (24-10-2026)\nA\n-\nB';
    expect(readCalendar(copied).matches, hasLength(1));
    const html =
        '<html><body><h3>JORNADA 1 (24-10-2026)</h3><div>A</div><div>-</div><div>B</div></body></html>';
    final c = readCalendar(html);
    expect(c.matches, hasLength(1));
    expect(c.matches.single.time, isNull);
  });

  test('una página rota o ajena no da partidos ni lanza', () {
    expect(parseFederationPage('<html></html>'), isEmpty);
    expect(
      parseFederationPage(
        '<script id="__NEXT_DATA__" type="application/json">{"a":1}</script>',
      ),
      isEmpty,
    );
    expect(
      parseFederationPage(
        '<script id="__NEXT_DATA__" type="application/json">no json</script>',
      ),
      isEmpty,
    );
  });
}
