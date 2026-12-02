import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:xml/xml.dart';

/// Los extractores de este fichero convierten lo que llega de cualquier origen
/// (archivo, web, foto…) en el mismo texto, una fila por línea, que ya
/// entienden `parseRoster` y `parseCalendar`. No tocan disco ni red.

/// Decodifica bytes de un archivo de texto: UTF-8 y, si no lo es, Latin-1
/// (lo habitual en CSV guardados desde Excel en Windows).
String decodeText(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Filas de una tabla a texto: cada fila en una línea y las celdas separadas
/// por coma, de modo que `7 | GARCIA RUIZ | MARCOS` queda como
/// `7, GARCIA RUIZ, MARCOS`. Se salta una primera fila de títulos
/// («Nº, Nombre, Apellidos»…).
String tableToText(List<List<String>> rows) {
  final cleaned = [
    for (final row in rows)
      [
        for (final cell in row)
          if (cell.trim().isNotEmpty) cell.trim(),
      ],
  ].where((r) => r.isNotEmpty).toList();
  if (cleaned.isNotEmpty && _isHeader(cleaned.first)) cleaned.removeAt(0);
  return cleaned.map((r) => r.join(', ')).join('\n');
}

final _headerWord = RegExp(
  r'^(n[º°o.]?|n[uú]m(ero)?\.?|dorsal|nombre|apellidos?|jugad[oa]res?|alias|'
  r'equipo|posici[oó]n|fecha|categor[ií]a)$',
  caseSensitive: false,
);

bool _isHeader(List<String> row) => row.every(_headerWord.hasMatch);

/// CSV (coma, punto y coma o tabulador, se detecta solo).
String csvToText(String csvText) {
  final rows = csv.decode(csvText);
  return tableToText([
    for (final r in rows) [for (final c in r) '$c'],
  ]);
}

/// Primera hoja de un .xlsx. Un xlsx es un zip de XML: se leen las cadenas
/// compartidas y las celdas de la primera hoja.
String xlsxToText(Uint8List bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);

  XmlDocument? xml(String path) {
    final file = zip.findFile(path);
    final data = file?.readBytes();
    return data == null ? null : XmlDocument.parse(utf8.decode(data));
  }

  final shared = <String>[
    ...?xml('xl/sharedStrings.xml')
        ?.findAllElements('si')
        .map((si) => si.findAllElements('t').map((t) => t.innerText).join()),
  ];

  final sheetPath = ([
    for (final f in zip)
      if (RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(f.name)) f.name,
  ]..sort((a, b) => _sheetNumber(a).compareTo(_sheetNumber(b)))).firstOrNull;
  final sheet = sheetPath == null ? null : xml(sheetPath);
  if (sheet == null) return '';

  final rows = <List<String>>[];
  for (final row in sheet.findAllElements('row')) {
    final cells = <int, String>{};
    var next = 0;
    for (final c in row.findElements('c')) {
      final ref = c.getAttribute('r');
      final column = ref == null ? next : _columnIndex(ref);
      next = column + 1;
      final type = c.getAttribute('t');
      final v = c.getElement('v')?.innerText;
      final String text;
      if (type == 's' && v != null) {
        final i = int.tryParse(v);
        text = i != null && i < shared.length ? shared[i] : '';
      } else if (type == 'inlineStr') {
        text = c.findAllElements('t').map((t) => t.innerText).join();
      } else if (v != null) {
        final d = double.tryParse(v);
        text = d != null && d == d.roundToDouble() ? '${d.toInt()}' : v;
      } else {
        text = '';
      }
      cells[column] = text;
    }
    final order = cells.keys.toList()..sort();
    rows.add([for (final k in order) cells[k]!]);
  }
  return tableToText(rows);
}

int _sheetNumber(String path) =>
    int.parse(RegExp(r'sheet(\d+)\.xml$').firstMatch(path)![1]!);

/// "C7" → 2 (columna, base 0).
int _columnIndex(String ref) {
  var n = 0;
  for (final unit in ref.toUpperCase().codeUnits) {
    if (unit < 65 || unit > 90) break;
    n = n * 26 + (unit - 64);
  }
  return n - 1;
}

/// ¿Es una página web (y no un texto copiado)?
bool looksLikeHtml(String text) => RegExp(
  r'<(!doctype|html|head|body)\b',
  caseSensitive: false,
).hasMatch(text);

const _blockTags = {
  'address', 'article', 'aside', 'blockquote', 'br', 'dd', 'div', 'dl', 'dt',
  'fieldset', 'figcaption', 'figure', 'footer', 'form', 'h1', 'h2', 'h3', 'h4',
  'h5', 'h6', 'header', 'hr', 'li', 'main', 'nav', 'ol', 'p', 'pre', 'section',
  'table', 'td', 'th', 'tr', 'ul', //
};

/// Texto visible de una página web, con un salto de línea por cada bloque
/// (div, fila, celda…), que es lo que se obtiene al seleccionar y copiar la
/// página. Los escudos (`<img alt>`) salen como su texto alternativo.
String htmlToText(String source) {
  final doc = html_parser.parse(source);
  final out = StringBuffer();

  void walk(dom.Node node) {
    if (node is dom.Text) {
      out.write(node.text.replaceAll(RegExp(r'\s+'), ' '));
      return;
    }
    if (node is dom.Element) {
      final tag = node.localName;
      if (const {'script', 'style', 'noscript', 'head', 'svg'}.contains(tag)) {
        return;
      }
      if (tag == 'img') {
        final alt = node.attributes['alt'];
        if (alt != null && alt.trim().isNotEmpty) out.write('\n$alt\n');
        return;
      }
      final block = _blockTags.contains(tag);
      if (block) out.write('\n');
      node.nodes.forEach(walk);
      if (block) out.write('\n');
      return;
    }
    node.nodes.forEach(walk);
  }

  walk(doc.body ?? doc);
  return [
    for (final line in out.toString().split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ].join('\n');
}

/// Línea de texto reconocida en una imagen, con su posición.
class OcrLine {
  const OcrLine({
    required this.text,
    required this.left,
    required this.top,
    required this.bottom,
  });
  final String text;
  final double left;
  final double top;
  final double bottom;

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;
}

/// Ordena las líneas de un OCR en orden de lectura: de arriba abajo y, dentro
/// de la misma fila, de izquierda a derecha. Las celdas de una misma fila se
/// unen con [cellSeparator] (', ' para una tabla de jugadores) o van cada una
/// en su línea ('\n', para el calendario).
String ocrLinesToText(List<OcrLine> lines, {String cellSeparator = ', '}) {
  final sorted = [...lines]..sort((a, b) => a.centerY.compareTo(b.centerY));
  final rows = <List<OcrLine>>[];
  for (final line in sorted) {
    final row = rows.isEmpty ? null : rows.last;
    if (row != null) {
      final center =
          row.map((l) => l.centerY).reduce((a, b) => a + b) / row.length;
      final height =
          row.map((l) => l.height).reduce((a, b) => a + b) / row.length;
      if ((line.centerY - center).abs() < height * 0.5) {
        row.add(line);
        continue;
      }
    }
    rows.add([line]);
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.left.compareTo(b.left)))
          .map((l) => l.text.trim())
          .where((t) => t.isNotEmpty)
          .join(cellSeparator),
  ].where((l) => l.isNotEmpty).join('\n');
}
