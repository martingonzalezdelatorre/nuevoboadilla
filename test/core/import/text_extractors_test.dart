import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:banquillo/core/import/text_extractors.dart';
import 'package:banquillo/features/match_setup/domain/calendar_import.dart';
import 'package:banquillo/features/teams/domain/roster_import.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _xlsx({required List<String> shared, required String sheetRows}) {
  final zip = Archive()
    ..addFile(
      ArchiveFile.bytes(
        'xl/sharedStrings.xml',
        utf8.encode(
          '<sst>${shared.map((s) => '<si><t>$s</t></si>').join()}</sst>',
        ),
      ),
    )
    ..addFile(
      ArchiveFile.bytes(
        'xl/worksheets/sheet1.xml',
        utf8.encode('<worksheet><sheetData>$sheetRows</sheetData></worksheet>'),
      ),
    );
  return Uint8List.fromList(ZipEncoder().encode(zip));
}

void main() {
  group('csvToText', () {
    test('detecta ; y salta la fila de títulos', () {
      final text = csvToText(
        'Nº;Apellidos;Nombre\n7;GARCIA RUIZ;MARCOS\n9;SANZ;MARIO\n',
      );
      expect(text, '7, GARCIA RUIZ, MARCOS\n9, SANZ, MARIO');
      final players = parseRoster(text);
      expect(players.map((p) => p.number), [7, 9]);
      expect(players.first.fullName, 'Marcos Garcia Ruiz');
    });

    test('decodeText cae a Latin-1 si no es UTF-8', () {
      expect(decodeText(latin1.encode('MUÑOZ, JOSÉ')), 'MUÑOZ, JOSÉ');
    });
  });

  group('xlsxToText', () {
    test('lee la primera hoja con celdas en blanco y números', () {
      final bytes = _xlsx(
        shared: [
          'Dorsal',
          'Apellidos',
          'Nombre',
          'GARCIA RUIZ',
          'MARCOS',
          'SANZ',
          'MARIO',
        ],
        sheetRows: '''
<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c><c r="C1" t="s"><v>2</v></c></row>
<row r="2"><c r="A2"><v>7</v></c><c r="B2" t="s"><v>3</v></c><c r="C2" t="s"><v>4</v></c></row>
<row r="3"><c r="B3" t="s"><v>5</v></c><c r="C3" t="s"><v>6</v></c></row>''',
      );
      expect(xlsxToText(bytes), '7, GARCIA RUIZ, MARCOS\nSANZ, MARIO');
    });
  });

  group('htmlToText', () {
    test('un calendario web se lee igual que al copiarlo', () {
      const page = '''
<html><head><style>.x{}</style><script>var a = 1;</script></head><body>
<div class="jornada"><h3>JORNADA 11 (24-10-2026)</h3>
  <div class="partido">
    <div><img alt="Escudo equipo local"><span>C.D. LOCAL</span></div>
    <div>0 - 5</div><a>VER ACTA</a>
    <div><span>C.D. VISITANTE</span><img alt="Escudo equipo visitante"></div>
  </div>
</div></body></html>''';
      final text = htmlToText(page);
      expect(text, isNot(contains('var a')));
      final matches = parseCalendar(text);
      expect(matches, hasLength(1));
      expect(matches.single.home, 'C.D. Local');
      expect(matches.single.away, 'C.D. Visitante');
      expect(matches.single.played, isTrue);
    });
  });

  group('ocrLinesToText', () {
    OcrLine line(String t, double left, double top) =>
        OcrLine(text: t, left: left, top: top, bottom: top + 20);

    test('une las celdas de la misma fila aunque vengan desordenadas', () {
      final text = ocrLinesToText([
        line('GARCIA RUIZ', 60, 100),
        line('SANZ', 60, 130),
        line('7', 10, 101),
        line('MARCOS', 200, 99),
        line('9', 10, 131),
        line('MARIO', 200, 132),
      ]);
      expect(text, '7, GARCIA RUIZ, MARCOS\n9, SANZ, MARIO');
    });

    test('con separador de salto cada celda va en su línea', () {
      final text = ocrLinesToText([
        line('C.D. LOCAL', 10, 100),
        line('0 - 5', 150, 101),
        line('C.D. VISITANTE', 250, 99),
      ], cellSeparator: '\n');
      expect(text, 'C.D. LOCAL\n0 - 5\nC.D. VISITANTE');
    });
  });
}
