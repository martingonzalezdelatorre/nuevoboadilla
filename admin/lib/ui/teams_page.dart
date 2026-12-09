import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';

/// Equipos del club con su situación: jugando ahora, próximo partido o nada.
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teams = ref.watch(teamsProvider);
    final matches = ref.watch(matchesProvider).value ?? const <MatchInfo>[];
    final isClubAdmin = ref.watch(profileProvider).value?.isClubAdmin ?? false;
    return Scaffold(
      // El selector de club solo lo tiene el administrador general.
      appBar: ref.watch(activeClubProvider) == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              actions: const [ClubSelector()],
            ),
      body: whenData(
        teams,
        (list) => TeamsLayout(
          emptyMessage:
              'Todavía no hay equipos. Aparecerán cuando los entrenadores '
              'sincronicen Banquillo.',
          action: isClubAdmin
              ? OutlinedButton.icon(
                  onPressed: () => context.go('/admin'),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Gestionar equipos'),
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
    final target = live ?? next;
    return TeamItem(
      name: team.name,
      category: team.category,
      football: team.football,
      live: live != null,
      detail: live != null
          ? 'Jugando ahora contra ${live.opponent}'
          : next != null
          ? 'Próximo: ${next.opponent} · ${formatDate(next.date)}'
          : 'Sin partidos próximos',
      onTap: target == null
          ? null
          : () => showMatchDetail(context, target, team.name),
    );
  }
}
