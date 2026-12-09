import 'package:banquillo/features/club/presentation/club_overview.dart';
import 'package:banquillo/features/home/presentation/dashboard_layout.dart';
import 'package:banquillo/features/match_setup/presentation/matches_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Panel principal: partidos en juego ahora y alineaciones de los próximos.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider);
    final teams = ref.watch(teamsProvider).value ?? const <Team>[];
    final names = ref.watch(teamNamesProvider);
    final profile = ref.watch(profileProvider).value;

    QuickLink link(String label, IconData icon, String path) =>
        (label: label, icon: icon, onTap: () => context.go(path));

    MatchItem item(MatchInfo m) {
      final team = names[m.teamId]?.name ?? 'Equipo';
      final finished = m.status == MatchStatus.finished;
      return MatchItem(
        date: m.date,
        team: team,
        opponent: m.opponent,
        isHome: m.isHome,
        competition: m.competition,
        state: finished ? MatchState.finished : MatchState.scheduled,
        score: finished ? '${m.ourScore} - ${m.rivalScore}' : null,
        onTap: () => showMatchDetail(context, m, team),
      );
    }

    return Scaffold(
      // El selector de club solo lo tiene el administrador general.
      appBar: ref.watch(activeClubProvider) == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              actions: const [ClubSelector()],
            ),
      body: whenData(matches, (all) {
        final sorted = [...all]..sort((a, b) => a.date.compareTo(b.date));
        final live = sorted.where((m) => m.isLive).toList();
        final upcoming = sorted
            .where((m) => m.status == MatchStatus.scheduled)
            .toList();
        final finished = sorted.reversed
            .where((m) => m.status == MatchStatus.finished)
            .toList();
        return DashboardLayout(
          title: profile == null || profile.clubName.isEmpty
              ? 'Dashboard'
              : profile.clubName,
          live: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('En juego ahora'),
              if (live.isEmpty)
                const EmptyNote('Ningún equipo está jugando en este momento.')
              else
                for (final m in live) MatchCard(match: m, showLineup: true),
            ],
          ),
          stats: [
            ClubStat(Icons.groups, 'Equipos', teams.length),
            ClubStat(Icons.play_circle, 'En juego', live.length),
            ClubStat(Icons.event, 'Próximos', upcoming.length),
            ClubStat(Icons.flag, 'Jugados', finished.length),
          ],
          upcoming: [for (final m in upcoming.take(5)) item(m)],
          results: [for (final m in finished.take(5)) item(m)],
          onAllMatches: () => context.go('/matches'),
          links: [
            link('Equipos', Icons.groups, '/teams'),
            link('Partidos', Icons.calendar_month, '/matches'),
            link('Estadísticas', Icons.leaderboard, '/stats'),
            link('Informes', Icons.description, '/reports'),
            link('Ajustes', Icons.settings, '/settings'),
          ],
          extra: [
            const SectionTitle('Alineaciones de los próximos partidos'),
            if (upcoming.isEmpty)
              const EmptyNote('No hay partidos programados.')
            else
              for (final m in upcoming.take(8))
                MatchCard(match: m, showLineup: true),
          ],
        );
      }),
    );
  }
}
