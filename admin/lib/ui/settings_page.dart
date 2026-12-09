import 'package:banquillo/app/widgets/settings_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'common.dart';

/// Datos de la cuenta y cierre de sesión.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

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
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => ref.read(repositoryProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ),
        ],
      ),
    );
  }
}
