import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../stats/presentation/export_season.dart';
import '../../stats/presentation/season_stats_page.dart';
import '../../stats/presentation/stats_overview.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/providers.dart';
import 'reports_layout.dart';

/// Reúne en un sitio los informes y exportaciones de cada equipo.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  int? _teamId;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    return Scaffold(
      appBar: isWide(context)
          ? null
          : AppBar(leading: BackButton(onPressed: () => context.go('/'))),
      body: teams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => ReportsLayout(
          children: list.isEmpty ? [Text(l.noTeams)] : _reports(list),
        ),
      ),
    );
  }

  List<Widget> _reports(List<Team> teams) {
    final team = teams.where((t) => t.id == _teamId).firstOrNull ?? teams.first;
    final matches = ref.watch(matchesProvider(team.id!)).value ?? const [];
    final finished =
        matches.where((m) => m.status == MatchStatus.finished).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final stats = ref.watch(seasonStatsProvider(team.id!));
    final players = ref.watch(playersProvider(team.id!)).value ?? const [];
    final ready = !_busy && stats.hasValue && finished.isNotEmpty;

    Widget export(SeasonExportFormat format, String label, IconData icon) =>
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.greenStrong,
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 48),
          ),
          onPressed: ready
              ? () async {
                  setState(() => _busy = true);
                  await exportSeasonStats(
                    context,
                    format,
                    stats.requireValue,
                    teamName: team.name,
                    totalMatches: finished.length,
                  );
                  if (mounted) setState(() => _busy = false);
                }
              : null,
          icon: Icon(icon),
          label: Text(label),
        );

    return [
      if (teams.length > 1) ...[
        TeamSelector<int>(
          options: [for (final t in teams) (t.id!, t.name)],
          selected: team.id!,
          onSelected: (id) => setState(() => _teamId = id),
        ),
        const SizedBox(height: 16),
      ],
      ReportSection(
        title: 'Resumen de temporada',
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  finished.isEmpty
                      ? 'Se podrá exportar al terminar el primer partido.'
                      : 'Minutos, goles, asistencias y tarjetas de cada '
                            'jugador (${finished.length} '
                            '${finished.length == 1 ? 'partido' : 'partidos'}).',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    export(SeasonExportFormat.pdf, 'PDF', Icons.picture_as_pdf),
                    export(SeasonExportFormat.csv, 'CSV', Icons.table_chart),
                    export(SeasonExportFormat.json, 'JSON', Icons.data_object),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ReportSection(
        title: 'Informes de partidos',
        empty: 'Todavía no hay partidos terminados.',
        children: [
          for (final m in finished)
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(m.opponent),
              subtitle: Text(
                '${DateFormat('d MMM yyyy', 'es').format(m.date)} · '
                'PDF, imagen o CSV',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  context.go('/teams/${team.id}/matches/${m.id}/summary'),
            ),
        ],
      ),
      ReportSection(
        title: 'Fichas de jugadores',
        empty: 'Este equipo no tiene jugadores.',
        children: [
          for (final p in players)
            ListTile(
              leading: CircleAvatar(child: Text('${p.defaultNumber}')),
              title: Text(p.fullName),
              subtitle: p.position == null ? null : Text(p.position!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/teams/${team.id}/players/${p.id}'),
            ),
        ],
      ),
    ];
  }
}
