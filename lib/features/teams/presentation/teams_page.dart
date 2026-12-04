import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'providers.dart';

/// Lista de equipos con alta, edición y borrado.
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/')),
        title: Text(l.teams),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/teams/new'),
        icon: const Icon(Icons.add),
        label: Text(l.newTeam),
      ),
      body: teams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? Center(child: Text(l.noTeams))
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _TeamTile(team: list[i]),
                  ),
                ),
              ),
      ),
    );
  }
}

class _TeamTile extends ConsumerWidget {
  const _TeamTile({required this.team});
  final Team team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final count = ref.watch(playersProvider(team.id!)).value?.length ?? 0;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          team.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            if (team.category.isNotEmpty) team.category,
            l.playersCount(count),
          ].join(' · '),
        ),
        onTap: () => context.go('/teams/${team.id}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l.editTeam,
              icon: const Icon(Icons.edit),
              onPressed: () => context.go('/teams/${team.id}/edit'),
            ),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  l.confirmDeleteTeam(team.name),
                );
                if (ok) {
                  await ref.read(teamRepositoryProvider).deleteTeam(team.id!);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo de confirmación reutilizable.
Future<bool> confirmDialog(BuildContext context, String message) async {
  final l = AppLocalizations.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return r ?? false;
}
