import 'package:banquillo/app/theme/app_colors.dart';
import 'package:banquillo/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/providers.dart';
import 'ui/admin_page.dart';
import 'ui/dashboard_page.dart';
import 'ui/recovery_pages.dart';
import 'ui/login_page.dart';
import 'ui/matches_page.dart';
import 'ui/team_page.dart';
import 'ui/register_page.dart';
import 'ui/reports_page.dart';
import 'ui/settings_page.dart';
import 'ui/shell.dart';
import 'ui/stats_page.dart';
import 'ui/team_management.dart';
import 'ui/teams_page.dart';

/// Tema del panel: el de la app, con el verde de marca como color principal.
ThemeData adminTheme() {
  final base = AppTheme.light;
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.greenStrong,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD7F0E1),
      onPrimaryContainer: const Color(0xFF0B3D2A),
    ),
  );
}

/// Aviso cuando se arranca sin la dirección de la API.
class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: adminTheme(),
    home: const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SelectableText(
            'Falta la dirección de la API.\n\n'
            'Ejecuta con:\n'
            'flutter run -d chrome --dart-define=API_URL=https://tu-api',
          ),
        ),
      ),
    ),
  );
}

class AdminApp extends ConsumerStatefulWidget {
  const AdminApp({super.key});

  @override
  ConsumerState<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends ConsumerState<AdminApp> {
  final _refresh = ValueNotifier<int>(0);
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(
      refresh: _refresh,
      signedIn: () => ref.read(signedInProvider).value ?? false,
    );
  }

  @override
  void dispose() {
    _refresh.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cada cambio de sesión vuelve a evaluar la redirección.
    ref.listen(signedInProvider, (_, _) => _refresh.value++);
    return MaterialApp.router(
      title: 'Banquillo · Administración',
      debugShowCheckedModeBanner: false,
      theme: adminTheme(),
      routerConfig: _router,
    );
  }
}

GoRouter buildRouter({
  required Listenable refresh,
  required bool Function() signedIn,
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      // Las únicas pantallas sin sesión.
      final public = const [
        '/login',
        '/registro',
        '/olvido',
        '/restablecer',
      ].contains(state.matchedLocation);
      final ok = signedIn();
      if (!ok && !public) return '/login';
      // El enlace del correo se puede abrir con otra sesión iniciada.
      if (ok && public && state.matchedLocation != '/restablecer') return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/registro', builder: (_, _) => const RegisterPage()),
      GoRoute(path: '/olvido', builder: (_, _) => const ForgotPage()),
      GoRoute(
        path: '/restablecer',
        builder: (_, state) =>
            ResetPage(token: state.uri.queryParameters['token'] ?? ''),
      ),
      ShellRoute(
        builder: (_, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
          GoRoute(path: '/teams', builder: (_, _) => const TeamsPage()),
          GoRoute(
            path: '/manage-teams',
            builder: (_, _) => const ManageTeamsPage(),
          ),
          GoRoute(path: '/matches', builder: (_, _) => const MatchesPage()),
          GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
          GoRoute(path: '/reports', builder: (_, _) => const ReportsPage()),
          GoRoute(path: '/admin', builder: (_, _) => const AdminPage()),
          GoRoute(
            path: '/teams/:id',
            builder: (_, state) => TeamPage(
              teamId: state.pathParameters['id']!,
              initialTab: state.uri.queryParameters['tab'],
            ),
          ),
          // Enlace antiguo a la plantilla.
          GoRoute(
            path: '/admin/team/:id',
            redirect: (_, state) =>
                '/teams/${state.pathParameters['id']}?tab=plantilla',
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ],
      ),
    ],
  );
}
