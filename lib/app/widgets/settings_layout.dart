import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'underline_tabs.dart';

/// Piezas de la pantalla de Ajustes, comunes a la app y al panel.

/// Título, explicación y pestañas opcionales sobre una columna centrada.
class SettingsLayout extends StatelessWidget {
  const SettingsLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.tabs = const [],
    this.selectedTab = 0,
    this.onTab,
  });

  final String title;
  final String subtitle;
  final List<String> tabs;
  final int selectedTab;
  final ValueChanged<int>? onTab;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = FilledButton.styleFrom(
      backgroundColor: AppColors.greenStrong,
      foregroundColor: Colors.white,
    );
    // Botones en verde de marca; el resto del tema se mantiene.
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: green.merge(theme.filledButtonTheme.style),
        ),
      ),
      child: _body(theme),
    );
  }

  Widget _body(ThemeData theme) {
    return ColoredBox(
      color: theme.brightness == Brightness.light
          ? AppColors.mist
          : theme.scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (tabs.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      UnderlineTabs(
                        labels: tabs,
                        selected: selectedTab,
                        onTab: onTab,
                      ),
                    ],
                    const SizedBox(height: 12),
                    ...children,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta con las iniciales, el nombre y un dato secundario de la cuenta.
class AccountHeader extends StatelessWidget {
  const AccountHeader({super.key, required this.name, this.detail = ''});
  final String name;
  final String detail;

  static String initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.night,
            foregroundColor: Colors.white,
            child: Text(
              initials(name),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

typedef InfoRow = ({IconData icon, String label, String value});

/// Tarjeta «Datos de la cuenta»: una línea por dato.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.rows});
  final String title;
  final List<InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(rows[i].icon, size: 20, color: AppColors.green),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 80,
                      child: Text(
                        rows[i].label,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rows[i].value,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
