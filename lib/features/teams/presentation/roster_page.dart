import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'player_form_dialog.dart';
import 'providers.dart';
import 'roster_import_dialog.dart';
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
        leading: BackButton(onPressed: () => context.go('/teams')),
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
          IconButton(
            tooltip: l.importPlayers,
            icon: const Icon(Icons.upload_file),
            // Hace falta la plantilla cargada para detectar repetidos.
            onPressed: players.hasValue
                ? () => showRosterImport(
                    context,
                    teamId: teamId,
                    roster: players.requireValue,
                  )
                : null,
          ),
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
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.noPlayers),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        showRosterImport(context, teamId: teamId, roster: list),
                    icon: const Icon(Icons.upload_file),
                    label: Text(l.importPlayers),
                  ),
                ],
              ),
            );
          }
          // Dorsales habituales repetidos en la plantilla (aviso suave).
          final counts = <int, int>{};
          for (final p in list.where((p) => p.active)) {
            counts[p.defaultNumber] = (counts[p.defaultNumber] ?? 0) + 1;
          }
          // Rejilla responsive: caben tantas columnas como permita el ancho
          // (2 en móvil, más en tablet y escritorio).
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 210,
              // Alto fijo, ampliado si el usuario usa letra grande.
              mainAxisExtent: 178 + MediaQuery.textScalerOf(context).scale(64),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              return _PlayerCard(
                player: p,
                duplicated: p.active && (counts[p.defaultNumber] ?? 0) > 1,
              );
            },
          );
        },
      ),
    );
  }
}

class _PlayerCard extends ConsumerWidget {
  const _PlayerCard({required this.player, required this.duplicated});
  final Player player;
  final bool duplicated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final repo = ref.read(teamRepositoryProvider);

    final number = '${player.defaultNumber}';

    return Card(
      margin: const EdgeInsets.all(4),
      clipBehavior: Clip.antiAlias,
      color: player.active ? null : scheme.surfaceContainerHighest,
      child: InkWell(
        onTap: () => context.go('/teams/${player.teamId}/players/${player.id}'),
        child: Column(
          children: [
            // Cabecera tipo cromo: franja de color con el dorsal.
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              color: duplicated
                  ? scheme.error
                  : player.active
                  ? scheme.primary
                  : scheme.outline,
              child: Row(
                children: [
                  Text(
                    number,
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  if (duplicated)
                    Icon(Icons.warning_amber_rounded, color: scheme.onError),
                ],
              ),
            ),
            const SizedBox(height: 10),
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              backgroundImage: player.photo != null
                  ? MemoryImage(player.photo!)
                  : null,
              child: player.photo == null
                  ? const Icon(Icons.person, size: 36)
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      player.fullName,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (player.position != null || !player.active)
                      Text(
                        [
                          if (player.position != null) player.position!,
                          if (!player.active) l.inactive,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Switch(
                  value: player.active,
                  onChanged: (v) => repo.savePlayer(player.copyWith(active: v)),
                ),
                IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      l.confirmDeletePlayer(player.fullName),
                    );
                    if (ok) await repo.deletePlayer(player.id!);
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
