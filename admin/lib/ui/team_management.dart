import 'package:banquillo/app/design/bq_button.dart';
import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'common.dart';
import 'federation_teams_dialog.dart';
import 'team_page.dart' show teamRecordFor, teamRoute, whenTeamsData;

/// Ruta de la plantilla de un equipo (la misma para todos los perfiles).
String teamPlayersRoute(String teamId) => teamRoute(teamId, tab: 'plantilla');

/// Gestión de los equipos del club: alta, edición, importación de la
/// federación y entrenadores de cada uno. La usan el administrador de club
/// (en «Mi club») y el coordinador (en «Gestión de equipos»).
class TeamsManagement extends ConsumerWidget {
  const TeamsManagement({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    if (!(profile?.managesTeams ?? false)) {
      return const EmptyNote(
        'Solo para el administrador de club o coordinador.',
      );
    }
    final clubId = profile!.clubId;
    // Los entrenadores de cada equipo salen de las asignaciones de cada usuario.
    final trainers = [
      if (clubId != null)
        for (final u
            in ref.watch(usersProvider(clubId)).value ?? const <ClubUser>[])
          if (u.role == 'trainer') u,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            BqButton(
              label: 'Nuevo equipo',
              icon: Icons.group_add,
              onPressed: () => _editTeam(context, ref, null),
            ),
            BqButton(
              label: 'Importar de la federación',
              icon: Icons.cloud_download_outlined,
              kind: BqButtonKind.outline,
              onPressed: () => showFederationTeamsImport(context),
            ),
          ],
        ),
        const SizedBox(height: BqSpace.lg),
        whenTeamsData(ref.watch(teamsProvider), (teams) {
          final matches =
              ref.watch(matchesProvider).value ?? const <MatchInfo>[];
          final order = [
            for (final c
                in ref.watch(categoriesProvider).value ?? const <Category>[])
              c.name,
          ];
          return TeamsBrowser(
            categoryOrder: order,
            emptyMessage: 'Este club todavía no tiene equipos.',
            teams: [
              for (final t in teams)
                TeamItem(
                  name: t.name,
                  category: t.category,
                  division: t.division,
                  football: t.football,
                  detail: _trainersLabel(trainers, t.id),
                  record: teamRecordFor(matches, t.id),
                  onTap: () => context.go(teamRoute(t.id)),
                  menu: _TeamMenu(
                    team: t,
                    onTrainers: clubId == null
                        ? null
                        : () => _assignTrainers(
                            context,
                            ref,
                            clubId,
                            t,
                            trainers,
                          ),
                    onPlayers: () => context.go(teamPlayersRoute(t.id)),
                    onEdit: () => context.go(teamRoute(t.id)),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  static String _trainersLabel(List<ClubUser> trainers, String teamId) {
    final names = [
      for (final u in trainers)
        if (u.teamIds.contains(teamId))
          u.fullName.isEmpty ? u.email : u.fullName,
    ];
    return names.isEmpty
        ? 'Sin entrenador'
        : 'Entrenadores: ${names.join(', ')}';
  }

  /// Marca qué entrenadores llevan el equipo. La API asigna por entrenador, así
  /// que solo se actualizan los que cambian.
  Future<void> _assignTrainers(
    BuildContext context,
    WidgetRef ref,
    String clubId,
    Team team,
    List<ClubUser> trainers,
  ) async {
    final selected = {
      for (final u in trainers)
        if (u.teamIds.contains(team.id)) u.id,
    };
    final before = {...selected};
    final ok = await confirmDialog(
      context,
      'Entrenadores de ${team.name}',
      trainers.isEmpty
          ? const Text('Este club todavía no tiene entrenadores.')
          : StatefulBuilder(
              builder: (_, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final u in trainers)
                    CheckboxListTile(
                      title: Text(u.fullName.isEmpty ? u.email : u.fullName),
                      subtitle: Text(u.email),
                      value: selected.contains(u.id),
                      onChanged: (v) => setState(
                        () => v! ? selected.add(u.id) : selected.remove(u.id),
                      ),
                    ),
                ],
              ),
            ),
      'Guardar',
    );
    if (!ok || trainers.isEmpty || !context.mounted) return;
    await saveChanges(context, () async {
      final repo = ref.read(repositoryProvider);
      try {
        for (final u in trainers) {
          if (selected.contains(u.id) == before.contains(u.id)) continue;
          final ids = {...u.teamIds};
          selected.contains(u.id) ? ids.add(team.id) : ids.remove(team.id);
          await repo.setUserTeams(u.id, [...ids]);
        }
      } finally {
        ref.invalidate(usersProvider(clubId));
      }
    });
  }

  Future<void> _editTeam(
    BuildContext context,
    WidgetRef ref,
    Team? team,
  ) async {
    final List<Category> categories;
    try {
      categories = await ref.read(categoriesProvider.future);
    } catch (_) {
      ref.invalidate(categoriesProvider);
      if (context.mounted) {
        _notice(context, 'No se pudieron cargar las categorías.');
      }
      return;
    }
    if (!context.mounted) return;
    var name = team?.name ?? '';
    var division = team?.division ?? '';
    // Una categoría antigua fuera del catálogo obliga a elegir otra.
    var category = categories
        .where((c) => c.name == team?.category)
        .firstOrNull
        ?.name;
    final ok = await confirmDialog(
      context,
      team == null ? 'Nuevo equipo' : 'Editar equipo',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: name,
            autofocus: true,
            maxLength: 200,
            decoration: const InputDecoration(labelText: 'Nombre del equipo'),
            onChanged: (v) => name = v,
          ),
          DropdownButtonFormField<String>(
            initialValue: category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final c in categories)
                DropdownMenuItem(value: c.name, child: Text(c.label)),
            ],
            onChanged: (v) => category = v,
          ),
          TextFormField(
            initialValue: division,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'División',
              hintText: 'Preferente, Primera división autonómica…',
            ),
            onChanged: (v) => division = v,
          ),
        ],
      ),
      'Guardar',
    );
    if (!ok || !context.mounted) return;
    if (name.trim().isEmpty || category == null) {
      _notice(context, 'El equipo necesita nombre y categoría.');
      return;
    }
    await saveChanges(
      context,
      () => ref
          .read(repositoryProvider)
          .saveTeam(
            id: team?.id,
            name: name.trim(),
            category: category!,
            division: division.trim(),
          ),
    );
    // La lista se consulta sola; así aparece sin esperar.
    ref.invalidate(teamsProvider);
  }

  void _notice(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// Página del coordinador para gestionar los equipos de su club.
class ManageTeamsPage extends ConsumerWidget {
  const ManageTeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ok = ref.watch(profileProvider).value?.managesTeams ?? false;
    return PageBody(
      title: 'Gestión de equipos',
      subtitle: 'Equipos del club, sus entrenadores y sus plantillas',
      children: [
        if (ok)
          const TeamsManagement()
        else
          const EmptyNote('Solo para el administrador de club o coordinador.'),
      ],
    );
  }
}

