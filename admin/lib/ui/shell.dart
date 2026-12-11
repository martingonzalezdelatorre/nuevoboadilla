import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/app/widgets/side_layout.dart';
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:banquillo/core/responsive/breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart' show Club, Profile;
import '../data/providers.dart';
import 'common.dart' show ClubSelector;

typedef NavTab = (String, String, IconData, IconData);

const NavTab _home = (
  '/',
  'Dashboard',
  Icons.dashboard_outlined,
  Icons.dashboard,
);
const NavTab _teamsTab = (
  '/teams',
  'Equipos',
  Icons.groups_outlined,
  Icons.groups,
);
const NavTab _matchesTab = (
  '/matches',
  'Partidos',
  Icons.sports_soccer_outlined,
  Icons.sports_soccer,
);
const NavTab _statsTab = (
  '/stats',
  'Estadísticas',
  Icons.leaderboard_outlined,
  Icons.leaderboard,
);
const NavTab _reportsTab = (
  '/reports',
  'Informes',
  Icons.description_outlined,
  Icons.description,
);
const NavTab _manageTeamsTab = (
  '/manage-teams',
  'Gestión de equipos',
  Icons.edit_note_outlined,
  Icons.edit_note,
);
const NavTab _settingsTab = (
  '/settings',
  'Ajustes',
  Icons.settings_outlined,
  Icons.settings,
);

/// Menú de cada perfil: cada uno ve solo lo que puede usar. El entrenador no
/// gestiona ni exporta informes; el coordinador ve el club y gestiona sus
/// equipos y entrenadores, pero no sus cuentas; el administrador de club añade «Mi club» y el general, todos los
/// clubes. Sin perfil cargado se muestra el menú del coordinador.
List<NavTab> tabsFor(Profile? profile) {
  if (profile?.isAdmin ?? false) {
    return [
      _home,
      _teamsTab,
      _matchesTab,
      _statsTab,
      _reportsTab,
      _adminTab,
      _settingsTab,
    ];
  }
  if (profile?.isClubAdmin ?? false) {
    return [
      _home,
      _teamsTab,
      _matchesTab,
      _statsTab,
      _reportsTab,
      _clubTab,
      _settingsTab,
    ];
  }
  if (profile?.role == 'trainer') {
    return [_home, _teamsTab, _matchesTab, _statsTab, _settingsTab];
  }
  return [
    _home,
    _teamsTab,
    // El coordinador gestiona los equipos y sus entrenadores, no las cuentas.
    if (profile?.isCoordinator ?? false) _manageTeamsTab,
    _matchesTab,
    _statsTab,
    _reportsTab,
    _settingsTab,
  ];
}

const NavTab _adminTab = (
  '/admin',
  'Administración',
  Icons.admin_panel_settings_outlined,
  Icons.admin_panel_settings,
);

const NavTab _clubTab = (
  '/admin',
  'Mi club',
  Icons.manage_accounts_outlined,
  Icons.manage_accounts,
);

/// Frase corta bajo el título de cada entrada del menú.
const _subtitles = {
  '/': 'Resumen del club',
  '/teams': 'Plantillas y jugadores',
  '/manage-teams': 'Equipos y entrenadores',
  '/matches': 'Calendario y resultados',
  '/stats': 'Rendimiento de la temporada',
  '/reports': 'Exportar y compartir',
  '/admin': 'Usuarios y clubes',
  '/settings': 'Tu cuenta y preferencias',
};

int tabIndexFor(String location, [List<NavTab>? tabs]) {
  tabs ??= tabsFor(null);
  for (var i = 1; i < tabs.length; i++) {
    if (location.startsWith(tabs[i].$1)) return i;
  }
  return 0;
}

