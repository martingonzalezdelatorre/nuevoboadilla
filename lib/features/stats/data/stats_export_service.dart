import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/app_localizations.dart';
import 'package:banquillo_core/banquillo_core.dart';

/// Exportación de las estadísticas totales de la temporada: PDF, CSV y JSON.
/// La entrega del archivo (compartir/guardar) la hace `ExportService.deliver`.
class StatsExportService {
  // ------------------------------------------------------------------ JSON ---

  /// JSON con los mismos datos que el PDF y el CSV (toda la tabla):
  /// `{"estadisticas": {"Nombre jugador": {"partidos convocados": X,
  /// "partidos totales": X, "dorsal": X, ...}, ...}}`.
  ///
  /// "partidos totales" es el número de partidos terminados de la temporada.
  /// Si dos jugadores tienen el mismo nombre se les añade el dorsal para que
  /// la clave no se pise.
  static String buildJson(
    List<PlayerSeasonStats> stats, {
    required int totalMatches,
  }) {
    final names = [for (final s in stats) s.player.fullName];
    final entries = <String, Object>{};
    for (var i = 0; i < stats.length; i++) {
      final s = stats[i];
      var key = names[i];
      if (names.where((n) => n == key).length > 1) {
        key = '$key (#${s.player.defaultNumber})';
      }
      entries[key] = {
        'partidos convocados': s.called,
        'partidos totales': totalMatches,
        'dorsal': s.player.defaultNumber,
        'titularidades': s.starts,
        'minutos': s.minutes,
        'media minutos': double.parse(s.avgMinutes.toStringAsFixed(1)),
        'goles': s.goals,
        'asistencias': s.assists,
        'amarillas': s.yellows,
        'rojas': s.reds,
      };
    }
    return const JsonEncoder.withIndent(
      '  ',
    ).convert({'estadisticas': entries});
  }

  // ------------------------------------------------------------------- CSV ---

  /// CSV para Excel (separador ';' y BOM UTF-8) con toda la tabla.
  static String buildCsv(List<PlayerSeasonStats> stats, AppLocalizations l) {
    return excel.encode([_headers(l), ..._rows(stats)]);
  }

  /// Cabecera y filas de la tabla completa (igual que en pantalla).
  static List<String> _headers(AppLocalizations l) => [
    l.csvNumber,
    l.csvPlayer,
    l.colCalled,
    l.colStarts,
    l.colMinutes,
    l.colAvg,
    l.colGoals,
    l.colAssists,
    l.colYellow,
    l.colRed,
  ];

  static List<List<Object>> _rows(List<PlayerSeasonStats> stats) => [
    for (final s in stats)
      [
        s.player.defaultNumber,
        s.player.fullName,
        s.called,
        s.starts,
        s.minutes,
        s.avgMinutes.toStringAsFixed(1),
        s.goals,
        s.assists,
        s.yellows,
        s.reds,
      ],
  ];

  // ------------------------------------------------------------------- PDF ---

  static Future<Uint8List> buildPdf(
    List<PlayerSeasonStats> stats,
    AppLocalizations l, {
    required String teamName,
    required int totalMatches,
  }) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text(
            '$teamName · ${l.seasonStats}',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(l.finishedMatchesCount(totalMatches)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: _headers(l),
            data: _rows(stats),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellAlignments: {
              for (var i = 0; i < 10; i++)
                i: i == 1 ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
            },
            headerAlignments: {
              for (var i = 0; i < 10; i++)
                i: i == 1 ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
            },
            columnWidths: {
              0: const pw.FixedColumnWidth(28),
              1: const pw.FlexColumnWidth(),
            },
          ),
          pw.SizedBox(height: 8),
          pw.Text(l.statsLegend, style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
    return doc.save();
  }
}
