import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Un equipo en la rejilla de «Equipos».
class TeamItem {
  const TeamItem({
    required this.name,
    required this.category,
    required this.detail,
    this.football,
    this.live = false,
    this.onTap,
    this.menu,
  });

  final String name;
  final String category;

  /// Línea inferior: plantilla en la app, situación en el panel.
  final String detail;

  /// 7 u 11; `null` si la categoría no lo dice.
  final int? football;
  final bool live;
  final VoidCallback? onTap;

  /// Botón de acciones (editar, borrar).
  final Widget? menu;
}

/// Pantalla de equipos, igual en la app y en el panel: título, filtro por tipo
/// de fútbol y rejilla de tarjetas.
class TeamsLayout extends StatefulWidget {
  const TeamsLayout({
    super.key,
    required this.teams,
    required this.emptyMessage,
    this.action,
  });

  final List<TeamItem> teams;
  final String emptyMessage;

  /// Botón junto al título.
  final Widget? action;

  @override
  State<TeamsLayout> createState() => _TeamsLayoutState();
}

class _TeamsLayoutState extends State<TeamsLayout> {
  int? _football; // null = todos

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final types = {for (final t in widget.teams) ?t.football}.toList()
      ..sort((a, b) => b.compareTo(a));
    // El filtro elegido puede desaparecer al borrar o cambiar equipos.
    final filter = types.contains(_football) ? _football : null;
    final shown = [
      for (final t in widget.teams)
        if (filter == null || t.football == filter) t,
    ];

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
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Equipos',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Gestiona los equipos de tu club',
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        ?widget.action,
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (types.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _filterChip('Todos', null, filter),
                          for (final f in types)
                            _filterChip('Fútbol $f', f, filter),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Text(
                          widget.emptyMessage,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, box) {
                          const gap = 12.0;
                          final columns = (box.maxWidth ~/ 300).clamp(1, 3);
                          final width =
                              (box.maxWidth - gap * (columns - 1)) / columns -
                              0.01;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final t in shown)
                                SizedBox(width: width, child: _TeamCard(t)),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, int? value, int? selected) => ChoiceChip(
    label: Text(label),
    selected: value == selected,
    showCheckmark: false,
    selectedColor: AppColors.greenStrong,
    labelStyle: TextStyle(
      fontWeight: FontWeight.w700,
      color: value == selected ? Colors.white : null,
    ),
    onSelected: (_) => setState(() => _football = value),
  );
}

class _TeamCard extends StatelessWidget {
  const _TeamCard(this.team);
  final TeamItem team;

  /// Color de camiseta según la categoría: no se guardan los colores reales.
  static Color _shirt(String category) {
    const colors = [
      Color(0xFFF2B807),
      Color(0xFF2563EB),
      AppColors.greenStrong,
      Color(0xFFD9363E),
      Color(0xFF7C3AED),
    ];
    return colors[category.runes.fold(0, (a, b) => a + b) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final type = [
      if (team.category.isNotEmpty) team.category,
      if (team.football != null) 'Fútbol ${team.football}',
    ].join(' · ');
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: team.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
          child: Row(
            children: [
              CustomPaint(
                size: const Size(48, 48),
                painter: _ShirtPainter(_shirt(team.category)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (type.isNotEmpty) Text(type, style: muted),
                    const SizedBox(height: 4),
                    Text(
                      team.detail,
                      style: team.live
                          ? const TextStyle(
                              color: Color(0xFFD9363E),
                              fontWeight: FontWeight.w700,
                            )
                          : muted,
                    ),
                  ],
                ),
              ),
              ?team.menu,
              if (team.onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShirtPainter extends CustomPainter {
  const _ShirtPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shirt = Path()
      ..moveTo(w * 0.32, h * 0.06)
      ..quadraticBezierTo(w * 0.5, h * 0.22, w * 0.68, h * 0.06)
      ..lineTo(w, h * 0.24)
      ..lineTo(w * 0.87, h * 0.46)
      ..lineTo(w * 0.76, h * 0.40)
      ..lineTo(w * 0.76, h * 0.96)
      ..lineTo(w * 0.24, h * 0.96)
      ..lineTo(w * 0.24, h * 0.40)
      ..lineTo(w * 0.13, h * 0.46)
      ..lineTo(0, h * 0.24)
      ..close();
    canvas
      ..drawPath(shirt, Paint()..color = color)
      ..drawRect(
        Rect.fromLTWH(w * 0.44, h * 0.2, w * 0.12, h * 0.76),
        Paint()..color = Colors.white.withAlpha(90),
      );
  }

  @override
  bool shouldRepaint(_ShirtPainter old) => old.color != color;
}
