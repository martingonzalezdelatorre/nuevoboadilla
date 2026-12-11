import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/features/reports/data/results_csv.dart';
import 'package:banquillo/features/reports/presentation/reports_layout.dart';
import 'package:banquillo/features/stats/presentation/team_scope.dart';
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
  static const _page = 25;

  TeamScope _scope = const TeamScope.all();
  int _visible = _page;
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
    final teams = [
      for (final t in ref.watch(teamsProvider).value ?? const <Team>[])
        ScopeTeam(
          id: t.id,
          name: t.name,
          category: t.category,
          division: t.division,
        ),
    ];
    final names = ref.watch(teamNamesProvider);
    final matches = ref.watch(matchesProvider);
    final scope = _scope.validFor(teams);
    final ids = {for (final t in scope.select(teams)) t.id};
    return Scaffold(
      body: whenData(matches, (all) {
        final finished = [
          for (final m in all)
            if (m.status == MatchStatus.finished && ids.contains(m.teamId)) m,
        ]..sort((a, b) => b.date.compareTo(a.date));
        String name(MatchInfo m) => names[m.teamId]?.name ?? 'Equipo';
        return ReportsLayout(
          children: [
            if (teams.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: TeamScopeField(
                    teams: teams,
                    value: scope,
                    onChanged: (v) => setState(() {
                      _scope = v;
                      _visible = _page;
                    }),
                  ),
                ),
              ),
              const SizedBox(height: BqSpace.lg),
            ],
            ReportSection(
              title: 'Informe de resultados',
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    finished.length == 1
                        ? '1 partido terminado en «${scope.label(teams)}».'
                        : '${finished.length} partidos terminados en '
                              '«${scope.label(teams)}».',
                  ),
                ),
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
                for (final m in finished.take(_visible))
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
                if (finished.length > _visible)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextButton(
                      onPressed: () => setState(() => _visible += _page),
                      child: Text(
                        'Mostrar más (${finished.length - _visible} restantes)',
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
