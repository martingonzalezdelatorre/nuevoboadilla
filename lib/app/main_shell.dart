import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/responsive/breakpoints.dart';
import '../l10n/app_localizations.dart';
import '../features/club/presentation/providers.dart';
import '../features/sync/presentation/providers.dart'
    show syncRoleProvider, syncUserNameProvider;
import 'widgets/side_layout.dart';
import 'widgets/side_menu.dart';

/// Pestañas del menú inferior, en orden. Cada una apunta a una ruta raíz.
const mainTabPaths = ['/', '/match', '/stats', '/settings'];

/// Pestaña que corresponde a una ruta: las pantallas que no son una pestaña
/// marcan la más cercana (partidos → Partido, estadísticas → Estadísticas) y
/// el resto (equipos, plantillas, jugadores...) → Inicio.
int tabIndexFor(String location) {
  final path = location.length > 1 && location.endsWith('/')
      ? location.substring(0, location.length - 1)
      : location;
  final segments = path.split('/').where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return 0;
  if (segments.first == 'settings') return 3;
  if (segments.first == 'stats' || segments.last == 'stats') return 2;
  if (segments.first == 'match' ||
      segments.first == 'matches' ||
      (segments.first == 'teams' && segments.contains('matches'))) {
    return 1;
  }
  return 0;
}

/// Entradas del menú lateral (tablet y escritorio), en orden.
const sideMenuPaths = [
  '/',
  '/club',
  '/teams',
  '/matches',
  '/match',
  '/stats',
  '/reports',
  '/settings',
];

/// Entrada del menú lateral que corresponde a una ruta.
int sideIndexFor(String location) {
  final segments = location.split('/').where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return 0;
  if (segments.first == 'club') return 1;
  if (location.startsWith('/settings/club')) return 1;
  if (segments.first == 'reports') return 6;
  if (segments.first == 'settings') return 7;
  if (segments.first == 'stats' || segments.last == 'stats') return 5;
  if (segments.last == 'live' || segments.first == 'match') return 4;
  if (segments.contains('matches')) return 3;
  if (segments.first == 'teams') return 2;
  return 0;
}

/// Marco de la app: menú lateral en tablet y escritorio, y en móvil un menú
/// inferior (Inicio, Partido, Estadísticas y Ajustes) más una pestaña «Menú»
/// que abre el menú completo en un cajón.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.location, required this.child});

  /// Ruta actual, sin parámetros de consulta.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final club = ref.watch(clubNameProvider).value ?? '';
    // Cada entrada lleva su posición en [sideMenuPaths]; el orden de la lista
    // es el que se ve en el menú (agrupado en secciones).
    final entries = <(int, SideDestination)>[
      (
        0,
        SideDestination(
          label: l.navHome,
          subtitle: 'Resumen y accesos',
          icon: Icons.home_outlined,
          selected: Icons.home_rounded,
        ),
      ),
      (
        2,
        SideDestination(
          section: 'Competición',
          label: l.teams,
          subtitle: 'Plantillas y jugadores',
          icon: Icons.groups_outlined,
          selected: Icons.groups,
        ),
      ),
      (
        3,
        SideDestination(
          label: l.matches,
          subtitle: 'Calendario y resultados',
          icon: Icons.calendar_month_outlined,
          selected: Icons.calendar_month,
        ),
      ),
      (
        4,
        SideDestination(
          label: l.matchSingle,
          subtitle: 'Partido en directo',
          icon: Icons.sports_soccer_outlined,
          selected: Icons.sports_soccer,
        ),
      ),
      (
        5,
        SideDestination(
          label: l.statsTitle,
          subtitle: 'Rendimiento de la temporada',
          icon: Icons.leaderboard_outlined,
          selected: Icons.leaderboard,
        ),
      ),
      (
        6,
        const SideDestination(
          label: 'Informes',
          subtitle: 'Exportar y compartir',
          icon: Icons.description_outlined,
          selected: Icons.description,
        ),
      ),
      (
        1,
        const SideDestination(
          section: 'Gestión',
          label: 'Mi club',
          subtitle: 'Datos del club',
          icon: Icons.shield_outlined,
          selected: Icons.shield,
        ),
      ),
      (
        7,
        SideDestination(
          pinned: true,
          label: l.settings,
          subtitle: 'Tu cuenta y preferencias',
          icon: Icons.settings_outlined,
          selected: Icons.settings,
        ),
      ),
    ];
    final destinations = [for (final e in entries) e.$2];
    final selected = entries.indexWhere((e) => e.$1 == sideIndexFor(location));
    void select(int i) => context.go(sideMenuPaths[entries[i].$1]);

    final role = switch (ref.watch(syncRoleProvider).value) {
      'admin' => 'Administrador',
      'club_admin' => 'Administrador de club',
      'coordinator' => 'Coordinador',
      'trainer' => 'Entrenador',
      _ => club.isEmpty ? 'Mi club' : club,
    };
    final user = ref.watch(syncUserNameProvider).value ?? '';
    final account = user.isNotEmpty ? user : club;
    if (useSideMenu(media.size)) {
      return SideLayout(
        selectedIndex: selected,
        onSelected: select,
        menuSubtitle: role,
        entity: club.isEmpty
            ? null
            : BarPill(
                onTap: () => context.go('/club'),
                child: EntityLabel(name: club, caption: 'CLUB'),
              ),
        accountLabel: account,
        accountRole: role,
        onAccount: () => context.go('/settings'),
        // El partido en directo necesita todo el alto de la pantalla.
        showTopBar: !location.endsWith('/live'),
        destinations: destinations,
        child: child,
      );
    }
    return Scaffold(
      // Sin gesto de arrastre: en el campo y el banquillo estorbaría.
      drawerEnableOpenDragGesture: false,
      drawer: SideDrawer(
        subtitle: role,
        selectedIndex: selected,
        destinations: destinations,
        onSelected: select,
      ),
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Builder(
          builder: (barContext) => NavigationBar(
            // También se puede pulsar la pestaña activa para volver a su raíz.
            selectedIndex: tabIndexFor(location),
            onDestinationSelected: (i) {
              if (i == mainTabPaths.length) {
                Scaffold.of(barContext).openDrawer();
              } else {
                context.go(mainTabPaths[i]);
              }
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.sports_soccer_outlined),
                selectedIcon: const Icon(Icons.sports_soccer),
                label: l.matchSingle,
              ),
              NavigationDestination(
                icon: const Icon(Icons.leaderboard_outlined),
                selectedIcon: const Icon(Icons.leaderboard),
                label: l.statsTitle,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: l.settings,
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu),
                label: 'Menú',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
