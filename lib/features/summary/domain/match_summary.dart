import '../../match_live/domain/live_match.dart';
import '../../match_setup/domain/match_setup.dart';

/// Un tramo con sus minutos ya formateados ("0'", "22'", "35+2'").
class StintLabel {
  const StintLabel({required this.enter, this.exit});
  final String enter;
  final String? exit; // null = sigue en juego
}

/// Fila de la tabla de minutos de un jugador.
class PlayerMinutes {
  const PlayerMinutes({
    required this.number,
    required this.name,
    required this.starter,
    required this.stints,
    required this.minutes,
    required this.goals,
    required this.assists,
    required this.yellows,
    required this.red,
    this.matchPlayerId,
  });

  /// Convocatoria del jugador en el partido (para poder editar sus minutos).
  final int? matchPlayerId;
  final int number;
  final String name;
  final bool starter;
  final List<StintLabel> stints;
  final int minutes; // suma de todos sus tramos
  final int goals;
  final int assists;
  final int yellows;
  final bool red;
}

/// Goleador (o autor de un gol en propia puerta) con los minutos de sus goles.
class ScorerLine {
  const ScorerLine({
    required this.number,
    required this.name,
    required this.minutes,
    this.ownGoal = false,
  });
  final int number;
  final String name;
  final List<String> minutes;
  final bool ownGoal;
}

class CardLine {
  const CardLine({
    required this.number,
    required this.name,
    required this.minute,
    required this.red,
  });
  final int number;
  final String name;
  final String minute;
  final bool red;
}

/// Evento de la línea de tiempo con los datos ya resueltos.
class TimelineLine {
  const TimelineLine({
    required this.minute,
    required this.type,
    this.player,
    this.other,
  });
  final String minute;
  final EventType type;

  /// substitution: quien sale. goal: goleador. cards/ownGoal: el jugador.
  final String? player;

  /// substitution: quien entra. goal: asistente.
  final String? other;
}

/// Resumen completo de un partido (lógica pura, sin Flutter).
class MatchSummary {
  const MatchSummary({
    required this.teamName,
    required this.opponent,
    required this.date,
    required this.isHome,
    this.competition,
    required this.finished,
    required this.ourScore,
    required this.rivalScore,
    required this.scorers,
    required this.cards,
    required this.timeline,
    required this.rows,
  });

  final String teamName;
  final String opponent;
  final DateTime date;
  final bool isHome;
  final String? competition;
  final bool finished;
  final int ourScore;
  final int rivalScore;
  final List<ScorerLine> scorers;
  final List<CardLine> cards;
  final List<TimelineLine> timeline;
  final List<PlayerMinutes> rows;

  /// Resultado en el orden del partido: el local primero.
  String get resultText =>
      isHome ? '$ourScore - $rivalScore' : '$rivalScore - $ourScore';
  String get homeName => isHome ? teamName : opponent;
  String get awayName => isHome ? opponent : teamName;

  static MatchSummary build(LiveMatch live, String teamName, DateTime now) {
    final clock = live.clock;
    final nowSecond = clock.secondAt(now);
    String name(LivePlayer? p) => p == null ? '?' : p.player.fullName;
    String minute(LiveEvent e) => clock.minuteLabel(e.second, e.period);

    // Goleadores agrupados por jugador, en orden de primer gol.
    final scorers = <ScorerLine>[];
    void addScorer(LivePlayer? p, String m, {bool own = false}) {
      if (p == null) return;
      final i = scorers.indexWhere(
        (s) => s.number == p.number && s.name == name(p) && s.ownGoal == own,
      );
      if (i >= 0) {
        scorers[i] = ScorerLine(
          number: p.number,
          name: name(p),
          minutes: [...scorers[i].minutes, m],
          ownGoal: own,
        );
      } else {
        scorers.add(
          ScorerLine(
            number: p.number,
            name: name(p),
            minutes: [m],
            ownGoal: own,
          ),
        );
      }
    }

    final cards = <CardLine>[];
    final timeline = <TimelineLine>[];
    for (final e in live.events) {
      final p1 = live.playerById(e.matchPlayer1Id);
      final p2 = live.playerById(e.matchPlayer2Id);
      switch (e.type) {
        case EventType.goal:
          addScorer(p1, minute(e));
        case EventType.ownGoal:
          addScorer(p1, minute(e), own: true);
        case EventType.yellow:
        case EventType.red:
          if (p1 != null) {
            cards.add(
              CardLine(
                number: p1.number,
                name: name(p1),
                minute: minute(e),
                red: e.type == EventType.red,
              ),
            );
          }
        case EventType.substitution:
        case EventType.opponentGoal:
        case EventType.injury:
          break;
      }
      timeline.add(
        TimelineLine(
          minute: minute(e),
          type: e.type,
          player: p1 == null ? null : '${p1.number} ${name(p1)}',
          other: p2 == null ? null : '${p2.number} ${name(p2)}',
        ),
      );
    }

    final rows = <PlayerMinutes>[
      for (final p in live.players)
        PlayerMinutes(
          matchPlayerId: p.matchPlayerId,
          number: p.number,
          name: name(p),
          starter: p.role == PlayerRole.starter,
          stints: [
            for (final s in p.stints)
              // Los tramos de duración cero (cambios del descanso deshechos
              // al terminar) no aportan nada.
              if (s.exit == null || s.exit! > s.enter || p.stints.length == 1)
                StintLabel(
                  enter: clock.minuteLabel(s.enter, s.period),
                  exit: s.exit == null
                      ? null
                      : clock.minuteLabel(s.exit!, s.period),
                ),
          ],
          minutes: MinutesCalculator.minutes(p.playedSeconds(nowSecond)),
          goals: live.events
              .where(
                (e) =>
                    e.type == EventType.goal &&
                    e.matchPlayer1Id == p.matchPlayerId,
              )
              .length,
          assists: live.events
              .where(
                (e) =>
                    e.type == EventType.goal &&
                    e.matchPlayer2Id == p.matchPlayerId,
              )
              .length,
          yellows: live.events
              .where(
                (e) =>
                    e.type == EventType.yellow &&
                    e.matchPlayer1Id == p.matchPlayerId,
              )
              .length,
          red: p.sentOff,
        ),
    ];

    return MatchSummary(
      teamName: teamName,
      opponent: live.info.opponent,
      date: live.info.date,
      isHome: live.info.isHome,
      competition: live.info.competition,
      finished: live.info.status == MatchStatus.finished,
      ourScore: live.ourScore,
      rivalScore: live.rivalScore,
      scorers: scorers,
      cards: cards,
      timeline: timeline,
      rows: rows,
    );
  }
}
