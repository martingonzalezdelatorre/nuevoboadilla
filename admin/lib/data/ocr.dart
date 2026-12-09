/// Lectura de texto en imágenes: en el navegador con `web/ocr.js`.
library;

export 'ocr_unsupported.dart' if (dart.library.js_interop) 'ocr_web.dart';
