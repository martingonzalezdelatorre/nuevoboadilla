import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart' show MimeType;

import '../../summary/data/export_service.dart';

/// Un partido terminado en el informe de resultados.
class ResultLine {
  const ResultLine({
    required this.team,
    required this.date,
    required this.isHome,
    required this.opponent,
    required this.ourScore,
    required this.rivalScore,
    this.competition,
  });

  final String team;
  final DateTime date;
  final bool isHome;
  final String opponent;
  final String? competition;
  final int ourScore;
  final int rivalScore;
}

/// CSV para Excel (separador ';' y BOM UTF-8), del más antiguo al más reciente.
String buildResultsCsv(List<ResultLine> lines) {
  // Un texto que empiece como una fórmula no debe ejecutarse en la hoja.
  String safe(String value) =>
      value.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$value" : value;
  String two(int n) => n.toString().padLeft(2, '0');
  final sorted = [...lines]..sort((a, b) => a.date.compareTo(b.date));
  return excel.encode([
    [
      'Equipo',
      'Fecha',
      'Campo',
      'Rival',
      'Competición',
      'Goles a favor',
      'Goles en contra',
    ],
    for (final r in sorted)
      [
        safe(r.team),
        '${two(r.date.day)}/${two(r.date.month)}/${r.date.year}',
        r.isHome ? 'Local' : 'Visitante',
        safe(r.opponent),
        safe(r.competition ?? ''),
        r.ourScore,
        r.rivalScore,
      ],
  ]);
}

/// Guarda o comparte el CSV; devuelve la ruta si se conoce.
Future<String?> deliverCsv(String csv, String baseName) =>
    ExportService.deliver(
      Uint8List.fromList(utf8.encode(csv)),
      baseName: baseName,
      ext: 'csv',
      mime: MimeType.csv,
      mimeString: 'text/csv',
    );
