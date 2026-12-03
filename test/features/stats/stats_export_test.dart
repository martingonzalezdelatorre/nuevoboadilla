import 'dart:convert';

import 'package:banquillo/features/stats/data/stats_export_service.dart';
import 'package:banquillo/features/stats/domain/season_stats.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:banquillo/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

PlayerSeasonStats _s(String first, String last, int n, int called) =>
    PlayerSeasonStats(
      player: Player(
        teamId: 1,
        firstName: first,
        lastName: last,
        defaultNumber: n,
      ),
      called: called,
    );

void main() {
  pdfCsvTests();
  test('JSON con el formato pedido', () {
    final json = StatsExportService.buildJson([
      _s('Ana', 'Pérez', 1, 3),
      _s('Luis', 'Gómez', 2, 5),
    ], totalMatches: 6);
    final map = jsonDecode(json) as Map<String, dynamic>;
    expect(map.keys, ['estadisticas']);
    final jug = map['estadisticas'] as Map<String, dynamic>;
    expect(jug.keys, ['Ana Pérez', 'Luis Gómez']);
    // Mismos datos que la tabla (PDF y CSV), empezando por los dos pedidos.
    expect(jug['Ana Pérez'], {
      'partidos convocados': 3,
      'partidos totales': 6,
      'dorsal': 1,
      'titularidades': 0,
      'minutos': 0,
      'media minutos': 0.0,
      'goles': 0,
      'asistencias': 0,
      'amarillas': 0,
      'rojas': 0,
    });
    expect((jug['Ana Pérez'] as Map).keys.take(2), [
      'partidos convocados',
      'partidos totales',
    ]);
  });

  test('JSON: nombres repetidos no se pisan', () {
    final json = StatsExportService.buildJson([
      _s('Ana', 'Pérez', 1, 3),
      _s('Ana', 'Pérez', 7, 2),
    ], totalMatches: 4);
    final jug = (jsonDecode(json) as Map)['estadisticas'] as Map;
    expect(jug.length, 2);
  });
}

void pdfCsvTests() {
  final l = AppLocalizationsEs();
  final stats = [_s('Ana', 'Pérez', 1, 3), _s('Luis', 'Gómez', 2, 5)];

  testWidgets('PDF se genera', (tester) async {
    final bytes = (await tester.runAsync(
      () => StatsExportService.buildPdf(
        stats,
        l,
        teamName: 'Infantil A',
        totalMatches: 6,
      ),
    ))!;
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('CSV con cabecera y una fila por jugador', () {
    final lines = StatsExportService.buildCsv(
      stats,
      l,
    ).trim().split(RegExp(r'\r?\n'));
    expect(lines.length, 3);
    // Todas las columnas de la tabla: dorsal, jugador y 8 estadísticas.
    expect(lines[0].split(';').length, 10);
    expect(lines[1], contains('1;Ana Pérez;3;0;0;0.0;0;0;0;0'));
  });
}
