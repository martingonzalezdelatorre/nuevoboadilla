import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/club_crest.dart';
import '../../club/presentation/club_overview.dart';
import '../../club/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/matches_page.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/domain/team.dart';
import '../../sync/presentation/providers.dart' show canManageTeamsProvider;
import '../../teams/presentation/providers.dart';
import 'dashboard_layout.dart';
import 'menu_pages.dart' show newMatch;

/// Portada: lo que se juega, lo que viene, los últimos resultados y accesos.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider).value;
    final canManage = ref.watch(canManageTeamsProvider);
    final club = ref.watch(clubNameProvider).value ?? '';
    final crest = ref.watch(clubCrestProvider).value;

    var players = 0;
    final matches = <MatchInfo>[];
    for (final t in teams ?? const <Team>[]) {
      players += ref.watch(playersProvider(t.id!)).value?.length ?? 0;
      matches.addAll(ref.watch(matchesProvider(t.id!)).value ?? const []);
    }
    matches.sort((a, b) => a.date.compareTo(b.date));
    List<MatchInfo> having(MatchStatus status) =>
        matches.where((m) => m.status == status).toList();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final live = having(MatchStatus.inProgress);
    final upcoming = [
      for (final m in having(MatchStatus.scheduled))
        if (!m.date.isBefore(today)) m,
    ];
    final finished = having(MatchStatus.finished).reversed.toList();
    final names = {for (final t in teams ?? const <Team>[]) t.id: t.name};
    final items = [
      for (final list in [live, upcoming.take(5), finished.take(5)])
        [
          for (final m in list)
            matchItem(context, ref, m, names[m.teamId] ?? '', menu: false),
        ],
    ];

    QuickLink link(String label, IconData icon, String path) =>
        (label: label, icon: icon, onTap: () => context.go(path));

    return Scaffold(
      body: DashboardLayout(
        title: club.isEmpty ? l.appTitle : club,
        leading: crest == null ? null : ClubCrest(bytes: crest, size: 56),
        action: teams == null || (teams.isEmpty && !canManage)
            ? null
            : FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.greenStrong,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(64, 48),
                ),
                onPressed: () => teams.isEmpty
                    ? context.go('/teams/new')
                    : newMatch(context, teams),
                icon: const Icon(Icons.add),
                label: Text(teams.isEmpty ? 'Crear equipo' : l.newMatch),
              ),
        live: items[0].isEmpty
            ? null
            : DashboardMatches(title: 'En juego ahora', matches: items[0]),
        stats: [
          ClubStat(Icons.groups, 'Equipos', teams?.length ?? 0),
          ClubStat(Icons.person, 'Jugadores', players),
          ClubStat(Icons.event, 'Próximos', upcoming.length),
          ClubStat(Icons.flag, 'Jugados', finished.length),
        ],
        upcoming: items[1],
        results: items[2],
        onAllMatches: () => context.go('/matches'),
        links: [
          link('Mi club', Icons.shield, '/club'),
          link(l.matches, Icons.calendar_month, '/matches'),
          link(l.matchSingle, Icons.sports_soccer, '/match'),
          link(l.teams, Icons.groups, '/teams'),
          link(l.statsTitle, Icons.leaderboard, '/stats'),
          link('Informes', Icons.description, '/reports'),
          link(l.settings, Icons.settings, '/settings'),
        ],
      ),
    );
  }
}
