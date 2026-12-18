import 'dart:convert';

import 'models.dart';

/// Un equipo de la página de un club de la federación (rffm.es).
class FederationTeam {
  const FederationTeam({
    required this.code,
    required this.teamName,
    required this.division,
    required this.category,
    required this.inCompetition,
  });

  /// Código del equipo en la federación.
  final String code;

  /// Nombre tal cual lo da la federación, p. ej. «C.D. NUEVO BOADILLA 'A'».
  final String teamName;

  /// Lo que va delante de la categoría: «PREFERENTE», «PRIMERA DIVISION
  /// AUTONOMICA»… Vacío si la federación solo da una palabra.
  final String division;

  /// Última palabra de la categoría de la federación: «AFICIONADO», «JUVENIL».
  final String category;
  final bool inCompetition;

  /// Nombre con el que se guarda: la categoría delante del nombre, como
  /// «AFICIONADO C.D. NUEVO BOADILLA 'A'».
  String get fullName => '$category $teamName'.trim();

  /// Separa «PREFERENTE AFICIONADO» en división («PREFERENTE») y categoría
  /// («AFICIONADO», la última palabra).
  static (String division, String category) splitCategory(String raw) {
    final words = raw.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final list = words.toList();
    if (list.isEmpty) return ('', '');
    return (list.sublist(0, list.length - 1).join(' '), list.last);
  }
}

/// Lo que se saca de una página de la federación.
class FederationPage {
  const FederationPage({
    this.teams = const [],
    this.clubCode,
    this.players = const [],
    this.staff = const [],
  });

  /// Equipos del club, si la página es la de un club.
  final List<FederationTeam> teams;

  /// Código del club, si la página es la de un equipo (para ir a la del club).
  final String? clubCode;

  /// Jugadores del equipo («APELLIDOS, NOMBRE»), si la página es la de un
  /// equipo. La federación no da su dorsal.
  final List<String> players;

  /// Entrenador, segundos entrenadores y delegados del equipo.
  final List<StaffMember> staff;
}

final _nextData = RegExp(
  r'<script[^>]*id="__NEXT_DATA__"[^>]*>(.*?)</script>',
  dotAll: true,
);

/// Lee la página de un club o de un equipo de rffm.es. La web incluye sus datos
/// en un JSON dentro del propio HTML, más fiable que leer el texto visible.
FederationPage parseFederationPage(String html) {
  final raw = _nextData.firstMatch(html)?.group(1);
  if (raw == null) return const FederationPage();
  final Object? data;
  try {
    data = jsonDecode(raw);
  } on FormatException {
    return const FederationPage();
  }
  final props = _map(_map(_map(data)['props'])['pageProps']);

  final teams = <FederationTeam>[];
  final list = _map(props['club'])['equipos_club'];
  if (list is List) {
    for (final e in list) {
      final t = _map(e);
      final code = '${t['codigo_equipo'] ?? ''}';
      final name = '${t['nombre_equipo'] ?? ''}'.trim();
      if (code.isEmpty || name.isEmpty) continue;
      final (division, category) = FederationTeam.splitCategory(
        '${t['categoria'] ?? ''}',
      );
      teams.add(
        FederationTeam(
          code: code,
          teamName: name,
          division: division,
          category: category,
          inCompetition: '${t['en_competicion']}' != '0',
        ),
      );
    }
  }
  final team = _map(props['team']);
  final players = <String>[];
  final roster = team['jugadores_equipo'];
  if (roster is List) {
    for (final e in roster) {
      final name = '${_map(e)['nombre'] ?? ''}'.trim();
      if (name.isNotEmpty) players.add(name);
    }
  }
  final staff = <StaffMember>[];
  for (final (key, role) in const [
    ('tecnicos_equipo', 'coach'),
    ('auxiliares_equipo', 'assistant'),
    ('delegados_equipo', 'delegate'),
  ]) {
    final list = team[key];
    if (list is! List) continue;
    for (final e in list) {
      final name = '${_map(e)['nombre'] ?? ''}'.trim();
      if (name.isNotEmpty) staff.add(StaffMember(name: name, role: role));
    }
  }
  final club = team['codigo_club'];
  return FederationPage(
    teams: teams,
    players: players,
    staff: staff,
    clubCode: club == null || '$club'.isEmpty ? null : '$club',
  );
}

Map<String, dynamic> _map(Object? v) =>
    v is Map<String, dynamic> ? v : const <String, dynamic>{};