enum _TeamMenuAction { edit, trainers, players }

/// Menú de 48 dp de cada equipo: editar, entrenadores y plantilla.
class _TeamMenu extends StatelessWidget {
  const _TeamMenu({
    required this.team,
    required this.onEdit,
    required this.onPlayers,
    this.onTrainers,
  });

  final Team team;
  final VoidCallback onEdit;
  final VoidCallback onPlayers;
  final VoidCallback? onTrainers;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    Widget line(IconData icon, String label) => Row(
      children: [
        Icon(icon, size: 22, color: t.text),
        const SizedBox(width: BqSpace.md),
        Text(
          label,
          style: TextStyle(
            color: t.text,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    return PopupMenuButton<_TeamMenuAction>(
      tooltip: 'Acciones de ${team.name}',
      icon: Icon(Icons.more_vert, color: t.textMuted),
      iconSize: 24,
      constraints: const BoxConstraints(minWidth: 220),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(BqTouch.min),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onSelected: (a) => switch (a) {
        _TeamMenuAction.edit => onEdit(),
        _TeamMenuAction.trainers => onTrainers?.call(),
        _TeamMenuAction.players => onPlayers(),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _TeamMenuAction.edit,
          height: BqTouch.min,
          child: line(Icons.edit_outlined, 'Editar equipo'),
        ),
        PopupMenuItem(
          value: _TeamMenuAction.trainers,
          height: BqTouch.min,
          enabled: onTrainers != null,
          child: line(Icons.sports, 'Entrenadores'),
        ),
        PopupMenuItem(
          value: _TeamMenuAction.players,
          height: BqTouch.min,
          child: line(Icons.format_list_numbered, 'Jugadores'),
        ),
      ],
    );
  }
}
