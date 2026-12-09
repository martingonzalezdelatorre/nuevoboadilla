import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../club/presentation/providers.dart';
import '../../sync/data/api_client.dart';
import '../../sync/presentation/providers.dart';
import '../../teams/presentation/providers.dart';
import 'login_view.dart';

/// Muestra el login al abrir la app por primera vez. La cuenta es opcional: se
/// puede seguir sin ella y conectarse después en Ajustes. Una vez pasado, no
/// vuelve a salir (que caduque la sesión nunca tapa un partido).
class LoginGate extends ConsumerWidget {
  const LoginGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Sin API (app solo local) no hay en qué iniciar sesión.
    if (!ref.watch(loginAvailableProvider)) return child;
    // Mientras se entra y se descargan los equipos, se queda el login.
    if (ref.watch(signingInProvider)) return const _AppLoginPage();

    final session = ref.watch(syncClubProvider);
    final done = ref.watch(loginDoneProvider);
    if (session.isLoading || done.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.value != null || done.value != null) return child;
    return const _AppLoginPage();
  }
}

class _AppLoginPage extends ConsumerWidget {
  const _AppLoginPage();

  Future<String?> _signIn(
    BuildContext context,
    WidgetRef ref,
    String email,
    String password,
  ) async {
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
    description: 'Accede con tu cuenta de entrenador para recibir tus equipos',
    onSubmit: (email, password) => _signIn(context, ref, email, password),
    footer: [
      TextButton(
        onPressed: ref.watch(signingInProvider)
            ? null
            : () => ref
                  .read(apiClientProvider)
                  .setSetting(ApiClient.kLoginDone, '1'),
        child: const Text('Continuar sin cuenta'),
      ),
      const Text(
        '¿No tienes cuenta? Contacta con tu club',
        textAlign: TextAlign.center,
      ),
    ],
  );
}
