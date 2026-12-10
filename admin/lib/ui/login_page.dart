import 'package:banquillo/features/auth/presentation/login_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/admin_repository.dart';
import '../data/providers.dart';

/// Inicio de sesión con correo y contraseña contra la API.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  Future<String?> _signIn(WidgetRef ref, String email, String password) async {
    try {
      await ref.read(repositoryProvider).signIn(email, password);
      // El router redirige solo al detectar la sesión.
      return null;
    } on ApiException catch (e) {
      return switch (e.status) {
        401 => 'Correo o contraseña incorrectos.',
        403 => 'Tu club todavía está pendiente de aprobación.',
        429 => 'Demasiados intentos. Espera un minuto.',
        _ => 'El servidor ha fallado (${e.status}).',
      };
    } catch (_) {
      return 'No se pudo conectar con el servidor.';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => LoginView(
    description: 'Accede a tu club para gestionar tus equipos',
    onSubmit: (email, password) => _signIn(ref, email, password),
    onForgot: () => context.go('/olvido'),
    footer: [
      TextButton(
        onPressed: () => context.go('/registro'),
        child: const Text(
          '¿Tu club no está dado de alta? Regístralo',
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
