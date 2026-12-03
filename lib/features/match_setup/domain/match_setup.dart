import '../../teams/domain/team.dart';

/// Estado del partido en su ciclo de vida.
enum MatchStatus {
  scheduled,
  inProgress,
  finished;

  static MatchStatus parse(String s) => MatchStatus.values.firstWhere(
    (e) => e.name == s,
    orElse: () => MatchStatus.scheduled,
  );
}

/// Titular o suplente dentro de la convocatoria.
enum PlayerRole {
  starter,
  substitute;

  static PlayerRole parse(String s) => PlayerRole.values.firstWhere(
    (e) => e.name == s,
    orElse: () => PlayerRole.substitute,
  );
}

/// Configuración del partido (reglas).
class MatchConfig {
  const MatchConfig({
    this.playersOnField = 11,
    this.numPeriods = 2,
    this.periodMinutes = 35,
    this.unlimitedSubs = true,
    this.breakMinutes = 10,
  });

  final int playersOnField;
  final int numPeriods;
  final int periodMinutes;

  /// Cambios ilimitados con reentrada (por defecto sí, como en fútbol base).
  final bool unlimitedSubs;

  /// Duración del descanso entre partes, en minutos (la indica el árbitro).
  final int breakMinutes;

  MatchConfig copyWith({
    int? playersOnField,
    int? numPeriods,
    int? periodMinutes,
    bool? unlimitedSubs,
    int? breakMinutes,
  }) => MatchConfig(
    playersOnField: playersOnField ?? this.playersOnField,
    numPeriods: numPeriods ?? this.numPeriods,
    periodMinutes: periodMinutes ?? this.periodMinutes,
    unlimitedSubs: unlimitedSubs ?? this.unlimitedSubs,
    breakMinutes: breakMinutes ?? this.breakMinutes,
  );
}

/// Datos generales de un partido.
class MatchInfo {
  const MatchInfo({
    this.id,
    required this.teamId,
    required this.opponent,
    required this.date,
    this.isHome = true,
    this.competition,
    this.status = MatchStatus.scheduled,
    this.config = const MatchConfig(),
    this.formation,
    this.importedOurScore,
    this.importedRivalScore,
  });

  final int? id;
  final int teamId;
  final String opponent;
  final DateTime date;
  final bool isHome;
  final String? competition;
  final MatchStatus status;
  final MatchConfig config;

  /// Táctica elegida ("4-4-2"); null = la de por defecto para el formato.
  final String? formation;

  /// Resultado de un partido jugado importado del calendario (nuestros goles
  /// y los del rival). Los partidos jugados con la app lo sacan de sus
  /// eventos y lo dejan en `null`.
  final int? importedOurScore;
  final int? importedRivalScore;

  MatchInfo copyWith({
    String? opponent,
    DateTime? date,
    bool? isHome,
    String? competition,
    bool clearCompetition = false,
    MatchConfig? config,
    String? formation,
  }) => MatchInfo(
    id: id,
    teamId: teamId,
    opponent: opponent ?? this.opponent,
    date: date ?? this.date,
    isHome: isHome ?? this.isHome,
    competition: clearCompetition ? null : (competition ?? this.competition),
    status: status,
    config: config ?? this.config,
    formation: formation ?? this.formation,
    importedOurScore: importedOurScore,
    importedRivalScore: importedRivalScore,
  );
}

/// Un jugador de la plantilla dentro de la pantalla de convocatoria.
class CallupEntry {
  const CallupEntry({
    required this.player,
    this.called = false,
    this.matchNumber,
    this.role = PlayerRole.substitute,
  });

  final Player player;
  final bool called;

  /// Dorsal solo para este partido (null = usar el habitual).
  final int? matchNumber;
  final PlayerRole role;

  /// Dorsal efectivo en este partido.
  int get number => matchNumber ?? player.defaultNumber;

  CallupEntry copyWith({
    bool? called,
    int? matchNumber,
    bool clearMatchNumber = false,
    PlayerRole? role,
  }) => CallupEntry(
    player: player,
    called: called ?? this.called,
    matchNumber: clearMatchNumber ? null : (matchNumber ?? this.matchNumber),
    role: role ?? this.role,
  );
}

/// Partido + convocatoria completa (todos los jugadores candidatos).
class MatchSetupData {
  const MatchSetupData({required this.match, required this.entries});
  final MatchInfo match;
  final List<CallupEntry> entries;
}

enum SetupIssueType {
  notEnoughCalled,
  tooManyCalled,
  startersMismatch,
  duplicateNumber,
}

/// Problema detectado en la preparación del partido.
class SetupIssue {
  const SetupIssue(
    this.type, {
    this.actual = 0,
    this.needed = 0,
    this.number,
    this.players = const [],
  });

  final SetupIssueType type;
  final int actual;
  final int needed;
  final int? number;
  final List<String> players;

  /// Los dorsales repetidos solo avisan; el resto impide empezar el partido.
  bool get blocking => type != SetupIssueType.duplicateNumber;
}

/// Validación pura (sin Flutter ni BBDD) de la preparación del partido.
class SetupValidator {
  /// Máximo de jugadores convocados por partido.
  static const maxCalled = 18;

  static List<SetupIssue> validate(
    MatchConfig config,
    List<CallupEntry> entries,
  ) {
    final called = entries.where((e) => e.called).toList();
    final starters = called.where((e) => e.role == PlayerRole.starter).length;
    final issues = <SetupIssue>[];

    if (called.length < config.playersOnField) {
      issues.add(
        SetupIssue(
          SetupIssueType.notEnoughCalled,
          actual: called.length,
          needed: config.playersOnField,
        ),
      );
    }
    if (called.length > maxCalled) {
      issues.add(
        SetupIssue(
          SetupIssueType.tooManyCalled,
          actual: called.length,
          needed: maxCalled,
        ),
      );
    }
    if (starters != config.playersOnField) {
      issues.add(
        SetupIssue(
          SetupIssueType.startersMismatch,
          actual: starters,
          needed: config.playersOnField,
        ),
      );
    }

    // Dorsales repetidos entre convocados (usando el dorsal del partido).
    final byNumber = <int, List<CallupEntry>>{};
    for (final e in called) {
      byNumber.putIfAbsent(e.number, () => []).add(e);
    }
    final numbers = byNumber.keys.toList()..sort();
    for (final n in numbers) {
      final group = byNumber[n]!;
      if (group.length > 1) {
        issues.add(
          SetupIssue(
            SetupIssueType.duplicateNumber,
            number: n,
            players: group.map((e) => e.player.fullName).toList(),
          ),
        );
      }
    }
    return issues;
  }

  /// Listo para empezar: sin problemas bloqueantes.
  static bool isReady(List<SetupIssue> issues) =>
      !issues.any((i) => i.blocking);
}
