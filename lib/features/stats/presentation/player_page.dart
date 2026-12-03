import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/teams/$teamId')),
        title: Text(l.playerSheet),
        actions: [
          if (player != null)
            IconButton(
              tooltip: l.editPlayer,
              icon: const Icon(Icons.edit),
              onPressed: () => showPlayerForm(
                context,
                teamId: teamId,
                player: player,
                roster: roster,
              ),
            ),
        ],
      ),
      body: report.when(
        // Al editar se recalcula: se mantiene lo anterior sin parpadear.
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) {
          if (data == null) return const SizedBox();
          final total = data.total;
          final tiles = [
            (l.statCalled, '${total.called}'),
            (l.statStarts, '${total.starts}'),
            (l.statMinutes, '${total.minutes}'),
            (l.statAverage, total.avgMinutes.toStringAsFixed(1)),
            (l.csvGoals, '${total.goals}'),
            (l.csvAssists, '${total.assists}'),
            (l.csvYellows, '${total.yellows}'),
            (l.statReds, '${total.reds}'),
          ];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  _Header(player: total.player),
                  GridView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero, // sin el margen del área segura
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      mainAxisExtent:
                          24 + MediaQuery.textScalerOf(context).scale(72),
                    ),
                    itemCount: tiles.length,
                    itemBuilder: (_, i) =>
                        _StatTile(label: tiles[i].$1, value: tiles[i].$2),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
                    child: Text(
                      l.matchByMatch,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (data.matches.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(l.noPlayerMatches),
                    ),
                  for (final m in data.matches)
                    _MatchRow(
                      match: m.match,
                      stats: m.stats,
                      goalMinutes: m.goalMinutes,
                    ),
                ],
              ),
            ),
          );
        },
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
    final scheme = Theme.of(context).colorScheme;
    final details = [
      if (player.position != null) player.position!,
      if (!player.active) l.inactive,
    ].join(' · ');
    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundImage: player.photo != null
                  ? MemoryImage(player.photo!)
                  : null,
              child: player.photo == null
                  ? const Icon(Icons.person, size: 40)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.fullName,
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (details.isNotEmpty)
                    Text(details, style: TextStyle(color: scheme.onPrimary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${player.defaultNumber}',
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 40,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 30,
            height: 1.2,
            fontWeight: FontWeight.w900,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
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
    return Card(
      child: ListTile(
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
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        onTap: () =>
            context.go('/teams/${match.teamId}/matches/${match.id}/summary'),
      ),
    );
  }
}
