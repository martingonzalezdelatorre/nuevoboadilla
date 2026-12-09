import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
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
        maxWidth: 900,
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
              final total = data.total;
              final tiles = [
                (
                  l.statCalled,
                  '${total.called}',
                  Icons.event_available,
                  AppColors.blue,
                ),
                (
                  l.statStarts,
                  '${total.starts}',
                  Icons.flag_outlined,
                  AppColors.teal,
                ),
                (
                  l.statMinutes,
                  '${total.minutes}',
                  Icons.timer_outlined,
                  AppColors.violet,
                ),
                (
                  l.statAverage,
                  total.avgMinutes.toStringAsFixed(1),
                  Icons.speed,
                  AppColors.greenStrong,
                ),
                (
                  l.csvGoals,
                  '${total.goals}',
                  Icons.sports_soccer,
                  AppColors.greenStrong,
                ),
                (
                  l.csvAssists,
                  '${total.assists}',
                  Icons.swap_calls,
                  AppColors.blue,
                ),
                (
                  l.csvYellows,
                  '${total.yellows}',
                  Icons.square_rounded,
                  AppColors.amber,
                ),
                (
                  l.statReds,
                  '${total.reds}',
                  Icons.square_rounded,
                  AppColors.rose,
                ),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(player: total.player),
                  const SizedBox(height: AppSpace.gap),
                  LayoutBuilder(
                    builder: (context, box) {
                      final columns = box.maxWidth >= 720
                          ? 4
                          : box.maxWidth >= 380
                          ? 2
                          : 1;
                      const gap = 12.0;
                      final width =
                          (box.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final t in tiles)
                            SizedBox(
                              width: width,
                              child: _StatTile(
                                label: t.$1,
                                value: t.$2,
                                icon: t.$3,
                                color: t.$4,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(l.matchByMatch),
                  const SizedBox(height: 12),
                  if (data.matches.isEmpty)
                    SurfaceCard(
                      child: EmptyState(
                        message: l.noPlayerMatches,
                        icon: Icons.sports_soccer,
                      ),
                    )
                  else
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          for (var i = 0; i < data.matches.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 18,
                                endIndent: 18,
                              ),
                            _MatchRow(
                              match: data.matches[i].match,
                              stats: data.matches[i].stats,
                              goalMinutes: data.matches[i].goalMinutes,
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.player});
  final Player player;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final details = [
      if (player.position != null) player.position!,
      if (!player.active) l.inactive,
    ].join(' · ');
    return SurfaceCard(
      gradient: AppColors.hero,
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white24,
            foregroundColor: Colors.white,
            backgroundImage: player.photo != null
                ? MemoryImage(player.photo!)
                : null,
            child: player.photo == null
                ? const Icon(Icons.person, size: 44)
                : null,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    details,
                    style: const TextStyle(color: Color(0xFFD5E3DC)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${player.defaultNumber}',
            style: TextStyle(
              color: Colors.white.withAlpha(235),
              fontSize: 56,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -2,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        IconChip(icon, color: color, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MatchRow extends StatelessWidget {
  const _MatchRow({
    required this.match,
    required this.stats,
    required this.goalMinutes,
  });
  final MatchInfo match;
  final PlayerSeasonStats stats;

  /// Minutos de sus goles en este partido.
  final List<String> goalMinutes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      title: Text(
        match.opponent,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              DateFormat('d MMM yyyy', 'es').format(match.date),
              if (stats.starts > 0) l.playedAsStarter else l.playedAsSub,
              if (stats.assists > 0) '${l.csvAssists}: ${stats.assists}',
              if (stats.yellows > 0) '${l.csvYellows}: ${stats.yellows}',
              if (stats.reds > 0) l.csvRed,
            ].join(' · '),
          ),
          // Cuándo ha marcado: un balón por gol y el minuto de cada uno.
          if (stats.goals > 0)
            Text(
              goalMinutes.isEmpty
                  ? '⚽ ${stats.goals}'
                  : goalMinutes.map((m) => '⚽ $m').join('   '),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
        ],
      ),
      trailing: Text(
        l.totalMin(stats.minutes),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      onTap: () =>
          context.go('/teams/${match.teamId}/matches/${match.id}/summary'),
    );
  }
}
