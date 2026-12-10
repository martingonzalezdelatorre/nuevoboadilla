import 'dart:ui' as ui;

import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show GlobalKey;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/match_summary.dart';
import '../presentation/summary_text.dart';

/// Exportación del resumen: PDF, imagen y CSV, y entrega al usuario
/// (compartir en móvil; guardar/descargar en web y escritorio).
class ExportService {
  // ------------------------------------------------------------------ PDF ---

  static Future<Uint8List> buildPdf(MatchSummary s, AppLocalizations l) async {
    // Roboto incluida como asset: soporta tildes, ª, ¿ y guiones.
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
    );

    pw.Widget h(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
      child: pw.Text(
        t,
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (_) => [
          pw.Text(
            '${s.homeName}  ${s.resultText}  ${s.awayName}',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            [
              summaryDate(s.date),
              if ((s.competition ?? '').isNotEmpty) s.competition!,
            ].join(' · '),
          ),
          h(l.scorers),
          if (s.scorers.isEmpty)
            pw.Text(l.noScorers)
          else
            for (final g in s.scorers) pw.Text(scorerText(l, g)),
          h(l.cardsTitle),
          if (s.cards.isEmpty)
            pw.Text(l.noCards)
          else
            for (final c in s.cards)
              pw.Text(
                "${c.minute}  ${c.red ? l.redCard : l.yellowCard}: ${c.number} ${c.name}",
              ),
          h(l.timelineTitle),
          if (s.timeline.isEmpty)
            pw.Text(l.noEvents)
          else
            pw.TableHelper.fromTextArray(
              headers: [l.minute, ''],
              data: [
                for (final e in s.timeline) [e.minute, timelineText(l, e)],
              ],
              cellAlignment: pw.Alignment.centerLeft,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              columnWidths: {
                0: const pw.FixedColumnWidth(50),
                1: const pw.FlexColumnWidth(),
              },
            ),
          h(l.minutesTable),
          pw.TableHelper.fromTextArray(
            headers: [
              '#',
              l.colPlayer,
              l.csvStints,
              l.colMinutes,
              l.colGoals,
              l.colAssists,
              l.colYellow,
              l.colRed,
            ],
            data: [
              for (final r in s.rows)
                [
                  r.number,
                  '${r.name}${r.starter ? ' *' : ''}',
                  stintsText(l, r),
                  r.minutes,
                  r.goals,
                  r.assists,
                  r.yellows,
                  r.red ? l.yes : '',
                ],
            ],
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellAlignment: pw.Alignment.centerLeft,
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(4),
              3: const pw.FixedColumnWidth(32),
              4: const pw.FixedColumnWidth(24),
              5: const pw.FixedColumnWidth(24),
              6: const pw.FixedColumnWidth(26),
              7: const pw.FixedColumnWidth(26),
            },
          ),
          pw.SizedBox(height: 6),
          pw.Text('* ${l.starter}', style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
    return doc.save();
  }

  // ------------------------------------------------------------------ CSV ---

  /// CSV para Excel (separador ';' y BOM UTF-8): tabla de minutos por jugador.
  static String buildCsv(MatchSummary s, AppLocalizations l) {
    final rows = <List<dynamic>>[
      [
        l.csvNumber,
        l.csvPlayer,
        l.csvRole,
        l.csvStints,
        l.csvMinutes,
        l.csvGoals,
        l.csvAssists,
        l.csvYellows,
        l.csvRed,
      ],
      for (final r in s.rows)
        [
          r.number,
          r.name,
          r.starter ? l.starter : l.substitute,
          stintsText(l, r),
          r.minutes,
          r.goals,
          r.assists,
          r.yellows,
          r.red ? l.yes : '',
        ],
    ];
    return excel.encode(rows);
  }

  // ---------------------------------------------------------------- imagen ---

  /// Captura un RepaintBoundary como PNG.
  static Future<Uint8List> captureImage(GlobalKey key) async {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  // --------------------------------------------------------------- entrega ---

  /// Android/iOS: abre la hoja de compartir. Web y escritorio: guarda/descarga
  /// el archivo. Devuelve la ruta guardada (o null si se ha compartido).
  static Future<String?> deliver(
    Uint8List bytes, {
    required String baseName,
    required String ext,
    required MimeType mime,
    required String mimeString,
  }) async {
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (mobile) {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, mimeType: mimeString, name: '$baseName.$ext'),
          ],
          fileNameOverrides: ['$baseName.$ext'],
        ),
      );
      return null;
    }
    return FileSaver.instance.saveFile(
      name: baseName,
      bytes: bytes,
      fileExtension: ext,
      mimeType: mime,
    );
  }
}
