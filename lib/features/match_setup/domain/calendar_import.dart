import 'dart:convert';

import '../../../core/import/text_extractors.dart';
import '../../club/domain/club_repository.dart';

/// Partido leído de un calendario de competición.
class CalendarMatch {
  const CalendarMatch({
    required this.round,
    required this.date,
    required this.home,
    required this.away,
    required this.played,
    this.score = '-',
    this.time,
  });

  final int round; // jornada
  final DateTime date; // sin hora
  final String home;
  final String away;
  final bool played; // el calendario ya trae resultado
  final String score; // "2 - 1", o "-" si no se ha jugado

  /// Goles del local y del visitante, si el partido está jugado.
  ({int home, int away})? get goals {
    final m = RegExp(r'^(\d+)\s*-\s*(\d+)$').firstMatch(score.trim());
    return m == null ? null : (home: int.parse(m[1]!), away: int.parse(m[2]!));
  }

  /// Hora de comienzo si el calendario la indica (la web a veces no la
  /// tiene aún); con `null` se usa la hora provisional elegida.
  final ({int hour, int minute})? time;
}

/// Lee un calendario venga como venga: la página web de la federación (que
/// lleva los datos en un JSON, con hora y fecha reales de cada partido), el
/// texto de una página cualquiera o el texto copiado de ella. Devuelve los
/// partidos y el texto legible que se muestra al usuario.
({List<CalendarMatch> matches, String text}) readCalendar(String raw) {
  final fromPage = parseFederationPage(raw);
  if (fromPage.isNotEmpty) {
    return (matches: fromPage, text: calendarToText(fromPage));
  }
  final text = looksLikeHtml(raw) ? htmlToText(raw) : raw;
  return (matches: parseCalendar(text), text: text);
}

/// Página de calendario de la RFFM (Next.js): los partidos van en el JSON de
/// `__NEXT_DATA__`, en `props.pageProps.calendar.rounds`, cada uno con su
/// fecha, hora y goles. Devuelve vacío si la página no tiene esa forma.
List<CalendarMatch> parseFederationPage(String html) {
  final script = RegExp(
    r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>',
    dotAll: true,
  ).firstMatch(html);
  if (script == null) return const [];
  try {
    final data = jsonDecode(script[1]!) as Map<String, dynamic>;
    final rounds =
        (((data['props'] as Map)['pageProps'] as Map)['calendar']
                as Map)['rounds']
            as List;
    final date = RegExp(r'(\d{1,2})-(\d{1,2})-(\d{4})');
    DateTime? day(Object? s) {
      final m = date.firstMatch('$s');
      return m == null
          ? null
          : DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
    }

    final result = <CalendarMatch>[];
    for (final r in rounds.cast<Map<String, dynamic>>()) {
      final round = int.parse('${r['codjornada']}');
      final roundDay = day(r['jornada']);
      for (final e in (r['equipos'] as List).cast<Map<String, dynamic>>()) {
        final matchDay = day(e['fecha']) ?? roundDay;
        final home = '${e['equipo_local'] ?? ''}'.trim();
        final away = '${e['equipo_visitante'] ?? ''}'.trim();
        if (matchDay == null || home.isEmpty || away.isEmpty) continue;
        final gh = '${e['goles_casa'] ?? ''}'.trim();
        final ga = '${e['goles_visitante'] ?? ''}'.trim();
        final hour = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('${e['hora']}');
        result.add(
          CalendarMatch(
            round: round,
            date: matchDay,
            home: _teamName(home),
            away: _teamName(away),
            played: gh.isNotEmpty && ga.isNotEmpty,
            score: gh.isNotEmpty && ga.isNotEmpty ? '$gh - $ga' : '-',
            time: hour == null
                ? null
                : (hour: int.parse(hour[1]!), minute: int.parse(hour[2]!)),
          ),
        );
      }
    }
    return result;
  } on Object {
    return const [];
  }
}

/// Calendario en el mismo formato de texto que se copia de la web: una
/// cabecera por jornada y fecha, y cada partido en tres líneas.
String calendarToText(List<CalendarMatch> matches) {
  final out = StringBuffer();
  (int, DateTime)? current;
  for (final m in matches) {
    if (current != (m.round, m.date)) {
      current = (m.round, m.date);
      final d = m.date;
      out.writeln(
        'JORNADA ${m.round} (${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-${d.year})',
      );
    }
    out
      ..writeln(m.home)
      ..writeln(m.score)
      ..writeln(m.away);
  }
  return out.toString().trim();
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
          score: lines[i],
        ),
      );
    }
  }
  return result;
}

/// Equipos del calendario que son del club [club] (el nombre guardado al
/// empezar): «C.D. Nuevo Boadilla 'M'» y «Nuevo Boadilla 'B'» son de «Nuevo
/// Boadilla». Se compara sin mayúsculas, tildes, puntuación ni espacios, y sin
/// prefijos como «C.D.» o «Club Deportivo», que unos escriben y otros no.
List<String> clubTeams(List<String> teams, String? club) {
  final key = _clubKey(club ?? '');
  if (key.isEmpty) return const [];
  return [
    for (final t in teams)
      if (_compact(t).contains(key)) t,
  ];
}

/// Equipo propio dentro del calendario, o `null` si no hay una coincidencia
/// clara y hay que preguntar. Se busca el equipo del club guardado: si es uno
/// solo, ese. Si el club tiene varios («'M'», «'B'»…), se elige el que lleve
/// la letra o número que también aparece en el nombre del equipo de la app
/// ([teamName], p. ej. «Infantil M»), si solo uno encaja.
String? detectTeam(List<String> teams, {String? club, String? teamName}) {
  final candidates = clubTeams(teams, club);
  if (candidates.length == 1) return candidates.single;
  if (candidates.isEmpty || teamName == null) return null;

  final words = normalizeClubName(teamName).split(' ').toSet();
  final byTag = [
    for (final t in candidates)
      if (normalizeClubName(t).split(' ').last case final tag
          when tag.length <= 2 && words.contains(tag))
        t,
  ];
  return byTag.length == 1 ? byTag.single : null;
}

String _compact(String s) => normalizeClubName(s).replaceAll(' ', '');

String _clubKey(String club) {
  final spaced = normalizeClubName(club).replaceFirst(
    RegExp(r'^(club deportivo|club|c d e|c d|c f|a d|u d|cde|cd|cf|ad|ud) '),
    '',
  );
  return spaced.replaceAll(' ', '');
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
