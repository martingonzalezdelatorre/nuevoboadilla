import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import 'providers.dart';
import 'teams_layout.dart';

enum _TeamAction { edit, delete }

/// Lista de equipos con alta, edición y borrado.
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final teams = ref.watch(teamsProvider);
    final categories = ref.watch(categoriesProvider).value ?? defaultCategories;

    return Scaffold(
      // En móvil se llega desde Inicio; con menú lateral no hace falta volver.
      appBar: isWide(context)
          ? null
          : AppBar(leading: BackButton(onPressed: () => context.go('/'))),
      body: teams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: OutlinedButton(
            onPressed: () => ref.invalidate(teamsProvider),
            child: const Text('No se pudieron cargar. Reintentar'),
          ),
        ),
        data: (list) => TeamsLayout(
          emptyMessage: l.noTeams,
          action: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.greenStrong,
              foregroundColor: Colors.white,
              minimumSize: const Size(64, 48),
            ),
            onPressed: () => context.go('/teams/new'),
            icon: const Icon(Icons.add),
            label: Text(l.newTeam),
          ),
          teams: [
            for (final team in list)
              TeamItem(
                name: team.name,
                category: team.category,
                football: footballFor(team.category, categories),
                detail:
                    '${l.roster} '
                    '(${ref.watch(playersProvider(team.id!)).value?.length ?? 0})',
                onTap: () => context.go('/teams/${team.id}'),
                menu: _menu(context, ref, team),
              ),
          ],
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref, Team team) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<_TeamAction>(
      tooltip: 'Acciones de ${team.name}',
      onSelected: (action) async {
        if (action == _TeamAction.edit) {
          context.go('/teams/${team.id}/edit');
          return;
        }
        final repo = ref.read(teamRepositoryProvider);
        final ok = await confirmDialog(context, l.confirmDeleteTeam(team.name));
        if (ok) await repo.deleteTeam(team.id!);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _TeamAction.edit,
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l.editTeam),
          ),
        ),
        PopupMenuItem(
          value: _TeamAction.delete,
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l.delete),
          ),
        ),
      ],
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
