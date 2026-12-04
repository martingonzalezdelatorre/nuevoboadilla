import 'package:banquillo_core/banquillo_core.dart';

/// Jugador leído de una lista pegada, aún sin guardar.
class ImportEntry {
  const ImportEntry({
    required this.firstName,
    required this.lastName,
    required this.number,
    required this.alreadyInRoster,
  });

  final String firstName;
  final String lastName;
  final int number;

  /// Ya está en la plantilla (o repetido en la propia lista): no se importa.
  final bool alreadyInRoster;

  String get fullName => '$firstName $lastName'.trim();

  Player toPlayer(int teamId) => Player(
    teamId: teamId,
    firstName: firstName,
    lastName: lastName,
    defaultNumber: number,
  );
}

/// Convierte una lista de texto en jugadores, uno por línea.
///
/// Formatos admitidos: `APELLIDOS, NOMBRE` o `Nombre Apellidos`, con un
/// dorsal opcional delante (`7 APELLIDOS, NOMBRE`). A quien no traiga dorsal
/// se le asigna el primero libre.
List<ImportEntry> parseRoster(String text, {List<Player> roster = const []}) {
  final known = {for (final p in roster) _key(p.fullName)};
  final lines = <({String first, String last, int? number, bool repeated})>[];

  // Dorsal leído en una línea suelta (`7`), que vale para la línea siguiente
  // si esta no trae el suyo: el OCR a veces separa la celda del dorsal.
  int? pending;

  for (var line in text.split('\n')) {
    line = line.trim();

    final alone = RegExp(r'^(\d{1,2})\s*[.)\-;,]?$').firstMatch(line);
    if (alone != null) {
      pending = int.parse(alone.group(1)!);
      continue;
    }

    int? number;
    final prefix = RegExp(r'^(\d+)\s*[.)\-;,\t ]\s*').firstMatch(line);
    if (prefix != null) {
      final n = int.parse(prefix.group(1)!);
      // "1. Nombre" también puede ser numeración de lista; se toma como dorsal.
      if (n <= 99) number = n;
      line = line.substring(prefix.end);
    } else {
      // Dorsal al final de la fila: `APELLIDOS, NOMBRE, 7`.
      final suffix = RegExp(r'[\s,;\t]+(\d{1,2})$').firstMatch(line);
      if (suffix != null) {
        number = int.parse(suffix.group(1)!);
        line = line.substring(0, suffix.start);
      }
    }

    final String first;
    final String last;
    final comma = line.indexOf(',');
    if (comma >= 0) {
      last = _clean(line.substring(0, comma));
      first = _clean(line.substring(comma + 1));
    } else {
      final words = _clean(line).split(' ');
      first = words.first;
      last = words.skip(1).join(' ');
    }
    if (first.isEmpty && last.isEmpty) continue;
    number ??= pending;
    pending = null;

    // El nombre es obligatorio: si solo hay un dato, se usa como nombre.
    final f = _capitalize(first.isEmpty ? last : first);
    final l = first.isEmpty ? '' : _capitalize(last);
    lines.add((
      first: f,
      last: l,
      number: number,
      repeated: !known.add(_key('$f $l'.trim())),
    ));
  }

  final used = {
    for (final p in roster.where((p) => p.active)) p.defaultNumber,
    for (final e in lines)
      if (!e.repeated && e.number != null) e.number!,
  };
  var next = 1;
  int freeNumber() {
    while (used.contains(next) && next < 99) {
      next++;
    }
    used.add(next);
    return next;
  }

  return [
    for (final e in lines)
      ImportEntry(
        firstName: e.first,
        lastName: e.last,
        number: e.number ?? (e.repeated ? 0 : freeNumber()),
        alreadyInRoster: e.repeated,
      ),
  ];
}

String _clean(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Clave para comparar nombres sin distinguir mayúsculas ni tildes.
String _key(String name) {
  const from = 'áéíóúü';
  const to = 'aeiouu';
  var s = _clean(name).toLowerCase();
  for (var i = 0; i < from.length; i++) {
    s = s.replaceAll(from[i], to[i]);
  }
  return s;
}

/// Pasa "GARCÍA DE LA O" a "García de la O" (para dar de alta jugadores leídos
/// de un acta, que vienen en mayúsculas).
String capitalizeName(String s) => _capitalize(s);

/// Pasa "GARCÍA DE LA O" a "García de la O". Respeta lo que ya venga con
/// mayúsculas y minúsculas mezcladas.
String _capitalize(String s) {
  if (s != s.toUpperCase() && s != s.toLowerCase()) return s;
  const particles = {'de', 'del', 'la', 'las', 'los', 'y'};
  final words = s.toLowerCase().split(' ');
  return [
    for (var i = 0; i < words.length; i++)
      i > 0 && particles.contains(words[i])
          ? words[i]
          : words[i].replaceAllMapped(
              RegExp(r"(^|[-'])(\p{L})", unicode: true),
              (m) => '${m[1]}${m[2]!.toUpperCase()}',
            ),
  ].join(' ');
}
