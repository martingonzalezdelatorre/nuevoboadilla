/// Modelos de lectura del panel (reflejan las tablas de `server/Banquillo.Api/Schema.cs`).
enum MatchStatus {
  scheduled,
  inProgress,
  finished;

  static MatchStatus parse(String? s) => switch (s) {
    'inProgress' => inProgress,
    'finished' => finished,
    _ => scheduled,
  };
}

String footballLabel(int football) => 'Fútbol $football';

/// Categoría del catálogo: dice si se juega a fútbol 7 u 11.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.football,
  });

  final String id;
  final String name;
  final int football;

  String get label => '$name · ${footballLabel(football)}';

  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: j['id'] as String,
    name: j['name'] as String,
    football: j['football'] as int,
  );
}

class Team {
  const Team({
    required this.id,
    required this.name,
    required this.category,
    this.division = '',
    this.football,
  });

  final String id;
  final String name;
  final String category;

  /// Competición dentro de la categoría («Preferente»…); puede estar vacía.
  final String division;

  /// 7 u 11 según la categoría; `null` si no está en el catálogo.
  final int? football;

  /// «Preferente · Aficionado · Fútbol 11», o lo que se sepa.
  String get categoryLabel => [
    if (division.isNotEmpty) division,
    if (category.isNotEmpty) category,
    if (football != null) footballLabel(football!),
  ].join(' · ');

  factory Team.fromJson(Map<String, dynamic> j) => Team(
    id: j['id'] as String,
    name: j['name'] as String,
    category: (j['category'] as String?) ?? '',
    division: (j['division'] as String?) ?? '',
    football: j['football'] as int?,
  );
}

class MatchInfo {
  const MatchInfo({
    required this.id,
    required this.teamId,
    required this.opponent,
    required this.date,
    required this.isHome,
    required this.status,
    required this.period,
    required this.ourScore,
    required this.rivalScore,
    required this.clockSeconds,
    required this.paused,
    required this.updatedAt,
    this.competition,
  });

  final String id;
  final String teamId;
  final String opponent;
  final DateTime date;
  final bool isHome;
  final String? competition;
  final MatchStatus status;
  final int period;
  final int ourScore;
  final int rivalScore;

  /// Segundos de partido en el instante [updatedAt].
  final int clockSeconds;
  final bool paused;
  final DateTime updatedAt;

  bool get isLive => status == MatchStatus.inProgress;

  /// Segundos de partido en [now]: si corre el reloj, suma lo transcurrido
  /// desde la última actualización.
  int clockAt(DateTime now) {
    if (!isLive || paused) return clockSeconds;
    final extra = now.difference(updatedAt).inSeconds;
    return clockSeconds + (extra > 0 ? extra : 0);
  }

  factory MatchInfo.fromJson(Map<String, dynamic> j) => MatchInfo(
    id: j['id'] as String,
    teamId: j['team_id'] as String,
    opponent: j['opponent'] as String,
    date: DateTime.parse(j['date'] as String).toLocal(),
    isHome: (j['is_home'] as bool?) ?? true,
    competition: j['competition'] as String?,
    status: MatchStatus.parse(j['status'] as String?),
    period: (j['period'] as int?) ?? 0,
    ourScore: (j['our_score'] as int?) ?? 0,
    rivalScore: (j['rival_score'] as int?) ?? 0,
    clockSeconds: (j['clock_seconds'] as int?) ?? 0,
    paused: (j['paused'] as bool?) ?? false,
    updatedAt: DateTime.parse(j['updated_at'] as String),
  );
}

class LineupPlayer {
  const LineupPlayer({
    required this.id,
    required this.matchId,
    required this.number,
    required this.name,
    required this.starter,
    required this.onField,
    required this.sentOff,
    this.position,
  });

  final String id;
  final String matchId;
  final int number;
  final String name;
  final String? position;
  final bool starter;
  final bool onField;
  final bool sentOff;

