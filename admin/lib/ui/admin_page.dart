import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/providers.dart';
import 'club_summary_view.dart';
import 'common.dart';
import 'federation_teams_dialog.dart';

/// Usuarios y equipos de cada entrenador. El administrador general además
/// aprueba y crea clubes; el administrador de club solo ve el suyo.
class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final isAdmin = profile?.isAdmin ?? false;
    if (!isAdmin && !(profile?.isClubAdmin ?? false)) {
      return const PageBody(
        title: 'Administración',
        children: [EmptyNote('Solo para administradores.')],
      );
    }
    final clubId = isAdmin ? ref.watch(activeClubProvider) : profile!.clubId;
    final pending = [
      for (final c in ref.watch(clubsProvider).value ?? const <Club>[])
        if (c.pending) c,
    ];
    final users = <Widget>[
      if (clubId == null)
        const EmptyNote('Todavía no hay ningún club activo.')
      else
        whenData(ref.watch(usersProvider(clubId)), (users) {
          if (users.isEmpty) {
            return const EmptyNote('Este club todavía no tiene usuarios.');
          }
          return Column(
            children: [for (final u in users) _tile(context, ref, clubId, u)],
          );
        }),
    ];
    final tabs = isAdmin
        ? [
            _AdminTab('Solicitudes', Icons.inbox_outlined, [
              if (pending.isEmpty)
                const EmptyNote('No hay solicitudes pendientes.')
              else
                for (final c in pending) _request(context, ref, c),
            ], badge: pending.length),
            _AdminTab('Usuarios', Icons.people_outline, users),
            _AdminTab(
              'Categorías',
              Icons.category_outlined,
              _categories(context, ref),
            ),
          ]
        : [
            _AdminTab('Resumen', Icons.dashboard_outlined, const [
              ClubSummary(),
            ]),
            _AdminTab('Equipos', Icons.groups_outlined, _teams(context, ref)),
            _AdminTab('Usuarios', Icons.people_outline, users),
          ];
    return _TabbedPage(
      title: isAdmin ? 'Administración' : 'Mi club',
      subtitle: isAdmin
          ? 'Clubes, solicitudes, usuarios y categorías'
          : 'Resumen, equipos y usuarios de tu club',
      actions: [
        if (isAdmin)
          OutlinedButton.icon(
            onPressed: () => _newClub(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo club'),
          ),
        if (clubId != null)
          FilledButton.icon(
            onPressed: () => _editUser(context, ref, clubId, null),
            icon: const Icon(Icons.person_add),
            label: const Text('Nuevo usuario'),
          ),
        if (isAdmin)
          TextButton.icon(
            onPressed: () => ref.invalidate(clubsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Buscar solicitudes'),
          ),
      ],
      tabs: tabs,
    );
  }

  List<Widget> _teams(BuildContext context, WidgetRef ref) => [
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _editTeam(context, ref, null),
          icon: const Icon(Icons.group_add),
          label: const Text('Nuevo equipo'),
        ),
        OutlinedButton.icon(
          onPressed: () => showFederationTeamsImport(context),
          icon: const Icon(Icons.cloud_download_outlined),
          label: const Text('Importar de la federación'),
        ),
      ],
    ),
    whenData(ref.watch(teamsProvider), (teams) {
      if (teams.isEmpty) {
        return const EmptyNote('Este club todavía no tiene equipos.');
      }
      return Column(
        children: [
          for (final t in teams)
            ListCard(
              leading: const IconChip(Icons.groups, color: AppColors.blue),
              title: t.name,
              subtitle: t.categoryLabel,
              onTap: () => context.go('/admin/team/${t.id}'),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: 'Jugadores',
                    icon: const Icon(Icons.format_list_numbered),
                    onPressed: () => context.go('/admin/team/${t.id}'),
                  ),
                  IconButton(
                    tooltip: 'Editar equipo',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editTeam(context, ref, t),
                  ),
                ],
              ),
            ),
        ],
      );
    }),
  ];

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

  List<Widget> _categories(BuildContext context, WidgetRef ref) => [
    const SectionTitle('Categorías'),
    Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.tonalIcon(
        onPressed: () => _editCategory(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Nueva categoría'),
      ),
    ),
    whenData(ref.watch(categoriesProvider), (categories) {
      return Column(
        children: [
          for (final c in categories)
            ListCard(
              leading: const IconChip(
                Icons.category_outlined,
                color: AppColors.violet,
              ),
              title: c.name,
              subtitle: footballLabel(c.football),
              trailing: Wrap(
                children: [
                  IconButton(
                    tooltip: 'Editar categoría',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editCategory(context, ref, c),
                  ),
                  IconButton(
                    tooltip: 'Borrar categoría',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteCategory(context, ref, c),
                  ),
                ],
              ),
            ),
        ],
      );
    }),
  ];

  Future<void> _editCategory(
    BuildContext context,
    WidgetRef ref,
    Category? current,
  ) async {
    var name = current?.name ?? '';
    var football = current?.football ?? 7;
    final ok = await confirmDialog(
      context,
      current == null ? 'Nueva categoría' : 'Editar categoría',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: name,
            autofocus: true,
            maxLength: 100,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (v) => name = v,
          ),
          DropdownButtonFormField<int>(
            initialValue: football,
            decoration: const InputDecoration(labelText: 'Tipo de fútbol'),
            items: [
              for (final f in const [7, 11])
                DropdownMenuItem(value: f, child: Text(footballLabel(f))),
            ],
            onChanged: (v) => football = v ?? football,
          ),
        ],
      ),
      'Guardar',
    );
    if (!ok || name.trim().isEmpty || !context.mounted) return;
    await saveChanges(
      context,
      () => ref
          .read(repositoryProvider)
          .saveCategory(id: current?.id, name: name.trim(), football: football),
      conflict: 'Ya existe una categoría con ese nombre.',
    );
    ref.invalidate(categoriesProvider);
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final ok = await confirmDialog(
      context,
      'Borrar categoría',
      Text('¿Borrar «${category.name}»? Solo se puede si no tiene equipos.'),
      'Borrar',
    );
    if (!ok || !context.mounted) return;
    await saveChanges(
      context,
      () => ref.read(repositoryProvider).deleteCategory(category.id),
      conflict: 'No se puede borrar: hay equipos en esa categoría.',
    );
    ref.invalidate(categoriesProvider);
  }

  Widget _request(BuildContext context, WidgetRef ref, Club club) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(club.name, style: Theme.of(context).textTheme.titleMedium),
              SelectableText('${club.contactName} · ${club.contactEmail}'),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => _resolve(context, ref, club, approve: false),
                child: const Text('Rechazar'),
              ),
              FilledButton(
                onPressed: () => _resolve(context, ref, club, approve: true),
                child: const Text('Aprobar'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Future<void> _resolve(
    BuildContext context,
    WidgetRef ref,
    Club club, {
    required bool approve,
  }) async {
    final ok = await confirmDialog(
      context,
      approve ? 'Aprobar ${club.name}' : 'Rechazar ${club.name}',
      Text(
        approve
            ? '${club.contactEmail} podrá entrar y crear usuarios. No se envía '
                  'ningún correo: avísale tú.'
            : 'Se borran la solicitud y la cuenta de ${club.contactEmail}.',
      ),
      approve ? 'Aprobar' : 'Rechazar',
    );
    if (!ok || !context.mounted) return;
    await saveChanges(context, () async {
      final repo = ref.read(repositoryProvider);
      await (approve ? repo.approveClub(club.id) : repo.rejectClub(club.id));
      ref.invalidate(clubsProvider);
    });
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    String clubId,
    ClubUser user,
  ) {
    final teams = ref.watch(teamNamesProvider);
    // El administrador de club no toca a los administradores de club.
    final editable =
        (ref.watch(profileProvider).value?.isAdmin ?? false) ||
        user.role != 'club_admin';
    final assigned = [for (final id in user.teamIds) teams[id]?.name ?? '…'];
    final name = user.fullName.isEmpty ? user.email : user.fullName;
    return ListCard(
      leading: TeamAvatar(name, size: 42),
      title: name,
      subtitle: [
        user.email,
        roleName(user.role),
        if (user.role == 'trainer')
          assigned.isEmpty ? 'Sin equipos' : assigned.join(', '),
      ].join(' · '),
      trailing: !editable
          ? null
          : Wrap(
              children: [
                if (user.role == 'trainer')
                  IconButton(
                    tooltip: 'Asignar equipos',
                    icon: const Icon(Icons.groups),
                    onPressed: () => _assignTeams(context, ref, clubId, user),
                  ),
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editUser(context, ref, clubId, user),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteUser(context, ref, clubId, user),
                ),
              ],
            ),
    );
  }

  Future<void> _newClub(BuildContext context, WidgetRef ref) async {
    var name = '';
    final ok = await confirmDialog(
      context,
      'Nuevo club',
      TextField(
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nombre'),
        onChanged: (v) => name = v,
      ),
      'Crear',
    );
    if (!ok || name.trim().isEmpty || !context.mounted) return;
    await saveChanges(context, () async {
      await ref.read(repositoryProvider).createClub(name.trim());
      ref.invalidate(clubsProvider);
    });
  }

  Future<void> _editUser(
    BuildContext context,
    WidgetRef ref,
    String clubId,
    ClubUser? user,
  ) async {
    var email = user?.email ?? '';
    var name = user?.fullName ?? '';
    var role = user?.role ?? 'trainer';
    var password = '';
    // Solo el administrador general nombra administradores de club.
    final isAdmin = ref.read(profileProvider).value?.isAdmin ?? false;
    final ok = await confirmDialog(
      context,
      user == null ? 'Nuevo usuario' : 'Editar $email',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user == null)
            TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Correo'),
              onChanged: (v) => email = v,
            ),
          TextFormField(
            initialValue: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (v) => name = v,
          ),
          DropdownButtonFormField<String>(
            initialValue: role,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: [
              for (final r in [
                'trainer',
                'coordinator',
                if (isAdmin) 'club_admin',
              ])
                DropdownMenuItem(value: r, child: Text(roleName(r))),
            ],
            onChanged: (v) => role = v ?? role,
          ),
          TextField(
            obscureText: true,
            decoration: InputDecoration(
              labelText: user == null
                  ? 'Contraseña (mínimo 8 caracteres)'
                  : 'Nueva contraseña (vacía: no cambia)',
            ),
            onChanged: (v) => password = v,
          ),
        ],
      ),
      'Guardar',
    );
    if (!ok || !context.mounted) return;
    await saveChanges(context, () async {
      final repo = ref.read(repositoryProvider);
      if (user == null) {
        await repo.createUser(
          clubId: clubId,
          email: email.trim(),
          password: password,
          role: role,
          fullName: name.trim(),
        );
      } else {
        await repo.updateUser(
          user.id,
          role: role,
          fullName: name.trim(),
          password: password.isEmpty ? null : password,
        );
      }
      ref.invalidate(usersProvider(clubId));
    });
  }

  Future<void> _deleteUser(
    BuildContext context,
    WidgetRef ref,
    String clubId,
    ClubUser user,
  ) async {
    final ok = await confirmDialog(
      context,
      'Eliminar usuario',
      Text('${user.email} dejará de tener acceso.'),
      'Eliminar',
    );
    if (!ok || !context.mounted) return;
    await saveChanges(context, () async {
      await ref.read(repositoryProvider).deleteUser(user.id);
      ref.invalidate(usersProvider(clubId));
    });
  }

  Future<void> _assignTeams(
    BuildContext context,
    WidgetRef ref,
    String clubId,
    ClubUser user,
  ) async {
    final teams = ref.read(teamsProvider).value ?? const <Team>[];
    final selected = {...user.teamIds};
    final ok = await confirmDialog(
      context,
      'Equipos de ${user.email}',
      teams.isEmpty
          ? const Text('Este club todavía no tiene equipos.')
          : StatefulBuilder(
              builder: (_, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final t in teams)
                    CheckboxListTile(
                      title: Text(t.name),
                      subtitle: Text(t.categoryLabel),
                      value: selected.contains(t.id),
                      onChanged: (v) => setState(
                        () => v! ? selected.add(t.id) : selected.remove(t.id),
                      ),
                    ),
                ],
              ),
            ),
      'Guardar',
    );
    if (!ok || teams.isEmpty || !context.mounted) return;
    await saveChanges(context, () async {
      await ref.read(repositoryProvider).setUserTeams(user.id, [...selected]);
      ref.invalidate(usersProvider(clubId));
    });
  }
}

