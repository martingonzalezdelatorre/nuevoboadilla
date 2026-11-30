import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import '../../../app/theme/theme_mode_provider.dart';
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
        title: Text(l.teams),
        actions: [
          // Alterna tema oscuro (banda) / claro.
          IconButton(
            tooltip: l.toggleTheme,
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editTeam(context, ref, null),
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
        title: Text(team.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        subtitle: Text([
          if (team.category.isNotEmpty) team.category,
          l.playersCount(count),
        ].join(' · ')),
        onTap: () => context.go('/teams/${team.id}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            tooltip: l.editTeam,
            icon: const Icon(Icons.edit),
            onPressed: () => _editTeam(context, ref, team),
          ),
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok =
                  await confirmDialog(context, l.confirmDeleteTeam(team.name));
              if (ok) {
                await ref.read(teamRepositoryProvider).deleteTeam(team.id!);
              }
            },
          ),
        ]),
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
            onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(c, true), child: Text(l.delete)),
      ],
    ),
  );
  return r ?? false;
}

Future<void> _editTeam(BuildContext context, WidgetRef ref, Team? team) async {
  final l = AppLocalizations.of(context);
  final name = TextEditingController(text: team?.name);
  final cat = TextEditingController(text: team?.category);
  final key = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(team == null ? l.newTeam : l.editTeam),
      content: Form(
        key: key,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: name,
            autofocus: true,
            decoration: InputDecoration(labelText: l.teamName),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l.required : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: cat,
            decoration: InputDecoration(labelText: l.teamCategory),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) Navigator.pop(c, true);
          },
          child: Text(l.save),
        ),
      ],
    ),
  );
  if (ok == true) {
    await ref.read(teamRepositoryProvider).saveTeam(
        Team(id: team?.id, name: name.text.trim(), category: cat.text.trim()));
  }
}
