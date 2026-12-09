import 'dart:typed_data';

import 'package:banquillo/core/import/text_extractors.dart';

/// Fuera del navegador (pruebas) no hay OCR.
Future<List<OcrLine>> recognizeImage(Uint8List bytes) =>
    throw UnsupportedError('El OCR solo está en el navegador.');
