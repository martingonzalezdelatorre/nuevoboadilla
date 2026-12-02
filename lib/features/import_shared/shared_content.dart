import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../match_setup/domain/calendar_import.dart';

/// Qué se está importando.
enum ImportKind { roster, calendar }

/// Contenido recibido desde otra app con «Compartir»: un texto/enlace o un
/// archivo (imagen, Excel, CSV…) ya copiado a una carpeta temporal.
class SharedContent {
  const SharedContent({this.text, this.filePath});
  final String? text;
  final String? filePath;

  /// Primer elemento útil de lo compartido, o `null` si no hay nada.
  static SharedContent? fromMedia(List<SharedMediaFile> media) {
    for (final m in media) {
      switch (m.type) {
        case SharedMediaType.text:
        case SharedMediaType.url:
          if (m.path.trim().isNotEmpty) return SharedContent(text: m.path);
        case SharedMediaType.image:
        case SharedMediaType.file:
          return SharedContent(filePath: m.path);
        case SharedMediaType.video:
          break;
      }
    }
    return null;
  }

  /// Tipo probable: un calendario si el texto trae jornadas; una imagen o
  /// archivo no se puede saber sin leerlo, y se supone lista de jugadores.
  ImportKind get guessedKind {
    final t = text;
    if (t != null && (parseCalendar(t).isNotEmpty || _link(t) != null)) {
      return ImportKind.calendar;
    }
    return ImportKind.roster;
  }

  /// Enlace contenido en el texto compartido (el navegador comparte
  /// «Título\nhttps://…»), si es lo único que trae.
  static String? _link(String text) {
    final match = RegExp(r'https?://\S+').firstMatch(text);
    return match?.group(0);
  }

  /// Enlace a descargar cuando el texto compartido no es el contenido en sí.
  String? get link {
    final t = text;
    if (t == null || parseCalendar(t).isNotEmpty) return null;
    return _link(t);
  }
}
