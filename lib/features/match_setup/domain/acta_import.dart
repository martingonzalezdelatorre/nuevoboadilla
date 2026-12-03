import 'dart:convert';
import 'dart:math' as math;

import '../../../core/import/text_extractors.dart';
import '../../club/domain/club_repository.dart' show normalizeClubName;
import '../../match_live/domain/live_match.dart' show EventType;
import '../../teams/domain/roster_import.dart' show capitalizeName;
import '../../teams/domain/team.dart';
import 'calendar_import.dart' show clubTeams;
import 'match_setup.dart';

// ---------------------------------------------------------------------------
// ACTA DE LA FEDERACIÓN (lo que se lee)
// ---------------------------------------------------------------------------

/// Jugador del acta, en la lista de titulares o de suplentes.
class ActaPlayer {
  const ActaPlayer({
    this.code,
    required this.number,
    required this.name,
    required this.starter,
  });

  /// Código del jugador en la federación (solo viene en la página web).
  final String? code;
  final int number;

  /// «APELLIDOS, NOMBRE», tal como lo escribe la federación.
  final String name;
  final bool starter;
}

/// Cambio anotado en el acta (solo lo traen las categorías mayores).
class ActaSub {
  const ActaSub({
    required this.minute,
    this.inCode,
    this.inNumber,
    required this.inName,
    this.outCode,
    this.outNumber,
    required this.outName,
  });
  final int minute;
  final String? inCode;
  final int? inNumber;
  final String inName;
  final String? outCode;
  final int? outNumber;
  final String outName;
}

/// Gol del acta. [type]: 100 gol, 101 penalti, 102 en propia puerta (el gol
/// se anota en la lista del equipo que lo marcó contra sí mismo).
class ActaGoal {
  const ActaGoal({this.code, required this.name, this.minute, this.type = 100});
  final String? code;
  final String name;
  final int? minute;
  final int type;

  bool get isOwnGoal => type == 102;
}

/// Tarjeta del acta. Una segunda amarilla trae [secondYellow] y supone roja.
class ActaCard {
  const ActaCard({
    this.code,
    required this.name,
    this.minute,
    this.red = false,
    this.secondYellow = false,
  });
  final String? code;
  final String name;
  final int? minute;
  final bool red;
  final bool secondYellow;
}

/// Un equipo del acta.
class ActaSide {
  const ActaSide({
    required this.team,
    required this.score,
    this.players = const [],
    this.subs = const [],
    this.goals = const [],
    this.cards = const [],
  });
  final String team;
  final int score;
  final List<ActaPlayer> players;
  final List<ActaSub> subs;
  final List<ActaGoal> goals;
  final List<ActaCard> cards;
}

/// Acta de un partido, ya leída.
class Acta {
  const Acta({
    this.competition,
    this.round,
    this.date,
    this.time,
    required this.home,
    required this.away,
    this.cardsApproximate = false,
  });
  final String? competition; // «PRIMERA JUVENIL»
  final int? round;
  final DateTime? date;
  final ({int hour, int minute})? time;
  final ActaSide home;
  final ActaSide away;

  /// Leída de texto o de una foto: no se distingue la amarilla de la roja (el
  /// texto solo trae el minuto), así que todas las tarjetas salen amarillas.
  final bool cardsApproximate;
}

int? _int(Object? v) => int.tryParse('${v ?? ''}'.trim());

/// «31» → 31, «45+2» → 45, «» → null.
int? _minute(Object? v) =>
    int.tryParse(RegExp(r'^\d+').firstMatch('${v ?? ''}'.trim())?[0] ?? '');

/// Lee un acta venga como venga: la página web de la federación (que lleva
/// todos los datos en un JSON), o el texto de la página o de una foto/captura
/// de ella. `null` si no parece un acta.
Acta? readActa(String raw) {
  final page = parseFederationActa(raw);
  if (page != null) return page;
  return parseActaText(looksLikeHtml(raw) ? htmlToText(raw) : raw);
}

