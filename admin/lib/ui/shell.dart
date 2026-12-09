import 'package:banquillo/app/widgets/side_layout.dart';
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:banquillo/core/responsive/breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import 'common.dart' show ClubSelector;

const _tabs = [
  ('/', 'Dashboard', Icons.dashboard_outlined, Icons.dashboard),
  ('/teams', 'Equipos', Icons.groups_outlined, Icons.groups),
  ('/matches', 'Partidos', Icons.sports_soccer_outlined, Icons.sports_soccer),
  ('/stats', 'Estadísticas', Icons.leaderboard_outlined, Icons.leaderboard),
  ('/reports', 'Informes', Icons.description_outlined, Icons.description),
  ('/settings', 'Ajustes', Icons.settings_outlined, Icons.settings),
];

const _adminTab = (
  '/admin',
  'Administración',
  Icons.admin_panel_settings_outlined,
  Icons.admin_panel_settings,
);

const _clubTab = (
  '/admin',
  'Mi club',
  Icons.manage_accounts_outlined,
  Icons.manage_accounts,
);

int tabIndexFor(
  String location, [
  List<(String, String, IconData, IconData)> tabs = _tabs,
]) {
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
    final tabs = [
      ..._tabs,
      if (profile?.isAdmin ?? false) _adminTab,
      if (profile?.isClubAdmin ?? false) _clubTab,
    ];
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
