/// Partido leído de un calendario de competición pegado como texto.
class CalendarMatch {
  const CalendarMatch({
    required this.round,
    required this.date,
    required this.home,
    required this.away,
    required this.played,
  });

  final int round; // jornada
  final DateTime date; // sin hora
  final String home;
  final String away;
  final bool played; // el calendario ya trae resultado
}

/// Lee el calendario tal como se copia de la web de la federación:
///
/// ```
/// JORNADA 11 (24-10-2026)
/// Escudo equipo local
/// EQUIPO LOCAL
/// 0 - 5          (o solo "-" si no se ha jugado)
/// VER ACTA
/// EQUIPO VISITANTE
/// Escudo equipo visitante
/// ```
List<CalendarMatch> parseCalendar(String text) {
  final header = RegExp(
    r'^JORNADA\s+(\d+)\s*\((\d{1,2})-(\d{1,2})-(\d{4})\)',
    caseSensitive: false,
  );
  final score = RegExp(r'^(\d+\s*)?-(\s*\d+)?$');
  final noise = RegExp(r'^(escudo\b.*|ver acta)$', caseSensitive: false);
  final lines = [
    for (final l in text.split('\n'))
      if (l.trim().isNotEmpty && !noise.hasMatch(l.trim())) l.trim(),
  ];

  // Al copiar la web, el número de jornada sale repetido ("11" es la 1 y
  // "1010" la 10). Solo se deshace si ocurre en todas las cabeceras.
  final numbers = [
    for (final l in lines)
      if (header.firstMatch(l) case final m?) m[1]!,
  ];
  final doubled = numbers.every(
    (n) =>
        n.length.isEven &&
        n.substring(0, n.length ~/ 2) == n.substring(n.length ~/ 2),
  );

  final result = <CalendarMatch>[];
  int? round;
  DateTime? date;
  for (var i = 0; i < lines.length; i++) {
    final h = header.firstMatch(lines[i]);
    if (h != null) {
      final n = h[1]!;
      round = int.parse(doubled ? n.substring(0, n.length ~/ 2) : n);
      date = DateTime(int.parse(h[4]!), int.parse(h[3]!), int.parse(h[2]!));
    } else if (date != null &&
        score.hasMatch(lines[i]) &&
        i > 0 &&
        i + 1 < lines.length &&
        !header.hasMatch(lines[i - 1]) &&
        !header.hasMatch(lines[i + 1])) {
      result.add(
        CalendarMatch(
          round: round!,
          date: date,
          home: _teamName(lines[i - 1]),
          away: _teamName(lines[i + 1]),
          played: lines[i] != '-',
        ),
      );
    }
  }
  return result;
}

/// Equipos que aparecen en el calendario, en orden alfabético.
List<String> calendarTeams(List<CalendarMatch> matches) => {
  for (final m in matches) ...[m.home, m.away],
}.toList()..sort();

/// Pasa "C.D. PUERTA DE MADRID 'D'" a "C.D. Puerta de Madrid 'D'",
/// respetando siglas y números romanos.
String _teamName(String raw) {
  final words = raw.replaceAll(RegExp(r'\s+'), ' ').split(' ');
  const particles = {'DE', 'DEL', 'LA', 'LAS', 'LOS', 'Y'};
  const acronyms = {'AD', 'CD', 'CDE', 'CF', 'EF', 'EFM', 'UD'};
  final keep = RegExp(r"[.&']|^[IVX]+$");
  return [
    for (var i = 0; i < words.length; i++)
      if (keep.hasMatch(words[i]) || acronyms.contains(words[i]))
        words[i]
      else if (i > 0 && particles.contains(words[i]))
        words[i].toLowerCase()
      else
        words[i].toLowerCase().replaceAllMapped(
          RegExp(r'(^|-)(\p{L})', unicode: true),
          (m) => '${m[1]}${m[2]!.toUpperCase()}',
        ),
  ].join(' ');
}