/// Acta de la RFFM (Next.js): el partido va en el JSON de `__NEXT_DATA__`, en
/// `props.pageProps.game`. Devuelve `null` si la página no tiene esa forma.
Acta? parseFederationActa(String html) {
  final script = RegExp(
    r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>',
    dotAll: true,
  ).firstMatch(html);
  if (script == null) return null;
  try {
    final data = jsonDecode(script[1]!) as Map<String, dynamic>;
    final game =
        ((data['props'] as Map)['pageProps'] as Map)['game']
            as Map<String, dynamic>;
    if (game['jugadores_equipo_local'] is! List) return null;

    List<Map<String, dynamic>> list(String key) => [
      for (final e in (game[key] as List? ?? const []))
        (e as Map).cast<String, dynamic>(),
    ];

    ActaSide side(String s) {
      return ActaSide(
        team: '${game['equipo_$s']}'.trim(),
        score: _int(game['goles_$s']) ?? 0,
        players: [
          for (final p in list('jugadores_equipo_$s'))
            ActaPlayer(
              code: '${p['codjugador'] ?? ''}'.trim(),
              number: _int(p['dorsal']) ?? 0,
              name: '${p['nombre_jugador']}'.trim(),
              starter: '${p['titular']}' == '1',
            ),
        ],
        subs: [
          for (final e in list('sustituciones_equipo_$s'))
            if (_minute(e['minuto']) != null)
              ActaSub(
                minute: _minute(e['minuto'])!,
                inCode: '${e['codjugador_entra'] ?? ''}'.trim(),
                inNumber: _int(e['entradorsal']),
                inName: '${e['nombre_jugador_entra']}'.trim(),
                outCode: '${e['codjugador_sale'] ?? ''}'.trim(),
                outNumber: _int(e['saledorsal']),
                outName: '${e['nombre_jugador_sale']}'.trim(),
              ),
        ],
        goals: [
          for (final e in list('goles_equipo_$s'))
            ActaGoal(
              code: '${e['codjugador'] ?? ''}'.trim(),
              name: '${e['nombre_jugador']}'.trim(),
              minute: _minute(e['minuto']),
              type: _int(e['tipo_gol']) ?? 100,
            ),
        ],
        cards: [
          for (final e in list('tarjetas_equipo_$s'))
            ActaCard(
              code: '${e['codjugador'] ?? ''}'.trim(),
              name: '${e['nombre_jugador']}'.trim(),
              minute: _minute(e['minuto']),
              red: '${e['codigo_tipo_amonestacion']}' == '101',
              secondYellow: '${e['segunda_amarilla']}' == '1',
            ),
        ],
      );
    }

    final date = RegExp(
      r'(\d{1,2})-(\d{1,2})-(\d{4})',
    ).firstMatch('${game['fecha']}');
    final time = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('${game['hora']}');
    final acta = Acta(
      competition: '${game['nombre_competicion'] ?? ''}'.trim(),
      round: _int(game['jornada']),
      date: date == null
          ? null
          : DateTime(
              int.parse(date[3]!),
              int.parse(date[2]!),
              int.parse(date[1]!),
            ),
      time: time == null
          ? null
          : (hour: int.parse(time[1]!), minute: int.parse(time[2]!)),
      home: side('local'),
      away: side('visitante'),
    );
    if (acta.home.players.isEmpty && acta.away.players.isEmpty) return null;
    return acta;
  } on Object {
    return null;
  }
}

// ---------------------------------------------------------------------------
// ACTA EN TEXTO (copiada de la página, o leída de una foto con OCR)
// ---------------------------------------------------------------------------

enum _Kind { number, minute, score, name }

class _Atom {
  const _Atom(this.kind, this.text, [this.value = 0, this.value2 = 0]);
  final _Kind kind;
  final String text;
  final int value;
  final int value2; // segundo número de un marcador
}

final _numberAtom = RegExp(r'^\d{1,3}$');
final _minuteAtom = RegExp(
  r"^\(?\s*(\d{1,3})(?:\s*\+\s*\d{1,2})?\s*['’´′`]\s*\)?$|^\(\s*(\d{1,3})\s*\)$",
);
final _scoreAtom = RegExp(r'^(\d{1,2})\s*[-–]\s*(\d{1,2})$');
final _trailingMinutes = RegExp(
  r"^(.*?\S)\s+((?:\(?\s*\d{1,3}(?:\s*\+\s*\d{1,2})?\s*['’´′`]\s*\)?\s*)+)$",
);

_Atom? _atom(String s) {
  final t = s.trim();
  if (t.isEmpty) return null;
  final score = _scoreAtom.firstMatch(t);
  if (score != null) {
    return _Atom(
      _Kind.score,
      t,
      int.parse(score[1]!),
      int.parse(score[2]!),
    );
  }
  if (_numberAtom.hasMatch(t)) return _Atom(_Kind.number, t, int.parse(t));
  final minute = _minuteAtom.firstMatch(t);
  if (minute != null) {
    return _Atom(_Kind.minute, t, int.parse(minute[1] ?? minute[2]!));
  }
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(t)) return null;
  return _Atom(_Kind.name, t);
}

