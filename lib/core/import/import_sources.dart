import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'text_extractors.dart';

/// Por qué no se pudo leer un origen de importación.
enum ImportError {
  /// No hay nada en el portapapeles.
  emptyClipboard,

  /// El archivo es de un tipo que no se sabe leer (p. ej. PDF).
  unsupportedFile,

  /// El OCR de fotos solo existe en el móvil/tablet.
  noOcr,

  /// El archivo, la foto o la página no contenían texto.
  nothingRead,

  /// La página no se pudo descargar.
  network,
}

class ImportException implements Exception {
  const ImportException(this.error);
  final ImportError error;

  @override
  String toString() => 'ImportException($error)';
}

/// Orígenes desde los que se puede cargar el texto a importar. Todos acaban
/// devolviendo texto, una fila por línea, que luego lee el mismo parser que
/// cuando se pega a mano. `null` significa que el usuario canceló.
class ImportSources {
  const ImportSources._();

  /// El OCR (ML Kit) solo está disponible en Android e iOS.
  static bool get ocrAvailable =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static const textExtensions = {'txt', 'csv', 'tsv', 'html', 'htm'};
  static const imageExtensions = {'png', 'jpg', 'jpeg', 'webp', 'bmp'};

  static Future<String> clipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (text.trim().isEmpty) {
      throw const ImportException(ImportError.emptyClipboard);
    }
    return text;
  }

  /// Elige un archivo (texto, CSV, Excel, página guardada o imagen).
  static Future<String?> file({String cellSeparator = ', '}) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: [...textExtensions, 'xlsx', ...imageExtensions],
    );
    if (picked == null) return null;
    return fromBytes(
      await picked.readAsBytes(),
      extension: (picked.extension ?? '').toLowerCase(),
      path: picked.path,
      cellSeparator: cellSeparator,
    );
  }

  /// Lee un archivo ya presente en disco (p. ej. recibido con «Compartir»).
  static Future<String> fromFile(
    String path, {
    required String extension,
    String cellSeparator = ', ',
  }) async => fromBytes(
    await File(path).readAsBytes(),
    extension: extension,
    path: path,
    cellSeparator: cellSeparator,
  );

  /// Convierte el contenido de un archivo en texto según su extensión.
  /// Con una imagen hace falta su [path] para el OCR.
  static Future<String> fromBytes(
    Uint8List bytes, {
    required String extension,
    String? path,
    String cellSeparator = ', ',
  }) async {
    final String text;
    if (extension == 'xlsx') {
      text = xlsxToText(bytes);
    } else if (extension == 'csv' || extension == 'tsv') {
      text = csvToText(decodeText(bytes));
    } else if (extension == 'html' || extension == 'htm') {
      text = htmlToText(decodeText(bytes));
    } else if (extension == 'txt') {
      text = decodeText(bytes);
    } else if (imageExtensions.contains(extension)) {
      // El OCR lee de un fichero real; si el selector solo dio el contenido
      // (URI de Android), se guarda antes en una carpeta temporal.
      var file = path;
      if (file == null) {
        final temp = File(
          '${Directory.systemTemp.path}/import_${DateTime.now().microsecondsSinceEpoch}.$extension',
        );
        await temp.writeAsBytes(bytes);
        file = temp.path;
      }
      text = await recognize(file, cellSeparator: cellSeparator);
    } else {
      throw const ImportException(ImportError.unsupportedFile);
    }
    if (text.trim().isEmpty) {
      throw const ImportException(ImportError.nothingRead);
    }
    return text;
  }

  /// Hace una foto o elige una imagen de la galería y lee su texto.
  static Future<String?> photo(
    ImageSource source, {
    String cellSeparator = ', ',
  }) async {
    if (!ocrAvailable) throw const ImportException(ImportError.noOcr);
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null) return null;
    return recognize(picked.path, cellSeparator: cellSeparator);
  }

  /// OCR de una imagen: texto en orden de lectura, con las celdas de una misma
  /// fila unidas por [cellSeparator].
  static Future<String> recognize(
    String path, {
    String cellSeparator = ', ',
  }) async {
    if (!ocrAvailable) throw const ImportException(ImportError.noOcr);
    final recognizer = TextRecognizer();
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      final text = ocrLinesToText([
        for (final block in result.blocks)
          for (final line in block.lines)
            OcrLine(
              text: line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              bottom: line.boundingBox.bottom,
            ),
      ], cellSeparator: cellSeparator);
      if (text.trim().isEmpty) {
        throw const ImportException(ImportError.nothingRead);
      }
      return text;
    } finally {
      await recognizer.close();
    }
  }

  /// Descarga una página web y devuelve su HTML tal cual. Quien la usa decide
  /// cómo leerla: el calendario aprovecha los datos que lleva la página de la
  /// federación (`readCalendar`) y, para otras páginas, pasa a texto con
  /// `htmlToText`.
  static Future<String> url(String address, {http.Client? client}) async {
    var uri = Uri.tryParse(address.trim());
    if (uri != null && !uri.hasScheme) {
      uri = Uri.tryParse('https://${address.trim()}');
    }
    if (uri == null || !uri.hasAuthority) {
      throw const ImportException(ImportError.network);
    }
    final c = client ?? http.Client();
    try {
      final response = await c.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw const ImportException(ImportError.network);
      }
      final text = decodeText(response.bodyBytes);
      if (text.trim().isEmpty) {
        throw const ImportException(ImportError.nothingRead);
      }
      return text;
    } on ImportException {
      rethrow;
    } on Exception {
      throw const ImportException(ImportError.network);
    } finally {
      if (client == null) c.close();
    }
  }
}