class _AdminTab {
  const _AdminTab(this.label, this.icon, this.children, {this.badge = 0});

  final String label;
  final IconData icon;
  final List<Widget> children;

  /// Número que se muestra junto al nombre (solicitudes pendientes).
  final int badge;
}

/// Cabecera de la página y, debajo, pestañas: en móvil se desplazan de lado y
/// en tablet o web caben todas. Cada pestaña muestra su contenido en la misma
/// página, sin alargarla hacia abajo con todas las secciones.
class _TabbedPage extends StatefulWidget {
  const _TabbedPage({
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.tabs,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final List<_AdminTab> tabs;

  @override
  State<_TabbedPage> createState() => _TabbedPageState();
}

class _TabbedPageState extends State<_TabbedPage>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: widget.tabs.length,
    vsync: this,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = _controller.index.clamp(0, widget.tabs.length - 1);
    return PageBody(
      title: widget.title,
      subtitle: widget.subtitle,
      actions: widget.actions,
      children: [
        TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Theme.of(context).dividerColor,
          tabs: [
            for (final t in widget.tabs)
              Tab(
                height: 56,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, size: 20),
                    const SizedBox(width: 8),
                    Text(t.label),
                    if (t.badge > 0) ...[
                      const SizedBox(width: 8),
                      Badge(label: Text('${t.badge}')),
                    ],
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...widget.tabs[index].children,
      ],
    );
  }
}
