import 'package:banquillo/features/match_setup/presentation/matches_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Todos los partidos del club: calendario, resultados y en directo.
class MatchesPage extends ConsumerWidget {
  const MatchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(matchesProvider);
    final teams = ref.watch(teamNamesProvider);
    return Scaffold(
      // El selector de club solo lo tiene el administrador general.
      appBar: ref.watch(activeClubProvider) == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              actions: const [ClubSelector()],
            ),
      body: whenData(
        matches,
        (all) => MatchesLayout(
          emptyMessage: 'No hay partidos.',
          subtitle: 'Consulta los partidos de tu club',
          matches: [
            for (final m in all)
              _item(context, m, teams[m.teamId]?.name ?? 'Equipo'),
          ],
        ),
      ),
    );
  }

  MatchItem _item(BuildContext context, MatchInfo m, String team) => MatchItem(
    date: m.date,
    team: team,
    opponent: m.opponent,
    isHome: m.isHome,
    competition: m.competition,
    state: switch (m.status) {
      MatchStatus.scheduled => MatchState.scheduled,
      MatchStatus.inProgress => MatchState.live,
      MatchStatus.finished => MatchState.finished,
    },
    score: m.status == MatchStatus.scheduled
        ? null
        : '${m.ourScore} - ${m.rivalScore}',
    // En juego se ve el reloj en marcha.
    badge: m.isLive ? StatusChip(m) : null,
    onTap: () => showMatchDetail(context, m, team),
  );
}
