import 'package:banquillo/app/widgets/settings_layout.dart';
import 'package:banquillo/features/auth/presentation/account_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_repository.dart';
import '../data/providers.dart';
import 'common.dart';

/// Datos de la cuenta, cambio de nombre y de contraseña, y cierre de sesión.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.status) {
            403 => 'La contraseña actual no es correcta.',
            400 =>
              'Revisa los datos: la contraseña nueva necesita 8 caracteres.',
            _ => 'El servidor ha fallado (${e.status}).',
          }),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo conectar con el servidor.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Scaffold(
      body: SettingsLayout(
        title: 'Ajustes',
        subtitle: 'Gestiona tu cuenta del panel',
        children: [
          whenData(profile, (p) {
            if (p == null) {
              return const EmptyNote(
                'No se encontró tu usuario. Pide al administrador que lo '
                'dé de alta.',
              );
            }
            final name = p.fullName.isEmpty ? 'Usuario' : p.fullName;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountHeader(name: name, detail: p.email),
                InfoCard(
                  title: 'Datos de la cuenta',
                  rows: [
                    (
                      icon: Icons.person_outline,
                      label: 'Nombre',
                      value: p.fullName.isEmpty ? '—' : p.fullName,
                    ),
                    if (p.email.isNotEmpty)
                      (
                        icon: Icons.mail_outline,
                        label: 'Correo',
                        value: p.email,
                      ),
                    (
                      icon: Icons.shield_outlined,
                      label: 'Club',
                      value: p.isAdmin ? 'Todos' : p.clubName,
                    ),
                    (
                      icon: Icons.badge_outlined,
                      label: 'Rol',
                      value: p.roleLabel,
                    ),
                  ],
                ),
              ],
            );
          }),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Editar nombre'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final repo = ref.read(repositoryProvider);
                    final name = await askName(
                      context,
                      profile.value?.fullName ?? '',
                    );
                    if (name == null || !context.mounted) return;
                    await _run(context, () async {
                      await repo.updateName(name);
                      ref.invalidate(profileProvider);
                    }, 'Nombre actualizado.');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Cambiar contraseña'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final repo = ref.read(repositoryProvider);
                    final r = await askPassword(context);
                    if (r == null || !context.mounted) return;
                    await _run(
                      context,
                      () => repo.changePassword(r.$1, r.$2),
                      'Contraseña cambiada.',
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Cerrar sesión'),
                  onTap: () => ref.read(repositoryProvider).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
