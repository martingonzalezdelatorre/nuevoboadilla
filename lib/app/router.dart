import 'package:go_router/go_router.dart';

import '../features/match_live/presentation/live_match_page.dart';
import '../features/match_setup/presentation/match_setup_page.dart';
import '../features/match_setup/presentation/matches_page.dart';
import '../features/stats/presentation/season_stats_page.dart';
import '../features/summary/presentation/summary_page.dart';
import '../features/teams/presentation/roster_page.dart';
import '../features/teams/presentation/teams_page.dart';

int _id(GoRouterState s, String k) => int.parse(s.pathParameters[k]!);

/// Rutas de la app. Las siguientes fases añadirán /match/:id/live, etc.
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const TeamsPage(),
      routes: [
        GoRoute(
          path: 'teams/:teamId',
          builder: (_, s) => RosterPage(teamId: _id(s, 'teamId')),
          routes: [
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
                  builder: (_, s) => MatchSetupPage(teamId: _id(s, 'teamId')),
                ),
                GoRoute(
                  path: ':matchId',
                  builder: (_, s) => MatchSetupPage(
                    teamId: _id(s, 'teamId'),
                    matchId: _id(s, 'matchId'),
                  ),
                  routes: [
                    GoRoute(
                      path: 'summary',
                      builder: (_, s) => SummaryPage(
                        teamId: _id(s, 'teamId'),
                        matchId: _id(s, 'matchId'),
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
  ],
);
