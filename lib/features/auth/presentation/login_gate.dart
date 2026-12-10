import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../club/presentation/providers.dart';
import '../../sync/data/api_client.dart';
import '../../sync/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import 'auth_forms.dart';
import 'login_view.dart';
import 'register_view.dart';

/// Lo primero que pide la app es iniciar sesión: de la cuenta salen el club, los
/// equipos y los jugadores. Que caduque el token no vuelve a pedirlo (nunca tapa
/// un partido); solo cerrar la sesión en Ajustes lo hace. El nombre del club se
/// escribe al registrar el club, no al abrir la app.
class LoginGate extends ConsumerWidget {
  const LoginGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(loginAvailableProvider)) return child;
    // Mientras se entra y se descargan los equipos, se queda el login.
    if (ref.watch(signingInProvider)) return const _AppLoginPage();

    final session = ref.watch(syncClubProvider);
    if (session.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.value != null) return child;
    return const _AppLoginPage();
  }
}

const _noServer =
    'Esta versión se instaló sin la dirección del servidor (API_URL).';

class _AppLoginPage extends ConsumerWidget {
  const _AppLoginPage();

  Future<String?> _signIn(
    BuildContext context,
    WidgetRef ref,
    String email,
    String password,
  ) async {
    if (!ApiClient.configured) return _noServer;
    final api = ref.read(apiClientProvider);
    final sync = ref.read(syncServiceProvider);
    final teams = ref.read(teamRepositoryProvider);
    final club = ref.read(clubRepositoryProvider);
    final busy = ref.read(signingInProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    busy.set(true);
    try {
      await api.signIn(email, password);
      // El club de la cuenta evita tener que escribir el nombre a continuación.
      final name = await api.getSetting(ApiClient.kClubName);
      if (name != null &&
          name.isNotEmpty &&
          await club.watchClubName().first == null) {
        await club.setClubName(name);
      }
    } on SyncException catch (e) {
      busy.set(false);
      return e.message;
    } catch (_) {
      busy.set(false);
      return 'No se pudo conectar con el servidor.';
    }
    try {
      await sync.pullTeams(teams);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Sesión iniciada, pero no se pudieron descargar tus equipos. '
            'Ve a Ajustes y pulsa «Sincronizar ahora».',
          ),
        ),
      );
    }
    busy.set(false);
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => LoginView(
    description:
        'Inicia sesión con tu cuenta para cargar tu club, tus equipos y tus jugadores',
    onSubmit: (email, password) => _signIn(context, ref, email, password),
    onForgot: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ForgotPasswordView(
          onBack: () => Navigator.of(context).pop(),
          onSubmit: (email) async {
            if (!ApiClient.configured) return _noServer;
            try {
              await ref.read(apiClientProvider).forgotPassword(email);
              return null;
            } on SyncException catch (e) {
              return e.message;
            } catch (_) {
              return 'No se pudo conectar con el servidor.';
            }
          },
        ),
      ),
    ),
    footer: [
      TextButton(
        onPressed: ref.watch(signingInProvider)
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => RegisterView(
                    onBack: () => Navigator.of(context).pop(),
                    onSubmit: (d) async {
                      if (!ApiClient.configured) return _noServer;
                      try {
                        await ref
                            .read(apiClientProvider)
                            .registerClub(
                              club: d.club,
                              name: d.name,
                              email: d.email,
                              password: d.password,
                            );
                        return null;
                      } on SyncException catch (e) {
                        return e.message;
                      } catch (_) {
                        return 'No se pudo conectar con el servidor.';
                      }
                    },
                  ),
                ),
              ),
        child: const Text('¿Tu club no está dado de alta? Regístralo'),
      ),
    ],
  );
}
