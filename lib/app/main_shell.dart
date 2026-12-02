import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';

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

/// Marco de la app con el menú inferior (Inicio, Partido, Estadísticas y
/// Ajustes), siempre visible.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.location, required this.child});

  /// Ruta actual, sin parámetros de consulta.
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        // Más baja que la de serie (80) para no quitar sitio al partido en
        // directo en móviles pequeños.
        height: 64,
        selectedIndex: tabIndexFor(location),
        // También se puede pulsar la pestaña activa para volver a su raíz.
        onDestinationSelected: (i) => context.go(mainTabPaths[i]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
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
    );
  }
}
