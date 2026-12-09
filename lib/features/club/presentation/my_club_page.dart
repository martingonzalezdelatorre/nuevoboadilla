import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import '../domain/club_summary.dart';
import 'club_crest.dart';
import 'club_overview.dart';
import 'providers.dart';

typedef _Summary = ({
  int teams,
  int players,
  int matches,
  int competitions,
  Map<String, int> categories,
  List<WeekTally> progress,
});

/// Datos de «Mi club» a partir de lo guardado en este dispositivo.
final _summaryProvider = FutureProvider.autoDispose<_Summary>((ref) async {
  final teams = await ref.watch(teamsProvider.future);
  final live = ref.read(liveRepositoryProvider);
  var players = 0;
  final matches = <MatchInfo>[];
  for (final t in teams) {
    players += (await ref.watch(playersProvider(t.id!).future)).length;
    matches.addAll(await ref.watch(matchesProvider(t.id!).future));
  }
  final results = <ClubResult>[];
  for (final m in matches.where((m) => m.status == MatchStatus.finished)) {
    final state = await live.load(m.id!);
    results.add(ClubResult(m.date, state.ourScore, state.rivalScore));
  }
  return (
    teams: teams.length,
    players: players,
    matches: matches.length,
    competitions: competitionCount(matches.map((m) => m.competition)),
    categories: teamsByCategory(teams.map((t) => t.category)),
    progress: seasonProgress(results),
  );
});

/// Vista «Mi club»: nombre, escudo y cifras del club.
class MyClubPage extends ConsumerWidget {
  const MyClubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(_summaryProvider);
    final name = ref.watch(clubNameProvider).value ?? '';
    final crest = ref.watch(clubCrestProvider).value;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.brightness == Brightness.light
          ? AppColors.mist
          : null,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Mi club'),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No se pudieron cargar los datos del club.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref.invalidate(_summaryProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (s) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: ClubOverview(
                  name: name,
                  crest: ClubCrest(bytes: crest, size: 72),
                  action: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.greenStrong,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(64, 48),
                    ),
                    onPressed: () => context.go('/settings/club'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar club'),
                  ),
                  stats: [
                    ClubStat(Icons.groups, 'Equipos', s.teams),
                    ClubStat(Icons.person, 'Jugadores', s.players),
                    ClubStat(Icons.calendar_month, 'Partidos', s.matches),
                    ClubStat(
                      Icons.emoji_events,
                      'Competiciones',
                      s.competitions,
                    ),
                  ],
                  categories: s.categories,
                  progress: s.progress,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
