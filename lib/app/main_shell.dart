import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/responsive/breakpoints.dart';
import '../l10n/app_localizations.dart';
import '../features/club/presentation/providers.dart';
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

/// Marco de la app: menú lateral en tablet y escritorio, y menú inferior
/// (Inicio, Partido, Estadísticas y Ajustes) en móvil.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.location, required this.child});

  /// Ruta actual, sin parámetros de consulta.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    if (useSideMenu(media.size)) {
      return Consumer(
        builder: (context, ref, _) {
          final club = ref.watch(clubNameProvider).value ?? '';
          return SideLayout(
            selectedIndex: sideIndexFor(location),
            onSelected: (i) => context.go(sideMenuPaths[i]),
            accountLabel: club,
            onAccount: () => context.go('/settings'),
            // El partido en directo necesita todo el alto de la pantalla.
            showTopBar: !location.endsWith('/live'),
            footer: (extended) => SideMenuFooter(
              title: club.isEmpty ? 'Mi club' : club,
              subtitle: 'Ver mi club',
              extended: extended,
              onTap: () => context.go('/club'),
            ),
            destinations: [
              SideDestination(
                label: l.navHome,
                icon: Icons.home_outlined,
                selected: Icons.home_rounded,
              ),
              const SideDestination(
                label: 'Mi club',
                icon: Icons.shield_outlined,
                selected: Icons.shield,
              ),
              SideDestination(
                label: l.teams,
                icon: Icons.groups_outlined,
                selected: Icons.groups,
              ),
              SideDestination(
                label: l.matches,
                icon: Icons.calendar_month_outlined,
                selected: Icons.calendar_month,
              ),
              SideDestination(
                label: l.matchSingle,
                icon: Icons.sports_soccer_outlined,
                selected: Icons.sports_soccer,
              ),
              SideDestination(
                label: l.statsTitle,
                icon: Icons.leaderboard_outlined,
                selected: Icons.leaderboard,
              ),
              const SideDestination(
                label: 'Informes',
                icon: Icons.description_outlined,
                selected: Icons.description,
              ),
              SideDestination(
                label: l.settings,
                icon: Icons.settings_outlined,
                selected: Icons.settings,
              ),
            ],
            child: child,
          );
        },
      );
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          // También se puede pulsar la pestaña activa para volver a su raíz.
          selectedIndex: tabIndexFor(location),
          onDestinationSelected: (i) => context.go(mainTabPaths[i]),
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
          ],
        ),
      ),
    );
  }
}
