import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/calendar_import_dialog.dart';
import '../../match_setup/presentation/matches_page.dart' show MatchTile;
import '../../match_setup/presentation/providers.dart';
import '../../stats/presentation/season_stats_page.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/providers.dart';

/// Partidos de todos los equipos, del más reciente al más antiguo.
class AllMatchesPage extends ConsumerWidget {
  const AllMatchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return _MenuScaffold(
      title: l.matches,
      calendarImport: true,
      builder: (teams) {
        final matches = _allMatches(ref, teams);
        if (matches == null) return const _Loading();
        if (matches.isEmpty) return _Empty(message: l.noMatchesYet);
        // De la primera jornada a la última.
        matches.sort((a, b) => a.date.compareTo(b.date));
        final names = {for (final t in teams) t.id: t.name};
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final m in matches)
              MatchTile(match: m, teamName: names[m.teamId]),
          ],
        );
      },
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
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [MatchTile(match: current, teamName: name)],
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

/// Estadísticas: con un solo equipo se muestran directamente; con varios,
/// primero se elige.
class StatsMenuPage extends ConsumerWidget {
  const StatsMenuPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final single = ref.watch(teamsProvider).value;
    if (single != null && single.length == 1) {
      return SeasonStatsPage(teamId: single.first.id!, showBack: false);
    }
    return _MenuScaffold(
      title: l.statsTitle,
      showBack: false,
      newMatchButton: false,
      builder: (teams) => ListView(
        children: [
          for (final t in teams)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: const Icon(Icons.leaderboard),
                title: Text(t.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/teams/${t.id}/stats'),
              ),
            ),
        ],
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
    this.calendarImport = false,
  });
  final String title;

  /// Las pantallas del menú inferior no llevan botón atrás.
  final bool showBack;
  final bool newMatchButton;
  final bool calendarImport;
  final Widget Function(List<Team> teams) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    final list = teams.value ?? const <Team>[];
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: showBack
            ? BackButton(onPressed: () => context.go('/'))
            : null,
        title: Text(title),
        actions: [
          if (calendarImport && list.isNotEmpty)
            IconButton(
              tooltip: l.importCalendar,
              icon: const Icon(Icons.upload_file),
              onPressed: () async {
                final id = await _chooseTeam(context, list);
                if (id != null && context.mounted) {
                  await showCalendarImport(context, teamId: id);
                }
              },
            ),
        ],
      ),
      floatingActionButton: newMatchButton && list.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _newMatch(context, list),
              icon: const Icon(Icons.add),
              label: Text(l.newMatch),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: teams.when(
            loading: () => const _Loading(),
            error: (e, _) => Text('$e'),
            data: (list) => list.isEmpty
                ? _Empty(
                    message: l.noTeams,
                    action: FilledButton(
                      onPressed: () => context.go('/teams'),
                      child: Text(l.teams),
                    ),
                  )
                : builder(list),
          ),
        ),
      ),
    );
  }

  Future<void> _newMatch(BuildContext context, List<Team> teams) async {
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