/// Parte una línea en sus datos: el OCR a veces junta dorsal, nombre y minutos
/// en una sola línea («25 MONREAL ROBERTO, PABLO (31')»).
List<_Atom> _atoms(String line) {
  final whole = _atom(line);
  if (whole != null && whole.kind != _Kind.name) return [whole];
  var rest = line.trim();
  final head = <_Atom>[];
  final tail = <_Atom>[];

  final lead = RegExp(
    r'^(\d{1,3})\s+(?=\p{L})',
    unicode: true,
  ).firstMatch(rest);
  if (lead != null) {
    head.add(_Atom(_Kind.number, lead[1]!, int.parse(lead[1]!)));
    rest = rest.substring(lead.end);
  }
  final end = RegExp(r'\s+(\d{1,3})$').firstMatch(rest);
  if (end != null) {
    tail.add(_Atom(_Kind.number, end[1]!, int.parse(end[1]!)));
    rest = rest.substring(0, end.start);
  }
  final minuteAtoms = <_Atom>[];
  final mins = _trailingMinutes.firstMatch(rest);
  if (mins != null) {
    rest = mins[1]!;
    for (final m in RegExp(
      r"(\d{1,3})(?:\s*\+\s*\d{1,2})?\s*['’´′`]",
    ).allMatches(mins[2]!)) {
      minuteAtoms.add(_Atom(_Kind.minute, m[1]!, int.parse(m[1]!)));
    }
  }
  final name = _atom(rest);
  if (name == null || name.kind != _Kind.name) return const [];
  return [...head, name, ...minuteAtoms, ...tail];
}

class _Row {
  int? homeNumber;
  String? homeName;
  final homeMinutes = <int>[];
  String? awayName;
  final awayMinutes = <int>[];
  int? awayNumber;
}

/// Filas de titulares o suplentes. En la página cada fila es
/// `dorsal local · nombre local · minutos · nombre visitante · minutos ·
/// dorsal visitante`; el equipo con menos jugadores deja su lado vacío.
List<_Row> _playerRows(List<_Atom> atoms) {
  final rows = <_Row>[];
  var i = 0;
  void minutes(List<int> into) {
    while (i < atoms.length && atoms[i].kind == _Kind.minute) {
      into.add(atoms[i].value);
      i++;
    }
  }

  while (i < atoms.length) {
    final row = _Row();
    final a = atoms[i];
    if (a.kind == _Kind.number) {
      if (i + 1 < atoms.length && atoms[i + 1].kind == _Kind.name) {
        row.homeNumber = a.value;
        row.homeName = atoms[i + 1].text;
        i += 2;
        minutes(row.homeMinutes);
      } else {
        i++; // dorsal suelto
        continue;
      }
    } else if (a.kind != _Kind.name) {
      i++; // minuto o marcador suelto
      continue;
    }
    if (i < atoms.length && atoms[i].kind == _Kind.name) {
      row.awayName = atoms[i].text;
      i++;
      minutes(row.awayMinutes);
      if (i < atoms.length && atoms[i].kind == _Kind.number) {
        row.awayNumber = atoms[i].value;
        i++;
      }
    }
    rows.add(row);
  }
  return rows;
}

final _heading = RegExp(
  r'^(titulares|suplentes|sustituciones|cuerpo t[eé]cnico|goles|[aá]rbitros|'
  r'terreno de juego|observaciones|incidencias|tarjetas)$',
  caseSensitive: false,
  unicode: true,
);

