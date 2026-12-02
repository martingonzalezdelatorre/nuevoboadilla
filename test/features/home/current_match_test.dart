import 'package:banquillo/features/home/presentation/menu_pages.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 30, 12);
  MatchInfo match(int day, [MatchStatus status = MatchStatus.scheduled]) =>
      MatchInfo(
        id: day,
        teamId: 1,
        opponent: 'Rival',
        date: DateTime(2026, 11, day, 10),
        status: status,
      );

  test('prioriza el partido en juego', () {
    final r = pickCurrentMatch([
      match(30),
      match(2, MatchStatus.inProgress),
    ], now);
    expect(r!.id, 2);
  });

  test('si no, el programado más próximo desde hoy', () {
    expect(pickCurrentMatch([match(35), match(20), match(30)], now)!.id, 30);
  });

  test('sin futuros, el programado pasado más reciente', () {
    expect(pickCurrentMatch([match(10), match(20)], now)!.id, 20);
    expect(pickCurrentMatch([match(10, MatchStatus.finished)], now), isNull);
  });
}
