import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import 'player_form_dialog.dart';
import 'providers.dart';
import 'teams_page.dart' show confirmDialog;

/// Plantilla de un equipo: crear, editar y borrar jugadores.
class RosterPage extends ConsumerWidget {
  const RosterPage({super.key, required this.teamId});
  final int teamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final players = ref.watch(playersProvider(teamId));
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == teamId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(team?.name ?? l.roster),
        // En pantallas estrechas, solo iconos (con tooltip) para que quepan.
        actions: [
          if (isWide(context)) ...[
            TextButton.icon(
              onPressed: () => context.go('/teams/$teamId/stats'),
              icon: const Icon(Icons.bar_chart),
              label: Text(l.statsTitle),
            ),
            TextButton.icon(
              onPressed: () => context.go('/teams/$teamId/matches'),
              icon: const Icon(Icons.sports_soccer),
              label: Text(l.matches),
            ),
          ] else ...[
            IconButton(
              tooltip: l.statsTitle,
              icon: const Icon(Icons.bar_chart),
              onPressed: () => context.go('/teams/$teamId/stats'),
            ),
            IconButton(
              tooltip: l.matches,
              icon: const Icon(Icons.sports_soccer),
              onPressed: () => context.go('/teams/$teamId/matches'),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPlayerForm(context, teamId: teamId),
        icon: const Icon(Icons.person_add),
        label: Text(l.newPlayer),
      ),
      body: players.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) return Center(child: Text(l.noPlayers));
          // Dorsales habituales repetidos en la plantilla (aviso suave).
          final counts = <int, int>{};
          for (final p in list.where((p) => p.active)) {
            counts[p.defaultNumber] = (counts[p.defaultNumber] ?? 0) + 1;
          }
          final tiles = [
            for (final p in list)
              _PlayerCard(
                player: p,
                duplicated: p.active && (counts[p.defaultNumber] ?? 0) > 1,
                allPlayers: list,
              ),
          ];
          // Ancho: rejilla de 2+ columnas; móvil: una columna.
          if (isWide(context)) {
            return GridView.count(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              crossAxisCount: MediaQuery.sizeOf(context).width >= 1100 ? 3 : 2,
              mainAxisExtent: null,
              childAspectRatio: 4,
              children: tiles,
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
            children: tiles,
          );
        },
      ),
    );
  }
}

class _PlayerCard extends ConsumerWidget {
  const _PlayerCard({
    required this.player,
    required this.duplicated,
    required this.allPlayers,
  });
  final Player player;
  final bool duplicated;
  final List<Player> allPlayers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final repo = ref.read(teamRepositoryProvider);

    return Card(
      margin: const EdgeInsets.all(4),
      color: player.active ? null : scheme.surfaceContainerHighest.withAlpha(120),
      child: InkWell(
        onTap: () => showPlayerForm(context,
            teamId: player.teamId, player: player, roster: allPlayers),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: duplicated ? scheme.error : scheme.primary,
              foregroundColor: duplicated ? scheme.onError : scheme.onPrimary,
              backgroundImage:
                  player.photo != null ? MemoryImage(player.photo!) : null,
              child: player.photo == null
                  ? Text('${player.defaultNumber}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${player.defaultNumber}  ${player.fullName}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  Text([
                    if (player.position != null) player.position!,
                    if (!player.active) l.inactive,
                  ].join(' · ')),
                ],
              ),
            ),
            if (duplicated)
              Icon(Icons.warning_amber_rounded, color: scheme.error),
            Switch(
              value: player.active,
              onChanged: (v) => repo.savePlayer(player.copyWith(active: v)),
            ),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDialog(
                    context, l.confirmDeletePlayer(player.fullName));
                if (ok) await repo.deletePlayer(player.id!);
              },
            ),
          ]),
        ),
      ),
    );
  }
}
