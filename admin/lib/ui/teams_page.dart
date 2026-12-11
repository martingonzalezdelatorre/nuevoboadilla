import 'package:banquillo/app/design/bq_button.dart';
import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';
import 'team_page.dart' show teamRecordFor, teamRoute;

/// Equipos del club con su situación: jugando ahora, próximo partido o nada.
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(teamsProvider);
    final matches = ref.watch(matchesProvider).value ?? const <MatchInfo>[];
    final profile = ref.watch(profileProvider).value;
    final isClubAdmin = profile?.isClubAdmin ?? false;
    final isCoordinator = profile?.isCoordinator ?? false;
    return Scaffold(
      body: teams.when(
        loading: () => const TeamsSkeleton(),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text('No se pudieron cargar los datos: $e'),
        ),
        data: (list) => TeamsLayout(
          categoryOrder: [
            for (final c
                in ref.watch(categoriesProvider).value ?? const <Category>[])
              c.name,
          ],
          emptyMessage:
              'Todavía no hay equipos. Aparecerán cuando los entrenadores '
              'sincronicen Banquillo.',
          action: isClubAdmin || isCoordinator
              ? BqButton(
                  label: 'Gestionar equipos',
                  icon: Icons.settings_outlined,
                  kind: BqButtonKind.outline,
                  onPressed: () =>
                      context.go(isClubAdmin ? '/admin' : '/manage-teams'),
                )
              : null,
          teams: [
            for (final t in list)
              _item(context, t, [
                for (final m in matches)
                  if (m.teamId == t.id) m,
              ]),
          ],
        ),
      ),
    );
  }

  TeamItem _item(BuildContext context, Team team, List<MatchInfo> matches) {
    final live = matches.where((m) => m.isLive).firstOrNull;
    final next =
        (matches.where((m) => m.status == MatchStatus.scheduled).toList()
              ..sort((a, b) => a.date.compareTo(b.date)))
            .firstOrNull;
    return TeamItem(
      name: team.name,
      category: team.category,
      division: team.division,
      football: team.football,
      record: teamRecordFor(matches, team.id),
      live: live != null,
      detail: live != null
          ? 'Jugando ahora contra ${live.opponent}'
          : next != null
          ? 'Próximo: ${next.opponent} · ${formatDate(next.date)}'
          : 'Sin partidos próximos',
      onTap: () => context.go(teamRoute(team.id)),
    );
  }
}
