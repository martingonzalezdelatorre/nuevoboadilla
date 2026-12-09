import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart' show MimeType;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../summary/data/export_service.dart';
import '../data/stats_export_service.dart';
import '../domain/season_stats.dart';

enum SeasonExportFormat { pdf, csv, json }

String _slug(String s) {
  final slug = s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return slug.isEmpty ? 'equipo' : slug;
}

/// Exporta las estadísticas de temporada de un equipo y avisa del resultado.
Future<void> exportSeasonStats(
  BuildContext context,
  SeasonExportFormat format,
  List<PlayerSeasonStats> stats, {
  required String teamName,
  required int totalMatches,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final today = DateFormat('yyyyMMdd').format(DateTime.now());
    final base = 'estadisticas_${_slug(teamName)}_$today';
    final Uint8List bytes;
    final String ext;
    final MimeType mime;
    final String mimeString;
    switch (format) {
      case SeasonExportFormat.pdf:
        bytes = await StatsExportService.buildPdf(
          stats,
          l,
          teamName: teamName,
          totalMatches: totalMatches,
        );
        (ext, mime, mimeString) = ('pdf', MimeType.pdf, 'application/pdf');
      case SeasonExportFormat.csv:
        // El codec de Excel ya antepone el BOM UTF-8.
        bytes = Uint8List.fromList(
          utf8.encode(StatsExportService.buildCsv(stats, l)),
        );
        (ext, mime, mimeString) = ('csv', MimeType.csv, 'text/csv');
      case SeasonExportFormat.json:
        bytes = Uint8List.fromList(
          utf8.encode(
            StatsExportService.buildJson(stats, totalMatches: totalMatches),
          ),
        );
        (ext, mime, mimeString) = ('json', MimeType.json, 'application/json');
    }
    final path = await ExportService.deliver(
      bytes,
      baseName: base,
      ext: ext,
      mime: mime,
      mimeString: mimeString,
    );
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            path == null || path.isEmpty ? l.savedGeneric : l.savedTo(path),
          ),
        ),
      );
  } catch (e) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.exportError('$e'))));
  }
}
