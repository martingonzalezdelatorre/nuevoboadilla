import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/theme_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/club_crest.dart';
import '../../club/presentation/providers.dart';
import '../../cloud/presentation/cloud_card.dart';

/// Ajustes de la app.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l.settings),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const _ClubCard(),
              const CloudCard(),
              const SizedBox(height: 4),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appearance,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(l.themeLight),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(l.themeDark),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(l.themeSystem),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (s) =>
                            ref.read(themeModeProvider.notifier).set(s.first),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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