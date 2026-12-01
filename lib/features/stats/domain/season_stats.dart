import '../../match_live/domain/live_match.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../teams/domain/team.dart';

/// Estadísticas acumuladas de un jugador en todos los partidos terminados.
class PlayerSeasonStats {
  const PlayerSeasonStats({
    required this.player,
    this.called = 0,
    this.starts = 0,
    this.seconds = 0,
    this.goals = 0,
    this.assists = 0,
    this.yellows = 0,
    this.reds = 0,
  });

  final Player player;
  final int called; // partidos convocado
  final int starts; // titularidades
  final int seconds; // segundos jugados
  final int goals;
  final int assists;
  final int yellows;
  final int reds;

  int get minutes => seconds ~/ 60;

  /// Media de minutos por partido convocado.
  double get avgMinutes => called == 0 ? 0 : seconds / 60 / called;
}

class SeasonStatsCalculator {
  /// Agrega los partidos terminados [matches] para cada jugador de [roster].
  /// Un jugador inactivo solo aparece si ha sido convocado alguna vez.
  static List<PlayerSeasonStats> compute(
    List<Player> roster,
    List<LiveMatch> matches,
  ) {
    final finished = matches
        .where((m) => m.info.status == MatchStatus.finished)
        .toList();
    final result = <PlayerSeasonStats>[];
    for (final player in roster) {
      var called = 0, starts = 0, seconds = 0;
      var goals = 0, assists = 0, yellows = 0, reds = 0;
      for (final m in finished) {
        final lp = m.players.where((p) => p.player.id == player.id).firstOrNull;
        if (lp == null) continue;
        called++;
        if (lp.role == PlayerRole.starter) starts++;
        seconds += lp.playedSeconds(0); // tramos ya cerrados
        for (final e in m.events) {
          if (e.type == EventType.goal &&
              e.matchPlayer1Id == lp.matchPlayerId) {
            goals++;
          }
          if (e.type == EventType.goal &&
              e.matchPlayer2Id == lp.matchPlayerId) {
            assists++;
          }
          if (e.type == EventType.yellow &&
              e.matchPlayer1Id == lp.matchPlayerId) {
            yellows++;
          }
          if (e.type == EventType.red && e.matchPlayer1Id == lp.matchPlayerId) {
            reds++;
          }
        }
      }
      if (!player.active && called == 0) continue;
      result.add(
        PlayerSeasonStats(
          player: player,
          called: called,
          starts: starts,
          seconds: seconds,
          goals: goals,
          assists: assists,
          yellows: yellows,
          reds: reds,
        ),
      );
    }
    return result;
  }
}
