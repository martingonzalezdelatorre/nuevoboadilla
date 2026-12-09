import 'package:banquillo/features/reports/data/results_csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resultados en orden de fecha y sin fórmulas', () {
    ResultLine line(String rival, int day) => ResultLine(
      team: 'Juvenil A',
      date: DateTime(2026, 11, day),
      isHome: day.isEven,
      opponent: rival,
      ourScore: 2,
      rivalScore: 1,
    );
    final csv = buildResultsCsv([line('=HIPERVINCULO()', 20), line('Rayo', 7)]);
    final rows = csv.trim().split(RegExp(r'\r?\n'));
    expect(rows, hasLength(3));
    expect(rows[1], contains('07/11/2026'));
    expect(rows[1], contains('Rayo'));
    expect(rows[2], contains("'=HIPERVINCULO()"));
  });
}
