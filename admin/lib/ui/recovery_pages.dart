import 'package:banquillo/features/auth/presentation/auth_forms.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/admin_repository.dart';
import '../data/providers.dart';

/// Pedir el correo para recuperar la contraseña.
class ForgotPage extends ConsumerWidget {
  const ForgotPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ForgotPasswordView(
    onBack: () => context.go('/login'),
    onSubmit: (email) async {
      try {
        await ref.read(repositoryProvider).forgotPassword(email);
        return null;
      } on ApiException catch (e) {
        return e.status == 429
            ? 'Demasiados intentos. Prueba más tarde.'
            : 'El servidor ha fallado (${e.status}).';
      } catch (_) {
        return 'No se pudo conectar con el servidor.';
      }
    },
  );
}

/// Elegir la contraseña nueva con el enlace del correo.
class ResetPage extends ConsumerWidget {
  const ResetPage({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ResetPasswordView(
    onDone: () => context.go('/login'),
    onSubmit: (password) async {
      if (token.isEmpty) return 'El enlace no es válido. Pide otro.';
      try {
        await ref.read(repositoryProvider).resetPassword(token, password);
        return null;
      } on ApiException catch (e) {
        return e.status == 400
            ? 'El enlace ha caducado o ya se usó. Pide otro.'
            : 'El servidor ha fallado (${e.status}).';
      } catch (_) {
        return 'No se pudo conectar con el servidor.';
      }
    },
  );
}
