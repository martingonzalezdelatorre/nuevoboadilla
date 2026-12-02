import 'dart:typed_data';

/// Contrato de acceso a los datos del club.
abstract class ClubRepository {
  /// Nombre oficial del club; `null` mientras no se haya introducido.
  Stream<String?> watchClubName();
  Future<void> setClubName(String name);

  /// Escudo del club (bytes de la imagen); `null` si no tiene.
  Stream<Uint8List?> watchClubCrest();

  /// Guarda el escudo; con `null` se quita.
  Future<void> setClubCrest(Uint8List? bytes);
}

/// Limpia el nombre tecleado: sin espacios sobrantes al principio, al final
/// ni repetidos en medio.
String cleanClubName(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Forma comparable de un nombre (sin mayúsculas, tildes, puntuación ni
/// espacios repetidos). Sirve para filtrar por club más adelante, p. ej. para
/// saber si un partido importado es del club aunque lo escriban «C.D. Boadilla»
/// o «cd boadilla».
String normalizeClubName(String raw) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  // Puntos y apóstrofos se pegan («C.D.» = «cd»); el resto separa palabras.
  final lower = raw.toLowerCase().replaceAll(RegExp(r"[.'’]"), '');
  final out = StringBuffer();
  for (final r in lower.runes) {
    final ch = String.fromCharCode(r);
    final i = from.indexOf(ch);
    if (i >= 0) {
      out.write(to[i]);
    } else if (RegExp(r'[a-z0-9]').hasMatch(ch)) {
      out.write(ch);
    } else {
      out.write(' '); // puntuación y espacios
    }
  }
  return out.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}
