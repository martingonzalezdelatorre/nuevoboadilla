import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../domain/season_stats.dart';

/// Estadísticas acumuladas de la temporada (todos los partidos terminados).
final seasonStatsProvider = FutureProvider.autoDispose
    .family<List<PlayerSeasonStats>, int>((ref, teamId) async {
      final matches = await ref.watch(matchesProvider(teamId).future);
      final roster = await ref.watch(playersProvider(teamId).future);
      final repo = ref.read(liveRepositoryProvider);
      final finished = [
        for (final m in matches.where((m) => m.status == MatchStatus.finished))
          await repo.load(m.id!),
      ];
      return SeasonStatsCalculator.compute(roster, finished);
    });

class SeasonStatsPage extends ConsumerStatefulWidget {
  const SeasonStatsPage({super.key, required this.teamId, this.showBack = true});
  final int teamId;

  /// Si es false (pestaña del menú inferior) no hay botón atrás; si es true
  /// vuelve a la plantilla del equipo.
  final bool showBack;

  @override
  ConsumerState<SeasonStatsPage> createState() => _SeasonStatsPageState();
}

class _SeasonStatsPageState extends ConsumerState<SeasonStatsPage> {
  int _sortColumn = 0;
  bool _ascending = true;

  num _value(PlayerSeasonStats s, int col) => switch (col) {
    0 => s.player.defaultNumber,
    1 => s.called,
    2 => s.starts,
    3 => s.seconds,
    4 => s.avgMinutes,
    5 => s.goals,
    6 => s.assists,
    7 => s.yellows,
    _ => s.reds,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(seasonStatsProvider(widget.teamId));
    final matches = ref.watch(matchesProvider(widget.teamId)).value ?? const [];
    final finishedCount = matches
        .where((m) => m.status == MatchStatus.finished)
        .length;
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == widget.teamId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: widget.showBack
            ? BackButton(
                onPressed: () => context.go('/teams/${widget.teamId}'),
              )
            : null,
        title: Text('${team?.name ?? ''} · ${l.statsTitle}'),
      ),
      body: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (finishedCount == 0) {
            return Center(child: Text(l.noFinishedMatches));
          }
          final rows = [...list]
            ..sort((a, b) {
              final c = _value(
                a,
                _sortColumn,
              ).compareTo(_value(b, _sortColumn));
              return _ascending ? c : -c;
            });

          DataColumn col(String label, int i, {String? tip}) => DataColumn(
            label: Tooltip(
              message: tip ?? label,
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            numeric: i > 0,
            onSort: (c, asc) => setState(() {
              _sortColumn = c;
              _ascending = asc;
            }),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.finishedMatchesCount(finishedCount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumn,
                    sortAscending: _ascending,
                    columnSpacing: 22,
                    dataRowMinHeight: 48,
                    columns: [
                      col(l.colPlayer, 0),
                      col(l.colCalled, 1),
                      col(l.colStarts, 2),
                      col(l.colMinutes, 3),
                      col(l.colAvg, 4),
                      col(l.colGoals, 5),
                      col(l.colAssists, 6),
                      col(l.colYellow, 7),
                      col(l.colRed, 8),
                    ],
                    rows: [
                      for (final s in rows)
                        DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '${s.player.defaultNumber}  ${s.player.fullName}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            DataCell(Text('${s.called}')),
                            DataCell(Text('${s.starts}')),
                            DataCell(Text('${s.minutes}')),
                            DataCell(Text(s.avgMinutes.toStringAsFixed(1))),
                            DataCell(Text('${s.goals}')),
                            DataCell(Text('${s.assists}')),
                            DataCell(Text('${s.yellows}')),
                            DataCell(Text('${s.reds}')),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.statsLegend,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
