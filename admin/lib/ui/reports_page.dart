import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/features/reports/data/results_csv.dart';
import 'package:banquillo/features/reports/presentation/reports_layout.dart';
import 'package:banquillo/features/stats/presentation/stats_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Resultados del club o de un equipo, con descarga en CSV.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  String? _teamId; // null = todo el club
  bool _busy = false;

  Future<void> _download(List<ResultLine> lines) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await deliverCsv(buildResultsCsv(lines), 'resultados');
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo generar el informe.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider).value ?? const <Team>[];
    final names = ref.watch(teamNamesProvider);
    final matches = ref.watch(matchesProvider);
    final selected = teams.any((t) => t.id == _teamId) ? _teamId : null;
    return Scaffold(
      // El selector de club solo lo tiene el administrador general.
      appBar: ref.watch(activeClubProvider) == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              actions: const [ClubSelector()],
            ),
      body: whenData(matches, (all) {
        final finished = [
          for (final m in all)
            if (m.status == MatchStatus.finished &&
                (selected == null || m.teamId == selected))
              m,
        ]..sort((a, b) => b.date.compareTo(a.date));
        String name(MatchInfo m) => names[m.teamId]?.name ?? 'Equipo';
        return ReportsLayout(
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
              const SizedBox(height: 16),
            ],
            ReportSection(
              title: 'Informe de resultados',
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.greenStrong,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _busy || finished.isEmpty
                          ? null
                          : () => _download([
                              for (final m in finished)
                                ResultLine(
                                  team: name(m),
                                  date: m.date,
                                  isHome: m.isHome,
                                  opponent: m.opponent,
                                  competition: m.competition,
                                  ourScore: m.ourScore,
                                  rivalScore: m.rivalScore,
                                ),
                            ]),
                      icon: const Icon(Icons.download),
                      label: const Text('Descargar CSV'),
                    ),
                  ),
                ),
              ],
            ),
            ReportSection(
              title: 'Partidos terminados',
              empty: 'Todavía no hay partidos terminados.',
              children: [
                for (final m in finished)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text('${name(m)} vs ${m.opponent}'),
                    subtitle: Text(formatDate(m.date)),
                    trailing: Text(
                      '${m.ourScore} - ${m.rivalScore}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    onTap: () => showMatchDetail(context, m, name(m)),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
