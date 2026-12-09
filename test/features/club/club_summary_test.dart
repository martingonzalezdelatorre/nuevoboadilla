import 'package:banquillo/app/main_shell.dart';
import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('acumula victorias, empates y derrotas por semana', () {
    final weeks = seasonProgress([
      ClubResult(DateTime(2026, 9, 20, 10), 0, 2), // domingo
      ClubResult(DateTime(2026, 9, 12, 10), 3, 1), // sábado
      ClubResult(DateTime(2026, 9, 19, 12), 1, 1), // sábado
    ]);
    expect(
      [for (final w in weeks) (w.week.day, w.wins, w.draws, w.losses)],
      [(7, 1, 0, 0), (14, 1, 1, 1)],
    );
  });

  test('las jornadas de una liga cuentan como una competición', () {
    expect(
      competitionCount([
        'Liga Regional · Jornada 1',
        'Liga Regional · Jornada 2',
        'Copa',
        '',
        null,
      ]),
      2,
    );
  });

  test('categorías de menor a mayor edad', () {
    expect(teamsByCategory(['Juvenil', '', 'Alevín', 'Juvenil']), {
      'Alevín': 1,
      'Juvenil': 2,
      'Sin categoría': 1,
    });
  });

  test('el menú lateral marca la sección de cada ruta', () {
    expect(sideIndexFor('/club'), 1);
    expect(sideIndexFor('/teams/1'), 2);
    expect(sideIndexFor('/teams/1/matches/2'), 3);
    expect(sideIndexFor('/teams/1/matches/2/live'), 4);
    expect(sideIndexFor('/teams/1/stats'), 5);
    expect(sideIndexFor('/settings/club'), 1);
    expect(sideIndexFor('/reports'), 6);
    expect(sideIndexFor('/settings'), 7);
  });
}
