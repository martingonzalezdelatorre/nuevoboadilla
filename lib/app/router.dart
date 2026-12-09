import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_gate.dart';
import '../features/club/presentation/club_name_page.dart';
import '../features/club/presentation/club_page.dart';
import '../features/club/presentation/my_club_page.dart';
import 'main_shell.dart';
import 'widgets/panel_style.dart';
import '../features/home/presentation/home_page.dart';
import '../features/home/presentation/menu_pages.dart';
import '../features/import_shared/shared_content.dart';
import '../features/import_shared/shared_import_page.dart';
import '../features/match_live/presentation/live_match_page.dart';
import '../features/match_setup/presentation/match_setup_page.dart';
import '../features/match_setup/presentation/matches_page.dart';
import '../features/reports/presentation/reports_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/stats/presentation/player_page.dart';
import '../features/stats/presentation/season_stats_page.dart';
import '../features/summary/presentation/summary_page.dart';
import '../features/teams/presentation/roster_page.dart';
import '../features/teams/presentation/team_form_page.dart';
import '../features/teams/presentation/teams_page.dart';

int _id(GoRouterState s, String k) => int.parse(s.pathParameters[k]!);

/// Rutas de la app. Todas cuelgan de [ClubGate]: hasta que no se introduce el
/// nombre del club, solo se ve la pantalla que lo pide.
final appRouter = GoRouter(
  routes: [
    ShellRoute(
      builder: (_, state, child) => LoginGate(
        child: ClubGate(
          child: MainShell(location: state.uri.path, child: child),
        ),
      ),
      routes: _appRoutes,
    ),
  ],
);

final _appRoutes = <RouteBase>[
  // Destino de «Compartir» desde otras apps (lista de jugadores, calendario).
  GoRoute(
    path: '/shared',
    builder: (_, s) => SharedImportPage(content: s.extra! as SharedContent),
  ),
  GoRoute(
    path: '/',
    builder: (_, _) => const HomePage(),
    routes: [
      GoRoute(path: 'club', builder: (_, _) => const MyClubPage()),
      GoRoute(path: 'matches', builder: (_, _) => const AllMatchesPage()),
      GoRoute(path: 'match', builder: (_, _) => const CurrentMatchPage()),
      GoRoute(path: 'teams', builder: (_, _) => const TeamsPage()),
      GoRoute(path: 'stats', builder: (_, _) => const StatsMenuPage()),
      GoRoute(path: 'reports', builder: (_, _) => const ReportsPage()),
      GoRoute(
        path: 'settings',
        builder: (_, _) => const SettingsPage(),
        routes: [GoRoute(path: 'club', builder: (_, _) => const ClubPage())],
      ),
      // 'teams/new' debe ir antes que 'teams/:teamId'.
      GoRoute(
        path: 'teams/new',
        builder: (_, _) => const PanelStyle(child: TeamFormPage()),
      ),
      GoRoute(
        path: 'teams/:teamId',
        builder: (_, s) =>
            PanelStyle(child: RosterPage(teamId: _id(s, 'teamId'))),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) =>
                PanelStyle(child: TeamFormPage(teamId: _id(s, 'teamId'))),
          ),
          GoRoute(
            path: 'players/:playerId',
            builder: (_, s) => PanelStyle(
              child: PlayerPage(
                teamId: _id(s, 'teamId'),
                playerId: _id(s, 'playerId'),
              ),
            ),
          ),
          GoRoute(
            path: 'stats',
            builder: (_, s) => SeasonStatsPage(teamId: _id(s, 'teamId')),
          ),
          GoRoute(
            path: 'matches',
            builder: (_, s) => MatchesPage(teamId: _id(s, 'teamId')),
            routes: [
              // 'new' debe ir antes que ':matchId'.
              GoRoute(
                path: 'new',
                builder: (_, s) =>
                    PanelStyle(child: MatchSetupPage(teamId: _id(s, 'teamId'))),
              ),
              GoRoute(
                path: ':matchId',
                builder: (_, s) => PanelStyle(
                  child: MatchSetupPage(
                    teamId: _id(s, 'teamId'),
                    matchId: _id(s, 'matchId'),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'summary',
                    builder: (_, s) => PanelStyle(
                      child: SummaryPage(
                        teamId: _id(s, 'teamId'),
                        matchId: _id(s, 'matchId'),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'live',
                    builder: (_, s) => LiveMatchPage(
                      teamId: _id(s, 'teamId'),
                      matchId: _id(s, 'matchId'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
