import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/features/club/domain/club_summary.dart';
import 'package:banquillo/features/stats/presentation/stats_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Resultados del club y de cada equipo, a partir de los marcadores.
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  String? _teamId; // null = todo el club

  static List<ClubResult> _results(Iterable<MatchInfo> matches) => [
    for (final m in matches)
      if (m.status == MatchStatus.finished)
        ClubResult(m.date, m.ourScore, m.rivalScore),
  ];

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider).value ?? const <Team>[];
    final matches = ref.watch(matchesProvider);
    final selected = teams.any((t) => t.id == _teamId) ? _teamId : null;
    return PageBody(
      title: 'Estadísticas',
      children: [
        whenData(matches, (all) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (teams.isNotEmpty) ...[
                TeamSelector<String?>(
                  options: [
                    (null, 'Todo el club'),
                    for (final t in teams) (t.id, t.name),
                  ],
                  selected: selected,
                  onSelected: (id) => setState(() => _teamId = id),
                ),
                const SizedBox(height: 12),
              ],
              ResultsOverview(
                _results(
                  all.where((m) => selected == null || m.teamId == selected),
                ),
              ),
              const SectionTitle('Comparativa de equipos'),
              if (teams.isEmpty)
                const EmptyNote('Todavía no hay equipos.')
              else
                _table(teams, all),
            ],
          );
        }),
      ],
    );
  }

  Widget _table(List<Team> teams, List<MatchInfo> matches) {
    const headers = ['PJ', 'V', 'E', 'D', 'GF', 'GC', 'DG'];
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              columnSpacing: 24,
              columns: [
                const DataColumn(label: Text('Equipo')),
                for (final h in headers)
                  DataColumn(label: Text(h), numeric: true),
              ],
              rows: [
                for (final team in teams)
                  _row(
                    team,
                    _results(matches.where((m) => m.teamId == team.id)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  DataRow _row(Team team, List<ClubResult> results) {
    final progress = seasonProgress(results);
    final last = progress.isEmpty ? null : progress.last;
    final scored = results.fold(0, (sum, r) => sum + r.ourScore);
    final conceded = results.fold(0, (sum, r) => sum + r.rivalScore);
    return DataRow(
      cells: [
        DataCell(Text(team.name)),
        for (final value in [
          results.length,
          last?.wins ?? 0,
          last?.draws ?? 0,
          last?.losses ?? 0,
          scored,
          conceded,
          scored - conceded,
        ])
          DataCell(Text('$value')),
      ],
    );
  }
}
