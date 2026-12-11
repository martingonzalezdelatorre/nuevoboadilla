import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/domain/live_match.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/player_form_dialog.dart';
import '../../teams/presentation/providers.dart';
import '../domain/season_stats.dart';
import 'player_sheet.dart';

typedef PlayerKey = ({int teamId, int playerId});

/// Totales de un jugador y su detalle en cada partido terminado en el que
/// estuvo convocado (del más reciente al más antiguo).
typedef PlayerReport = ({
  PlayerSeasonStats total,
  List<({MatchInfo match, PlayerSeasonStats stats, List<String> goalMinutes})>
  matches,
});

/// Minutos ("22'", "45+2'") en los que [playerId] marcó en [m].
List<String> _goalMinutes(LiveMatch m, int? playerId) {
  final lp = m.players.where((p) => p.player.id == playerId).firstOrNull;
  if (lp == null) return const [];
  return [
    for (final e in m.events)
      if (e.type == EventType.goal && e.matchPlayer1Id == lp.matchPlayerId)
        m.clock.minuteLabel(e.second, e.period),
  ];
}

final playerReportProvider = FutureProvider.autoDispose
    .family<PlayerReport?, PlayerKey>((ref, key) async {
      final matches = await ref.watch(matchesProvider(key.teamId).future);
      final roster = await ref.watch(playersProvider(key.teamId).future);
      final player = roster.where((p) => p.id == key.playerId).firstOrNull;
      if (player == null) return null;
      final repo = ref.read(liveRepositoryProvider);
      final finished = [
        for (final m in matches.where((m) => m.status == MatchStatus.finished))
          await repo.load(m.id!),
      ];
      return (
        // Un jugador inactivo sin convocatorias no sale en el cálculo.
        total:
            SeasonStatsCalculator.compute([player], finished).firstOrNull ??
            PlayerSeasonStats(player: player),
        matches: [
          for (final m in finished)
            for (final s in SeasonStatsCalculator.compute([player], [m]))
              if (s.called > 0)
                (
                  match: m.info,
                  stats: s,
                  goalMinutes: _goalMinutes(m, player.id),
                ),
        ],
      );
    });

/// Ficha de un jugador con sus estadísticas de la temporada.
class PlayerPage extends ConsumerWidget {
  const PlayerPage({super.key, required this.teamId, required this.playerId});
  final int teamId;
  final int playerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final report = ref.watch(
      playerReportProvider((teamId: teamId, playerId: playerId)),
    );
    final roster = ref.watch(playersProvider(teamId)).value ?? const <Player>[];
    final player = roster.where((p) => p.id == playerId).firstOrNull;
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == teamId)
        .firstOrNull;

    return Scaffold(
      body: PageFrame(
        title: l.playerSheet,
        subtitle: team?.name,
        maxWidth: 1100,
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/teams/$teamId'),
            icon: const Icon(Icons.arrow_back),
            label: Text(l.roster),
          ),
          if (player != null)
            IconButton.filledTonal(
              tooltip: l.editPlayer,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showPlayerForm(
                context,
                teamId: teamId,
                player: player,
                roster: roster,
              ),
            ),
        ],
        children: [
          report.when(
            // Al editar se recalcula: se mantiene lo anterior sin parpadear.
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('$e'),
            data: (data) {
              if (data == null) return const SizedBox();
              return PlayerSheetView(
                // La ficha usa los datos más recientes del jugador (edición).
                player: player ?? data.total.player,
                team: team,
                lines: data.matches,
              );
            },
          ),
        ],
      ),
    );
  }
}
