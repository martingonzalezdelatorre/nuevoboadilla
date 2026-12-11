import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import 'providers.dart';
import 'teams_layout.dart';
import 'teams_visuals.dart';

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
      // Acción frecuente abajo, al alcance del pulgar.
      floatingActionButton: (teams.value ?? const []).isEmpty
          ? null
          : FloatingAction(
              label: l.newTeam,
              icon: Icons.add,
              onPressed: () => context.go('/teams/new'),
            ),
      body: teams.when(
        loading: () => const PageFrame(
          title: 'Equipos',
          subtitle: 'Gestiona los equipos de tu club',
          children: [SkeletonList(count: 4)],
        ),
        error: (_, _) => Center(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(BqTouch.min, BqTouch.comfy),
            ),
            onPressed: () => ref.invalidate(teamsProvider),
            child: const Text('No se pudieron cargar. Reintentar'),
          ),
        ),
        data: (list) => TeamsLayout(
          emptyMessage: l.noTeams,
          emptyHint: l.teamsEmptyHint,
          emptyAction: BqButton(
            label: l.newTeam,
            icon: Icons.add,
            onPressed: () => context.go('/teams/new'),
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
      style: IconButton.styleFrom(
        minimumSize: const Size.square(BqTouch.min),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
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
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(c).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return r ?? false;
}
