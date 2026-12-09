import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:banquillo/core/import/text_extractors.dart';

@JS('banquilloOcr')
external JSPromise<JSString> _ocr(JSUint8Array bytes);

Future<List<OcrLine>> recognizeImage(Uint8List bytes) async {
  final json = (await _ocr(bytes.toJS).toDart).toDart;
  return [
    for (final l in jsonDecode(json) as List<dynamic>)
      OcrLine(
        text: l['text'] as String,
        left: (l['left'] as num).toDouble(),
        top: (l['top'] as num).toDouble(),
        bottom: (l['bottom'] as num).toDouble(),
      ),
  ];
}
