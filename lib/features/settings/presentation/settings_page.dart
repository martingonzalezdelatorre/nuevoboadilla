import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/locale_provider.dart';
import '../../../app/theme/theme_mode_provider.dart';
import '../../../app/widgets/settings_layout.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/account_actions.dart';
import '../../club/presentation/club_crest.dart';
import '../../club/presentation/providers.dart';
import '../../sync/presentation/providers.dart';
import '../../sync/presentation/sync_card.dart';

/// Pestaña abierta; se recuerda al volver de editar el club.
class SettingsTab extends Notifier<int> {
  @override
  int build() => 0;

  void select(int tab) => state = tab;
}

final settingsTabProvider = NotifierProvider<SettingsTab, int>(SettingsTab.new);

/// Ajustes de la app.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tab = ref.watch(settingsTabProvider);
    return Scaffold(
      body: SettingsLayout(
        title: l.settings,
        subtitle: 'Gestiona tu cuenta, tu club y la app',
        tabs: ['Cuenta', l.club, l.appearance],
        selectedTab: tab,
        onTab: ref.read(settingsTabProvider.notifier).select,
        children: switch (tab) {
          0 => const [_Account(), SyncCard()],
          1 => const [_ClubCard()],
          _ => const [_Appearance()],
        },
      ),
    );
  }
}

/// Datos de la cuenta conectada; sin sesión no se muestra nada.
class _Account extends ConsumerWidget {
  const _Account();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final club = ref.watch(syncClubProvider).value;
    if (club == null) return const SizedBox.shrink();
    // Las sesiones abiertas antes de guardar estos datos no los tienen.
    final name = ref.watch(syncUserNameProvider).value ?? '';
    final email = ref.watch(syncEmailProvider).value ?? '';
    final role = ref.watch(syncRoleProvider).value ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountHeader(name: name.isEmpty ? 'Mi cuenta' : name, detail: email),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Datos de la cuenta',
          rows: [
            if (name.isNotEmpty)
              (icon: Icons.person_outline, label: 'Nombre', value: name),
            if (email.isNotEmpty)
              (icon: Icons.mail_outline, label: 'Correo', value: email),
            (
              icon: Icons.shield_outlined,
              label: AppLocalizations.of(context).club,
              value: club,
            ),
            if (role.isNotEmpty)
              (
                icon: Icons.badge_outlined,
                label: 'Perfil',
                value: _roleName(role),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const AccountActions(),
      ],
    );
  }
}

String _roleName(String role) => switch (role) {
  'admin' => 'Administrador general',
  'club_admin' => 'Administrador del club',
  'coordinator' => 'Coordinador',
  'trainer' => 'Entrenador',
  _ => role,
};

class _Appearance extends ConsumerWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tema',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l.themeLight),
                ),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l.themeSystem),
                ),
              ],
              selected: {ref.watch(themeModeProvider)},
              onSelectionChanged: (s) =>
                  ref.read(themeModeProvider.notifier).set(s.first),
            ),
            const SizedBox(height: 20),
            const Text(
              'Idioma / Language',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (locale, name) in appLanguages)
                  ChoiceChip(
                    label: Text(name),
                    selected: ref.watch(localeProvider) == locale,
                    onSelected: (_) =>
                        ref.read(localeProvider.notifier).set(locale),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Club: muestra su escudo y nombre y abre la vista para editarlos.
class _ClubCard extends ConsumerWidget {
  const _ClubCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final name = ref.watch(clubNameProvider).value ?? '';
    final crest = ref.watch(clubCrestProvider).value;
    return Card(
      child: ListTile(
        leading: ClubCrest(bytes: crest, size: 40),
        title: Text(l.club),
        subtitle: Text(name),
        trailing: const Icon(Icons.edit),
        onTap: () => context.go('/settings/club'),
      ),
    );
  }
}
