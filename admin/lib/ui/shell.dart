import 'package:banquillo/app/widgets/side_layout.dart';
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:banquillo/core/responsive/breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart' show Profile;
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
const NavTab _settingsTab = (
  '/settings',
  'Ajustes',
  Icons.settings_outlined,
  Icons.settings,
);

/// Menú de cada perfil: cada uno ve solo lo que puede usar. El entrenador no
/// gestiona ni exporta informes; el coordinador ve el club pero no sus
/// cuentas; el administrador de club añade «Mi club» y el general, todos los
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
  return [_home, _teamsTab, _matchesTab, _statsTab, _reportsTab, _settingsTab];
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

int tabIndexFor(String location, [List<NavTab>? tabs]) {
  tabs ??= tabsFor(null);
  for (var i = 1; i < tabs.length; i++) {
    if (location.startsWith(tabs[i].$1)) return i;
  }
  return 0;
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
    if (useSideMenu(size)) {
      return SideLayout(
        selectedIndex: index,
        onSelected: go,
        accountLabel: (profile?.fullName ?? '').isEmpty
            ? (profile?.clubName ?? '')
            : profile!.fullName,
        onAccount: () => context.go('/settings'),
        topBarActions: const [ClubSelector()],
        footer: (extended) => SideMenuFooter(
          title: (profile?.clubName ?? '').isEmpty
              ? 'Banquillo'
              : profile!.clubName,
          subtitle: profile?.roleLabel ?? 'Panel del club',
          extended: extended,
        ),
        destinations: [
          for (final t in tabs)
            SideDestination(label: t.$2, icon: t.$3, selected: t.$4),
        ],
        child: child,
      );
    }
    return Scaffold(
      // El selector de club solo lo tiene el administrador general.
      appBar: ref.watch(activeClubProvider) == null
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              actions: const [ClubSelector()],
            ),
      body: child,
      bottomNavigationBar: NavigationBar(
        // Con cinco o seis entradas solo cabe el texto de la elegida.
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: Icon(t.$3),
              selectedIcon: Icon(t.$4),
              label: t.$2,
            ),
        ],
      ),
    );
  }
}