  factory LineupPlayer.fromJson(Map<String, dynamic> j) => LineupPlayer(
    id: j['id'] as String,
    matchId: j['match_id'] as String,
    number: j['number'] as int,
    name: j['name'] as String,
    position: j['position'] as String?,
    starter: j['role'] == 'starter',
    onField: (j['on_field'] as bool?) ?? false,
    sentOff: (j['sent_off'] as bool?) ?? false,
  );
}

/// Jugador de la plantilla de un equipo ([id] nulo: todavía sin guardar).
/// Miembro del cuerpo técnico de un equipo según la federación: [role] es
/// `coach`, `assistant` o `delegate`.
class StaffMember {
  const StaffMember({this.id, required this.name, required this.role});

  final String? id;
  final String name;
  final String role;

  String get roleLabel => switch (role) {
    'coach' => 'Entrenador',
    'assistant' => 'Segundo entrenador',
    _ => 'Delegado',
  };

  factory StaffMember.fromJson(Map<String, dynamic> j) => StaffMember(
    id: j['id'] as String?,
    name: j['name'] as String,
    role: j['role'] as String,
  );

  Map<String, dynamic> toJson() => {'name': name, 'role': role};
}

class RosterPlayer {
  const RosterPlayer({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.number,
    this.position,
  });

  final String? id;
  final String firstName;
  final String lastName;
  final int number;
  final String? position;

  String get fullName => '$firstName $lastName'.trim();

  factory RosterPlayer.fromJson(Map<String, dynamic> j) => RosterPlayer(
    id: j['id'] as String,
    firstName: j['first_name'] as String,
    lastName: (j['last_name'] as String?) ?? '',
    number: j['number'] as int,
    position: j['position'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'number': number,
    'position': position,
  };
}

class Profile {
  const Profile({
    required this.fullName,
    required this.role,
    required this.clubId,
    required this.clubName,
    this.email = '',
  });

  final String fullName;

  /// Correo con el que se entró; vacío en sesiones antiguas.
  final String email;
  final String role;

  /// `null` en el administrador general, que no pertenece a ningún club.
  final String? clubId;
  final String clubName;

  bool get isAdmin => role == 'admin';
  bool get isClubAdmin => role == 'club_admin';
  bool get isCoordinator => role == 'coordinator';

  /// Crea y edita equipos y asigna entrenadores (el entrenador no).
  bool get managesTeams => isClubAdmin || isCoordinator;
  String get roleLabel => roleName(role);
}

String roleName(String role) => switch (role) {
  'admin' => 'Administrador',
  'club_admin' => 'Administrador de club',
  'coordinator' => 'Coordinador',
  _ => 'Entrenador',
};

class Club {
  const Club({
    required this.id,
    required this.name,
    this.pending = false,
    this.contactName = '',
    this.contactEmail = '',
  });

  final String id;
  final String name;

  /// Registrado por el propio club y todavía sin aprobar.
  final bool pending;

  /// Quién gestiona el club, si lo hay.
  final String contactName;
  final String contactEmail;

  factory Club.fromJson(Map<String, dynamic> j) => Club(
    id: j['id'] as String,
    name: j['name'] as String,
    pending: j['status'] == 'pending',
    contactName: (j['contact_name'] as String?) ?? '',
    contactEmail: (j['contact_email'] as String?) ?? '',
  );
}

/// Usuario de un club, tal como lo gestiona un administrador.
class ClubUser {
  const ClubUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.teamIds,
  });

  final String id;
  final String email;
  final String fullName;
  final String role;
  final List<String> teamIds;

  factory ClubUser.fromJson(Map<String, dynamic> j) => ClubUser(
    id: j['id'] as String,
    email: j['email'] as String,
    fullName: (j['full_name'] as String?) ?? '',
    role: j['role'] as String,
    teamIds: (j['team_ids'] as List<dynamic>).cast<String>(),
  );
}
