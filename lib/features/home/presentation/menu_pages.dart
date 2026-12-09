import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/widgets/page_frame.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/calendar_import_dialog.dart';
import '../../match_setup/presentation/matches_layout.dart';
import '../../match_setup/presentation/matches_page.dart';
import '../../match_setup/presentation/providers.dart';
import '../../stats/presentation/season_stats_page.dart';
import '../../stats/presentation/stats_overview.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/providers.dart';

/// Partidos de todos los equipos.
class AllMatchesPage extends ConsumerWidget {
  const AllMatchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    return Scaffold(
      // En móvil se llega desde Inicio; con menú lateral no hace falta volver.
      appBar: isWide(context)
          ? null
          : AppBar(leading: BackButton(onPressed: () => context.go('/'))),
      body: teams.when(
        loading: () => const _Loading(),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return _Empty(
              message: l.noTeams,
              action: FilledButton(
                onPressed: () => context.go('/teams'),
                child: Text(l.teams),
              ),
            );
          }
          final matches = _allMatches(ref, list);
          if (matches == null) return const _Loading();
          final names = {for (final t in list) t.id: t.name};
          return MatchesLayout(
            emptyMessage: l.noMatchesYet,
            actions: matchActions(
              context,
              onImport: () async {
                final id = await _chooseTeam(context, list);
                if (id != null && context.mounted) {
                  await showCalendarImport(context, teamId: id);
                }
              },
              onNew: () => newMatch(context, list),
            ),
            matches: [
              for (final m in matches)
                matchItem(context, ref, m, names[m.teamId] ?? ''),
            ],
          );
        },
      ),
    );
  }
}

/// Acceso directo al partido que toca: el que está en juego o, si no hay,
/// el próximo programado.
class CurrentMatchPage extends ConsumerWidget {
  const CurrentMatchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return _MenuScaffold(
      title: l.matchSingle,
      showBack: false,
      builder: (teams) {
        final matches = _allMatches(ref, teams);
        if (matches == null) return const _Loading();
        final current = pickCurrentMatch(matches, DateTime.now());
        if (current == null) return _Empty(message: l.noPendingMatch);
        final name = teams.firstWhere((t) => t.id == current.teamId).name;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: MatchRow(
                matchItem(context, ref, current, name, menu: false),
                showDate: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// El partido en juego; si no hay, el programado más próximo a partir de hoy
/// y, en su defecto, el programado pasado más reciente.
MatchInfo? pickCurrentMatch(List<MatchInfo> matches, DateTime now) {
  final live = matches.where((m) => m.status == MatchStatus.inProgress);
  if (live.isNotEmpty) return live.first;
  final scheduled =
      matches.where((m) => m.status == MatchStatus.scheduled).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  final today = DateTime(now.year, now.month, now.day);
  return scheduled.where((m) => !m.date.isBefore(today)).firstOrNull ??
      scheduled.lastOrNull;
}

/// Estadísticas: se ve un equipo y, si hay varios, se elige arriba.
class StatsMenuPage extends ConsumerStatefulWidget {
  const StatsMenuPage({super.key});

  @override
  ConsumerState<StatsMenuPage> createState() => _StatsMenuPageState();
}

class _StatsMenuPageState extends ConsumerState<StatsMenuPage> {
  int? _teamId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider).value ?? const <Team>[];
    if (teams.isEmpty) {
      // Cargando o sin equipos: lo resuelve el marco común.
      return _MenuScaffold(
        title: l.statsTitle,
        showBack: false,
        newMatchButton: false,
        builder: (_) => const _Loading(),
      );
    }
    final selected = teams.any((t) => t.id == _teamId)
        ? _teamId!
        : teams.first.id!;
    return SeasonStatsPage(
      key: ValueKey(selected),
      teamId: selected,
      showBack: false,
      selector: teams.length == 1
          ? null
          : TeamSelector<int>(
              options: [for (final t in teams) (t.id!, t.name)],
              selected: selected,
              onSelected: (id) => setState(() => _teamId = id),
            ),
    );
  }
}

/// Une los partidos de todos los equipos; null mientras alguno esté cargando.
List<MatchInfo>? _allMatches(WidgetRef ref, List<Team> teams) {
  final all = [for (final t in teams) ref.watch(matchesProvider(t.id!)).value];
  if (all.any((m) => m == null)) return null;
  return [for (final m in all) ...m!];
}

class _MenuScaffold extends ConsumerWidget {
  const _MenuScaffold({
    required this.title,
    required this.builder,
    this.showBack = true,
    this.newMatchButton = true,
  });
  final String title;

  /// Las pantallas del menú inferior no llevan botón atrás.
  final bool showBack;
  final bool newMatchButton;
  final Widget Function(List<Team> teams) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    final list = teams.value ?? const <Team>[];
    return Scaffold(
      floatingActionButton: newMatchButton && list.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => newMatch(context, list),
              icon: const Icon(Icons.add),
              label: Text(l.newMatch),
            )
          : null,
      body: PageFrame(
        title: title,
        maxWidth: 760,
        actions: [
          if (showBack)
            TextButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Inicio'),
            ),
        ],
        children: [
          teams.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('$e'),
            data: (list) => list.isEmpty
                ? SurfaceCard(
                    child: EmptyState(
                      message: l.noTeams,
                      icon: Icons.groups_outlined,
                      action: FilledButton(
                        onPressed: () => context.go('/teams'),
                        child: Text(l.teams),
                      ),
                    ),
                  )
                : builder(list),
          ),
        ],
      ),
    );
  }
}

Future<void> newMatch(BuildContext context, List<Team> teams) async {
  final id = await _chooseTeam(context, teams);
  if (id != null && context.mounted) context.go('/teams/$id/matches/new');
}

/// Con un solo equipo no hace falta preguntar.
Future<int?> _chooseTeam(BuildContext context, List<Team> teams) async {
  if (teams.length == 1) return teams.first.id;
  return showDialog<int>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(AppLocalizations.of(c).chooseTeam),
      children: [
        for (final t in teams)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, t.id),
            child: Text(t.name),
          ),
      ],
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.action});
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sports_soccer,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
