import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 1, 1, 10, 0, 0);
  DateTime at(int min, [int sec = 0]) =>
      t0.add(Duration(minutes: min, seconds: sec));

  const config = MatchConfig(
    playersOnField: 11,
    numPeriods: 2,
    periodMinutes: 35,
  );

  MatchClock clock(List<PeriodState> periods, {bool finished = false}) =>
      MatchClock(config: config, periods: periods, finished: finished);

  test('sin partes: no empezado y 00:00', () {
    final c = clock([]);
    expect(c.phase, ClockPhase.notStarted);
    expect(c.clockText(t0), '00:00');
  });

  test('corriendo: se calcula con marcas de tiempo, no con ticks', () {
    final c = clock([PeriodState(index: 0, startedAt: t0)]);
    expect(c.phase, ClockPhase.running);
    // Da igual cuántas veces se consulte o si la app estuvo en segundo plano:
    expect(c.secondAt(at(12, 34)), 12 * 60 + 34);
    expect(c.clockText(at(12, 34)), '12:34');
    expect(c.clockText(at(90)), '35+55'); // 5400 s: muy pasado de la parte
  });

  test('las pausas no cuentan', () {
    final c = clock([
      PeriodState(
        index: 0,
        startedAt: t0,
        pauses: [
          PauseSpan(at(10), at(15)), // 5 min pausados
          PauseSpan(at(20), at(21)), // 1 min pausado
        ],
      ),
    ]);
    expect(c.phase, ClockPhase.running);
    expect(c.secondAt(at(30)), (30 - 6) * 60);
  });

  test('pausa abierta: el reloj está congelado', () {
    final c = clock([
      PeriodState(index: 0, startedAt: t0, pauses: [PauseSpan(at(10))]),
    ]);
    expect(c.phase, ClockPhase.paused);
    expect(c.secondAt(at(10)), 600);
    expect(c.secondAt(at(50)), 600); // pasan 40 min reales y no avanza
  });

  test('tiempo añadido: 35+2', () {
    final c = clock([PeriodState(index: 0, startedAt: t0)]);
    expect(c.clockText(at(35)), '35:00');
    expect(c.clockText(at(35, 1)), '35+1');
    expect(c.clockText(at(36, 30)), '35+2');
    expect(c.minuteLabel(36 * 60 + 30, 0), "35+2'");
    expect(c.minuteLabel(22 * 60 + 59, 0), "22'");
  });

  test('2.ª parte: acumulativa desde el minuto configurado', () {
    final c = clock([
      PeriodState(index: 0, startedAt: t0, endedAt: at(37)), // se alargó 2 min
      PeriodState(index: 1, startedAt: at(52)),
    ]);
    expect(c.phase, ClockPhase.running);
    expect(c.offsetOf(1), 35 * 60);
    expect(c.secondAt(at(52)), 35 * 60); // empieza en 35:00, no en 37:00
    expect(c.clockText(at(62, 15)), '45:15');
    // Tiempo añadido de la 2.ª parte: 70+n
    expect(c.clockText(at(52 + 36)), '70+1');
  });

  test('entre partes el reloj queda congelado en el fin de la parte', () {
    final p0 = PeriodState(index: 0, startedAt: t0, endedAt: at(35));
    final c = clock([p0]);
    expect(c.phase, ClockPhase.betweenPeriods);
    expect(c.hasNextPeriod, isTrue);
    expect(c.secondAt(at(100)), 35 * 60);
    expect(c.periodEndSecond(p0), 35 * 60);
  });

  test('terminar la parte estando en pausa no cuenta la pausa', () {
    final p = PeriodState(
      index: 0,
      startedAt: t0,
      endedAt: at(40),
      pauses: [PauseSpan(at(30))],
    ); // pausa abierta al terminar
    expect(clock([p]).elapsedInPeriod(p, at(99)), 30 * 60);
  });

  test('partido terminado', () {
    final c = clock([
      PeriodState(index: 0, startedAt: t0, endedAt: at(35)),
      PeriodState(index: 1, startedAt: at(50), endedAt: at(85)),
    ], finished: true);
    expect(c.phase, ClockPhase.finished);
    expect(c.hasNextPeriod, isFalse);
  });

  group('MinutesCalculator', () {
    test('suma de tramos aunque entre y salga varias veces', () {
      // Entra 0' - Sale 22' | Entra 40' - Sale 58' -> 40 min
      final s = MinutesCalculator.playedSeconds([
        (0, 22 * 60),
        (40 * 60, 58 * 60),
      ], 0);
      expect(MinutesCalculator.minutes(s), 40);
    });

    test('un tramo abierto cuenta hasta ahora', () {
      final s = MinutesCalculator.playedSeconds([(0, 600), (1200, null)], 1500);
      expect(s, 600 + 300);
    });

    test('el tiempo añadido de la 1.ª parte no se duplica con la 2.ª', () {
      // 1.ª parte de 37 min (tramo 0-2220) y 2.ª desde 35:00 hasta 70:00.
      final s = MinutesCalculator.playedSeconds([
        (0, 37 * 60),
        (35 * 60, 70 * 60),
      ], 0);
      expect(MinutesCalculator.minutes(s), 72); // tiempo real jugado
    });
  });
}
