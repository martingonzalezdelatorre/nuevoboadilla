import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/summary/data/export_service.dart';
import 'package:banquillo/features/summary/domain/match_summary.dart';
import 'package:banquillo/features/summary/presentation/summary_text.dart';
import 'package:banquillo/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l = AppLocalizationsEs();
  setUpAll(() => initializeDateFormatting('es'));

  final summary = MatchSummary(
    teamName: 'Infantil',
    opponent: 'Atlético Ñandú',
    date: DateTime(2026, 11, 30, 10),
    isHome: true,
    competition: 'Jornada 5',
    finished: true,
    ourScore: 2,
    rivalScore: 1,
    scorers: const [
      ScorerLine(number: 9, name: 'Leo Gil', minutes: ["12'", "43'"]),
    ],
    cards: const [CardLine(number: 4, name: 'Ana', minute: "28'", red: false)],
    timeline: const [
      TimelineLine(
        minute: "12'",
        type: EventType.goal,
        player: '9 Leo Gil',
        other: '2 Ana',
      ),
      TimelineLine(
        minute: "22'",
        type: EventType.substitution,
        player: '3 Pedro',
        other: '8 Luis',
      ),
    ],
    rows: const [
      PlayerMinutes(
        number: 3,
        name: 'Pedro Ruiz',
        starter: true,
        stints: [
          StintLabel(enter: "0'", exit: "22'"),
          StintLabel(enter: "40'", exit: "58'"),
        ],
        minutes: 40,
        goals: 0,
        assists: 0,
        yellows: 1,
        red: false,
      ),
      PlayerMinutes(
        number: 10,
        name: 'Suplente; con "comillas"',
        starter: false,
        stints: [],
        minutes: 0,
        goals: 0,
        assists: 0,
        yellows: 0,
        red: true,
      ),
    ],
  );

  test('texto de tramos: Entra 0\' – Sale 22\' | Entra 40\' – Sale 58\'', () {
    expect(
      stintsText(l, summary.rows.first),
      "Entra 0' – Sale 22' | Entra 40' – Sale 58'",
    );
  });

  test('nombre de archivo seguro', () {
    final n = summaryFileName(summary);
    expect(n, startsWith('resumen_'));
    expect(n, endsWith('_20261130'));
    expect(RegExp(r'^[a-z0-9_]+$').hasMatch(n), isTrue);
  });

  test('CSV: BOM, separador ; y escape de comillas', () {
    final csv = ExportService.buildCsv(summary, l);
    expect(csv.startsWith('﻿'), isTrue); // Excel lo necesita para las tildes
    final lines = csv
        .split(RegExp(r'\r?\n'))
        .where((x) => x.isNotEmpty)
        .toList();
    expect(lines.length, 3);
    expect(lines.first, contains('Dorsal;Jugador;Rol;Tramos;Minutos'));
    expect(lines[1], contains("3;Pedro Ruiz;TITULAR;"));
    expect(
      lines[1],
      contains("Entra 0' – Sale 22' | Entra 40' – Sale 58';40;"),
    );
    // Campo con ; y comillas: entre comillas y con las comillas dobladas.
    expect(lines[2], contains('"Suplente; con ""comillas"""'));
    expect(lines[2], endsWith('Sí'));
  });

  test('PDF: se genera con acentos y empieza con %PDF', () async {
    final bytes = await ExportService.buildPdf(summary, l);
    expect(bytes.length, greaterThan(1500));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