/// Píldora «ENTIDAD» de la barra superior: el administrador general elige el
/// club que ve; los demás ven el suyo.
class _EntityPill extends ConsumerWidget {
  const _EntityPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.bq;
    final active = ref.watch(activeClubProvider);
    final clubs = [
      for (final c in ref.watch(clubsProvider).value ?? const <Club>[])
        if (!c.pending) c,
    ];
    if (active != null && clubs.isNotEmpty) {
      final current = clubs.where((c) => c.id == active).firstOrNull;
      return PopupMenuButton<String>(
        tooltip: 'Cambiar de entidad',
        offset: const Offset(0, BarPill.height + 4),
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BqRadius.mdAll,
          side: BorderSide(color: t.outline),
        ),
        onSelected: (id) => ref.read(selectedClubProvider.notifier).select(id),
        itemBuilder: (_) => [
          for (final c in clubs)
            PopupMenuItem<String>(
              value: c.id,
              child: Text(
                c.name,
                style: TextStyle(
                  color: c.id == active ? t.brand : t.text,
                  fontWeight: c.id == active ? FontWeight.w700 : null,
                ),
              ),
            ),
        ],
        child: BarPill(
          child: EntityLabel(name: current?.name ?? '', chevron: true),
        ),
      );
    }
    final own = ref.watch(profileProvider).value?.clubName ?? '';
    if (own.isEmpty) return const SizedBox.shrink();
    return BarPill(child: EntityLabel(name: own));
  }
}

/// Marco del panel: barra lateral en pantallas anchas, menú inferior en estrechas.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final tabs = tabsFor(profile);
    // Una dirección que no es de su perfil (por ejemplo /admin de un
    // entrenador) lleva al inicio.
    if (profile != null &&
        !tabs.any((t) => location.startsWith(t.$1) && t.$1 != '/') &&
        location != '/' &&
        !location.startsWith('/admin/team')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/');
      });
    }
    final index = tabIndexFor(location, tabs);
    void go(int i) => context.go(tabs[i].$1);
    final size = MediaQuery.sizeOf(context);
    // Secciones del menú: Inicio suelto, «Competición» con lo que se consulta
    // y «Gestión» con lo que se administra; Ajustes va fijo al pie.
    const competition = {'/teams', '/matches', '/stats', '/reports'};
    const management = {'/manage-teams', '/admin'};
    int rank(NavTab t) => t.$1 == '/'
        ? 0
        : competition.contains(t.$1)
        ? 1
        : management.contains(t.$1)
        ? 2
        : 3;
    // [order] son las posiciones de [tabs] en el orden en que se ven.
    final order = [for (var i = 0; i < tabs.length; i++) i]
      ..sort((a, b) {
        final c = rank(tabs[a]).compareTo(rank(tabs[b]));
        return c != 0 ? c : a.compareTo(b);
      });
    final destinations = <SideDestination>[];
    int? lastRank;
    for (final i in order) {
      final t = tabs[i];
      final r = rank(t);
      destinations.add(
        SideDestination(
          label: t.$2,
          icon: t.$3,
          selected: t.$4,
          pinned: r == 3,
          section: r != lastRank && (r == 1 || r == 2)
              ? (r == 1 ? 'Competición' : 'Gestión')
              : null,
          subtitle: t.$2 == 'Mi club'
              ? 'Datos del club'
              : _subtitles[t.$1] ?? '',
        ),
      );
      lastRank = r;
    }
    final shown = order.indexOf(index);
    final menuSubtitle = profile?.roleLabel ?? 'Panel del club';
    final accountName = (profile?.fullName ?? '').isEmpty
        ? (profile?.clubName ?? '')
        : profile!.fullName;
    if (useSideMenu(size)) {
      return SideLayout(
        selectedIndex: shown,
        onSelected: (i) => go(order[i]),
        menuSubtitle: menuSubtitle,
        entity: const _EntityPill(),
        accountLabel: accountName,
        accountRole: menuSubtitle,
        onAccount: () => context.go('/settings'),
        onSignOut: () => ref.read(repositoryProvider).signOut(),
        destinations: destinations,
        child: child,
      );
    }
    // Móvil: el mismo menú, en un cajón que se abre con el botón de la barra.
    return Scaffold(
      appBar: AppBar(
        title: Text(tabs[index].$2),
        actions: const [ClubSelector()],
      ),
      drawer: SideDrawer(
        subtitle: menuSubtitle,
        selectedIndex: shown,
        destinations: destinations,
        onSelected: (i) => go(order[i]),
      ),
      body: child,
    );
  }
}