/// Acta tal como sale al copiar la página de la federación (o de una foto o
/// captura suya leída con OCR). No distingue tarjetas amarillas de rojas ni
/// los goles en propia puerta, porque en la página son iconos.
Acta? parseActaText(String raw) {
  final lines = [
    for (final l in raw.split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];
  final headings = <String, int>{};
  for (var i = 0; i < lines.length; i++) {
    final m = _heading.firstMatch(lines[i]);
    if (m != null) headings.putIfAbsent(m[1]!.toLowerCase(), () => i);
  }
  final startersAt = headings['titulares'];
  if (startersAt == null) return null;

  // Líneas de una sección, hasta la siguiente.
  List<String> section(String name) {
    final start = headings[name];
    if (start == null) return const [];
    final next = [
      for (final i in headings.values)
        if (i > start) i,
    ];
    final end = next.isEmpty ? lines.length : next.reduce(math.min);
    return lines.sublist(start + 1, end);
  }

  List<_Atom> atomsOf(List<String> block) => [
    for (final l in block) ..._atoms(l),
  ];

  // Cabecera: competición, jornada, fecha y hora.
  final header = lines.take(startersAt).join('\n');
  final competition = RegExp(
    r'TEMPORADA\s+[\d/\-]+\s*-\s*([^\n]+)',
    caseSensitive: false,
  ).firstMatch(header)?[1]?.trim();
  final round = int.tryParse(
    RegExp(r'JORNADA\s+(\d+)', caseSensitive: false).firstMatch(header)?[1] ??
        '',
  );
  final date = RegExp(r'(\d{1,2})-(\d{1,2})-(\d{4})').firstMatch(header);
  final time = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(header);

  // Nombres de los equipos y filas de jugadores.
  ({String home, String away, List<_Row> rows}) players(String name) {
    final block = section(name);
    final marker = block.indexWhere((l) => l.toUpperCase() == 'JUGADORES');
    final names = marker < 0
        ? <String>[]
        : block
              .take(marker)
              .where((l) => !l.toUpperCase().startsWith('GOL -'))
              .toList();
    final body = marker < 0 ? block : block.skip(marker + 1).toList();
    final legend = body.indexWhere((l) => RegExp(r'^Gol\s*-').hasMatch(l));
    return (
      home: names.isNotEmpty ? names[0] : '',
      away: names.length > 1 ? names[1] : '',
      rows: _playerRows(atomsOf(legend < 0 ? body : body.take(legend).toList())),
    );
  }

  final starters = players('titulares');
  final subsOnBench = players('suplentes');
  final homeName = starters.home.isNotEmpty ? starters.home : subsOnBench.home;
  final awayName = starters.away.isNotEmpty ? starters.away : subsOnBench.away;

  final home = <ActaPlayer>[];
  final away = <ActaPlayer>[];
  // Minutos que acompañan a un jugador: goles o tarjetas.
  final homeMarks = <(String, int)>[];
  final awayMarks = <(String, int)>[];
  void addRows(List<_Row> rows, bool starter) {
    for (final r in rows) {
      if (r.homeName != null) {
        home.add(
          ActaPlayer(
            number: r.homeNumber ?? 0,
            name: r.homeName!,
            starter: starter,
          ),
        );
        for (final m in r.homeMinutes) {
          homeMarks.add((r.homeName!, m));
        }
      }
      if (r.awayName != null) {
        away.add(
          ActaPlayer(
            number: r.awayNumber ?? 0,
            name: r.awayName!,
            starter: starter,
          ),
        );
        for (final m in r.awayMinutes) {
          awayMarks.add((r.awayName!, m));
        }
      }
    }
  }

  addRows(starters.rows, true);
  addRows(subsOnBench.rows, false);
  if (home.isEmpty && away.isEmpty) return null;

  String key(String s) => normalizeClubName(s);
  bool isHome(String name) => home.any((p) => key(p.name) == key(name));
  bool isAway(String name) => away.any((p) => key(p.name) == key(name));

  // Cambios: `dorsal nombre (entra) · dorsal nombre (sale) · minuto`.
  final homeSubs = <ActaSub>[];
  final awaySubs = <ActaSub>[];
  {
    final atoms = atomsOf(section('sustituciones'));
    final pairs = <(int?, String)>[];
    int? number;
    for (final a in atoms) {
      switch (a.kind) {
        case _Kind.number:
          number = a.value;
        case _Kind.name:
          if (a.text.toUpperCase() != 'JUGADORES') pairs.add((number, a.text));
          number = null;
        case _Kind.minute:
          if (pairs.length >= 2) {
            final (inNumber, inName) = pairs[pairs.length - 2];
            final (outNumber, outName) = pairs.last;
            final sub = ActaSub(
              minute: a.value,
              inNumber: inNumber,
              inName: inName,
              outNumber: outNumber,
              outName: outName,
            );
            if (isHome(inName) || isHome(outName)) {
              homeSubs.add(sub);
            } else if (isAway(inName) || isAway(outName)) {
              awaySubs.add(sub);
            }
          }
          pairs.clear();
          number = null;
        case _Kind.score:
          break;
      }
    }
  }

  // Goles: `marcador · (minuto) · nombre`. El lado lo da quién suma.
  final homeGoals = <ActaGoal>[];
  final awayGoals = <ActaGoal>[];
  var homeScore = 0, awayScore = 0;
  {
    int? score0, score1, minute;
    for (final a in atomsOf(section('goles'))) {
      switch (a.kind) {
        case _Kind.score:
          score0 = a.value;
          score1 = a.value2;
        case _Kind.minute:
          minute = a.value;
        case _Kind.name:
          // El lado lo da quién suma en el marcador; si falta, a qué lista
          // de jugadores pertenece.
          bool? forHome;
          if (score0 != null && score0 > homeScore) {
            forHome = true;
          } else if (score1 != null && score1 > awayScore) {
            forHome = false;
          }
          forHome ??= isHome(a.text) ? true : (isAway(a.text) ? false : null);
          final goal = ActaGoal(name: a.text, minute: minute);
          (forHome ?? false ? homeGoals : awayGoals).add(goal);
          if (score0 != null && score1 != null) {
            homeScore = score0;
            awayScore = score1;
          }
          score0 = score1 = minute = null;
        case _Kind.number:
          break;
      }
    }
  }

  // Los minutos que no son de un gol son tarjetas (se suponen amarillas).
  List<ActaCard> cards(List<(String, int)> marks, List<ActaGoal> goals) => [
    for (final (name, minute) in marks)
      if (!goals.any((g) => key(g.name) == key(name) && g.minute == minute))
        ActaCard(name: name, minute: minute),
  ];

  return Acta(
    competition: competition,
    round: round,
    date: date == null
        ? null
        : DateTime(
            int.parse(date[3]!),
            int.parse(date[2]!),
            int.parse(date[1]!),
          ),
    time: time == null
        ? null
        : (hour: int.parse(time[1]!), minute: int.parse(time[2]!)),
    cardsApproximate: true,
    home: ActaSide(
      team: homeName,
      score: homeScore,
      players: home,
      subs: homeSubs,
      goals: homeGoals,
      cards: cards(homeMarks, homeGoals),
    ),
    away: ActaSide(
      team: awayName,
      score: awayScore,
      players: away,
      subs: awaySubs,
      goals: awayGoals,
      cards: cards(awayMarks, awayGoals),
    ),
  );
}

// ---------------------------------------------------------------------------
// QUÉ EQUIPO ES EL NUESTRO
// ---------------------------------------------------------------------------

/// ¿Somos el equipo local del acta? Primero se mira el rival del partido (que
/// ya traía el calendario): el equipo del acta que se llama como él es el
/// otro. Si no sirve, se busca el equipo del club guardado y, si tampoco,
/// se hace caso de si el partido estaba marcado como local.
bool detectOurSideIsHome(
  Acta acta, {
  required String opponent,
  required bool matchIsHome,
  String? club,
}) {
  String compact(String s) => normalizeClubName(s).replaceAll(' ', '');
  final rival = compact(opponent);
  bool isRival(String team) {
    final t = compact(team);
    return t.isNotEmpty &&
        rival.isNotEmpty &&
        (t == rival || t.contains(rival) || rival.contains(t));
  }

  final homeIsRival = isRival(acta.home.team);
  final awayIsRival = isRival(acta.away.team);
  if (homeIsRival != awayIsRival) return awayIsRival;

  final ours = clubTeams([acta.home.team, acta.away.team], club);
  if (ours.length == 1) return ours.single == acta.home.team;
  return matchIsHome;
}

// ---------------------------------------------------------------------------
// REGLAS DE MINUTOS
// ---------------------------------------------------------------------------

/// Cómo se calculan los minutos a partir de un acta.
class ActaRules {
  const ActaRules({
    required this.periodMinutes,
    required this.numPeriods,
    required this.registeredSubs,
  });

  final int periodMinutes;
  final int numPeriods;

  /// Cadete y categorías mayores: el acta trae los cambios con su minuto y
  /// de ellos salen los minutos. Infantil y menores: no se anotan, y a cada
  /// suplente se le dan [unlistedSubstituteMinutes] por partido.
  final bool registeredSubs;

  /// Minutos que se dan a cada suplente cuando el acta no anota los cambios.
  static const unlistedSubstituteMinutes = 25;

  int get periodSeconds => periodMinutes * 60;
  int get totalSeconds => periodSeconds * numPeriods;

  /// Reglas según la competición del acta («PRIMERA JUVENIL», «SEGUNDA
  /// INFANTIL»…) o, si no la reconoce, la categoría del equipo. Con una
  /// categoría desconocida se usan los cambios si el acta los trae. La
  /// duración de la parte solo se cambia en las categorías en que la
  /// federación la fija (juvenil 45', cadete 40'); en el resto se respeta la
  /// del partido.
  static ActaRules forActa({
    String? competition,
    String? teamCategory,
    required bool hasSubs,
    required MatchConfig fallback,
  }) {
    ({int? minutes, bool registered})? byName(String? raw) {
      final s = normalizeClubName(raw ?? '');
      if (s.contains('juvenil')) return (minutes: 45, registered: true);
      if (s.contains('cadete')) return (minutes: 40, registered: true);
      if (RegExp(
        r'infantil|alevin|prebenjamin|benjamin|chupet',
      ).hasMatch(s)) {
        return (minutes: null, registered: false);
      }
      if (RegExp(r'senior|aficionado|preferente|regional').hasMatch(s)) {
        return (minutes: 45, registered: true);
      }
      return null;
    }

    final found = byName(competition) ?? byName(teamCategory);
    return ActaRules(
      periodMinutes: found?.minutes ?? fallback.periodMinutes,
      numPeriods: fallback.numPeriods,
      registeredSubs: found?.registered ?? hasSubs,
    );
  }
}

// ---------------------------------------------------------------------------
// PLAN DE IMPORTACIÓN (lo que se guarda)
// ---------------------------------------------------------------------------

/// Tramo de un jugador en el campo.
class PlannedStint {
  PlannedStint(this.enter, this.exit, this.period, this.closedByPeriod);
  final int enter;
  final int exit;
  final int period;
  final bool closedByPeriod;
}

/// Jugador convocado en el acta, con sus tramos.
class PlannedPlayer {
  PlannedPlayer({
    this.existing,
    this.created,
    required this.number,
    required this.role,
  });

  /// Jugador que ya está en la plantilla.
  final Player? existing;

  /// Jugador del acta que no está en la plantilla: se da de alta.
  final Player? created;

  /// Dorsal del acta.
  final int number;
  final PlayerRole role;
  bool sentOff = false;
  int yellowCount = 0;
  final stints = <PlannedStint>[];

  Player get player => existing ?? created!;
  bool get isNew => existing == null;

  int get seconds => stints.fold(0, (t, s) => t + (s.exit - s.enter));
  int get minutes => seconds ~/ 60;
}

/// Evento del partido a guardar. Los jugadores van por posición en
/// [ActaImportPlan.players].
class PlannedEvent {
  PlannedEvent(
    this.type,
    this.second,
    this.period, {
    this.player1,
    this.player2,
    this.stintOut,
    this.stintIn,
  });
  final EventType type;
  final int second;
  final int period;
  final int? player1;
  final int? player2;
  final PlannedStint? stintOut;
  final PlannedStint? stintIn;
}

/// Todo lo que se guarda al importar un acta en un partido.
class ActaImportPlan {
  ActaImportPlan({
    required this.config,
    required this.rules,
    required this.ourScore,
    required this.rivalScore,
    required this.players,
    required this.events,
    this.unmatchedEvents = 0,
  });

  final MatchConfig config;
  final ActaRules rules;
  final int ourScore;
  final int rivalScore;
  final List<PlannedPlayer> players;
  final List<PlannedEvent> events;

  /// Goles, tarjetas o cambios que citan a alguien que no sale en la lista de
  /// jugadores y se han dejado fuera.
  final int unmatchedEvents;

  int get newPlayers => players.where((p) => p.isNew).length;

  int count(int playerIndex, EventType type) => events
      .where((e) => e.type == type && e.player1 == playerIndex)
      .length;
}

Set<String> _tokens(String name) => {
  for (final w in normalizeClubName(name).split(' '))
    if (w.isNotEmpty) w,
};

/// Empareja los jugadores del acta con la plantilla: mismo nombre (sin
/// importar el orden de apellidos y nombre, mayúsculas ni tildes), nombre
/// contenido en el otro, o mismo dorsal con algún nombre en común. Cada
/// jugador de la plantilla se usa una sola vez.
List<Player?> matchRoster(List<ActaPlayer> players, List<Player> roster) {
  final used = <int>{};
  final result = <Player?>[];
  for (final a in players) {
    final at = _tokens(a.name);
    Player? best;
    var bestScore = 0;
    for (final p in roster) {
      if (used.contains(p.id)) continue;
      final pt = _tokens(p.fullName);
      final common = at.intersection(pt).length;
      var score = 0;
      if (at.length == pt.length && common == at.length) {
        score = 3;
      } else if (common >= 2 && common == math.min(at.length, pt.length)) {
        score = 2;
      } else if (common >= 1 && p.defaultNumber == a.number) {
        score = 1;
      }
      if (score > bestScore) {
        bestScore = score;
        best = p;
      }
    }
    if (best != null) used.add(best.id!);
    result.add(best);
  }
  return result;
}

/// Jugador nuevo a partir de «APELLIDOS, NOMBRE».
Player _newPlayer(ActaPlayer a, int teamId) {
  final comma = a.name.indexOf(',');
  final String first;
  final String last;
  if (comma >= 0) {
    last = a.name.substring(0, comma).trim();
    first = a.name.substring(comma + 1).trim();
  } else {
    final words = a.name.trim().split(RegExp(r'\s+'));
    first = words.first;
    last = words.skip(1).join(' ');
  }
  return Player(
    teamId: teamId,
    firstName: capitalizeName(first.isEmpty ? last : first),
    lastName: first.isEmpty ? '' : capitalizeName(last),
    defaultNumber: a.number,
  );
}

class _Segment {
  _Segment(this.player, this.enter);
  final int player;
  final int enter;
  int? exit;
  final pieces = <PlannedStint>[];
}

/// Calcula qué se guarda al importar [acta] en un partido: la convocatoria
/// del equipo propio ([ourIsHome] indica qué lado del acta es), los minutos de
/// cada jugador y los goles, tarjetas y cambios. Solo cuentan los del equipo
/// propio, salvo los goles del rival. Es lógica pura, sin Flutter ni BBDD.
ActaImportPlan buildActaPlan({
  required Acta acta,
  required bool ourIsHome,
  required int teamId,
  required List<Player> roster,
  required ActaRules rules,
  MatchConfig base = const MatchConfig(),
}) {
  final ours = ourIsHome ? acta.home : acta.away;
  final rival = ourIsHome ? acta.away : acta.home;
  final periodSec = rules.periodSeconds;
  final lastPeriod = rules.numPeriods - 1;
  var unmatched = 0;

  // --- Convocados ---
  final matched = matchRoster(ours.players, roster);
  final players = <PlannedPlayer>[
    for (var i = 0; i < ours.players.length; i++)
      PlannedPlayer(
        existing: matched[i],
        created: matched[i] == null ? _newPlayer(ours.players[i], teamId) : null,
        number: ours.players[i].number,
        role: ours.players[i].starter
            ? PlayerRole.starter
            : PlayerRole.substitute,
      ),
  ];

  int? resolve({String? code, int? number, String? name}) {
    final list = ours.players;
    if (code != null && code.isNotEmpty) {
      final i = list.indexWhere((p) => p.code == code);
      if (i >= 0) return i;
    }
    if (name != null && name.isNotEmpty) {
      final key = _tokens(name);
      final i = list.indexWhere((p) {
        final t = _tokens(p.name);
        return t.length == key.length && t.containsAll(key);
      });
      if (i >= 0) return i;
    }
    if (number != null) {
      final i = list.indexWhere((p) => p.number == number);
      if (i >= 0) return i;
    }
    return null;
  }

  // Parte en que cae un gol o una tarjeta en el segundo [s] (el minuto 45
  // es de la 1.ª parte) y un cambio (el de justo el descanso, de la 2.ª).
  int periodOfEvent(int s) =>
      s <= 0 ? 0 : math.min((s - 1) ~/ periodSec, lastPeriod);
  int periodOfSub(int s) => math.min(s ~/ periodSec, lastPeriod);

  // --- Expulsiones: de ellas sale cuándo dejan de jugar ---
  final redAt = <int, int?>{}; // jugador → segundo (null = minuto desconocido)
  final yellows = <int, int>{};
  final events = <PlannedEvent>[];
  for (final c in ours.cards) {
    final i = resolve(code: c.code, name: c.name);
    if (i == null) {
      unmatched++;
      continue;
    }
    final second = (c.minute ?? 0) * 60;
    final period = periodOfEvent(second);
    if (c.red && !c.secondYellow) {
      if (!redAt.containsKey(i)) {
        redAt[i] = c.minute == null ? null : second;
        events.add(PlannedEvent(EventType.red, second, period, player1: i));
      }
      continue;
    }
    events.add(PlannedEvent(EventType.yellow, second, period, player1: i));
    yellows[i] = (yellows[i] ?? 0) + 1;
    if (c.secondYellow && !redAt.containsKey(i)) {
      redAt[i] = c.minute == null ? null : second;
      events.add(PlannedEvent(EventType.red, second, period, player1: i));
    }
  }
  for (final i in redAt.keys) {
    players[i].sentOff = true;
  }
  for (final e in yellows.entries) {
    players[e.key].yellowCount = e.value;
  }

  // --- Tramos en el campo ---
  final segments = <_Segment>[];
  final subEvents = <(int, int, _Segment, _Segment, int)>[];

  if (rules.registeredSubs) {
    final open = <int, _Segment>{};
    void close(int player, int second) {
      final seg = open.remove(player);
      if (seg != null) seg.exit = math.max(seg.enter, second);
    }

    for (var i = 0; i < players.length; i++) {
      if (players[i].role == PlayerRole.starter) {
        final seg = _Segment(i, 0);
        segments.add(seg);
        open[i] = seg;
      }
    }
    // Cambios y expulsiones, por orden de minuto.
    final timeline = <(int, int, Object)>[]; // segundo, orden, qué
    var order = 0;
    for (final s in ours.subs) {
      timeline.add((s.minute * 60, order++, s));
    }
    for (final e in redAt.entries) {
      if (e.value != null) timeline.add((e.value!, order++, e.key));
    }
    timeline.sort((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$2.compareTo(b.$2);
    });
    for (final (second, _, what) in timeline) {
      if (what is int) {
        close(what, second); // expulsado
        continue;
      }
      final sub = what as ActaSub;
      final out = resolve(
        code: sub.outCode,
        number: sub.outNumber,
        name: sub.outName,
      );
      final inn = resolve(
        code: sub.inCode,
        number: sub.inNumber,
        name: sub.inName,
      );
      if (out == null || inn == null) {
        unmatched++;
        continue;
      }
      final outSeg = open[out];
      if (outSeg == null || open.containsKey(inn) || players[inn].sentOff) {
        unmatched++;
        continue;
      }
      close(out, second);
      final seg = _Segment(inn, second);
      segments.add(seg);
      open[inn] = seg;
      subEvents.add((out, inn, outSeg, seg, second));
    }
    final end = math.max(
      rules.totalSeconds,
      timeline.fold(0, (m, t) => math.max(m, t.$1)),
    );
    for (final p in open.keys.toList()) {
      close(p, end);
    }
  } else {
    // Sin cambios en el acta: los titulares juegan todo el partido y cada
    // suplente, un tiempo fijo en la última parte.
    final lastStart = lastPeriod * periodSec;
    final substitute = math.min(
      ActaRules.unlistedSubstituteMinutes * 60,
      periodSec,
    );
    for (var i = 0; i < players.length; i++) {
      final seg = players[i].role == PlayerRole.starter
          ? _Segment(i, 0)
          : _Segment(i, lastStart);
      var exit = players[i].role == PlayerRole.starter
          ? rules.totalSeconds
          : lastStart + substitute;
      final red = redAt[i];
      if (red != null) exit = math.max(seg.enter, math.min(exit, red));
      seg.exit = exit;
      segments.add(seg);
    }
  }
  // Expulsados con el minuto desconocido (registeredSubs) siguen su curso.

  // Cada tramo se parte en las partes que cruza: el que sigue en el campo al
  // acabar la parte se cierra ahí (cerrado por fin de parte) y se reabre.
  for (final seg in segments) {
    final enter = seg.enter;
    final exit = seg.exit ?? enter;
    final first = math.min(enter ~/ periodSec, lastPeriod);
    final last = exit <= enter
        ? first
        : math.max(first, math.min((exit - 1) ~/ periodSec, lastPeriod));
    for (var p = first; p <= last; p++) {
      final from = math.max(enter, p * periodSec);
      final to = p < lastPeriod ? math.min(exit, (p + 1) * periodSec) : exit;
      final stint = PlannedStint(from, math.max(from, to), p, p < last);
      seg.pieces.add(stint);
      players[seg.player].stints.add(stint);
    }
  }

  for (final (out, inn, outSeg, inSeg, second) in subEvents) {
    events.add(
      PlannedEvent(
        EventType.substitution,
        second,
        periodOfSub(second),
        player1: out,
        player2: inn,
        stintOut: outSeg.pieces.last,
        stintIn: inSeg.pieces.first,
      ),
    );
  }

  // --- Goles ---
  for (final g in ours.goals) {
    final i = resolve(code: g.code, name: g.name);
    if (i == null) {
      unmatched++;
      continue;
    }
    final second = (g.minute ?? 0) * 60;
    events.add(
      PlannedEvent(
        g.isOwnGoal ? EventType.ownGoal : EventType.goal,
        second,
        periodOfEvent(second),
        player1: i,
      ),
    );
  }
  for (final g in rival.goals) {
    // Un gol en propia puerta de un rival suma a nuestro marcador, pero no
    // tiene goleador nuestro al que anotarlo.
    if (g.isOwnGoal) continue;
    final second = (g.minute ?? 0) * 60;
    events.add(
      PlannedEvent(
        EventType.opponentGoal,
        second,
        periodOfEvent(second),
      ),
    );
  }

  final starters = players.where((p) => p.role == PlayerRole.starter).length;
  return ActaImportPlan(
    config: base.copyWith(
      playersOnField: starters > 0 ? starters : base.playersOnField,
      numPeriods: rules.numPeriods,
      periodMinutes: rules.periodMinutes,
    ),
    rules: rules,
    ourScore: ours.score,
    rivalScore: rival.score,
    players: players,
    events: events,
    unmatchedEvents: unmatched,
  );
}
