import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';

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
    final types = {for (final t in widget.teams) ?t.football}.toList()
      ..sort((a, b) => b.compareTo(a));
    // El filtro elegido puede desaparecer al borrar o cambiar equipos.
    final filter = types.contains(_football) ? _football : null;
    final shown = [
      for (final t in widget.teams)
        if (filter == null || t.football == filter) t,
    ];

    return PageFrame(
      title: 'Equipos',
      subtitle: 'Gestiona los equipos de tu club',
      actions: [?widget.action],
      children: [
        if (types.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _filterChip('Todos', null, filter),
              for (final f in types) _filterChip('Fútbol $f', f, filter),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (shown.isEmpty)
          SurfaceCard(
            child: EmptyState(
              message: widget.emptyMessage,
              icon: Icons.groups_outlined,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              const gap = 16.0;
              final columns = (box.maxWidth ~/ 320).clamp(1, 3);
              final width =
                  (box.maxWidth - gap * (columns - 1)) / columns - 0.01;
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
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 14);
    final shirt = _shirt(team.category);
    final type = [
      if (team.category.isNotEmpty) team.category,
      if (team.football != null) 'Fútbol ${team.football}',
    ].join(' · ');
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      onTap: team.onTap,
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CustomPaint(painter: _ShirtPainter(shirt)),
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
                    letterSpacing: -0.2,
                  ),
                ),
                if (type.isNotEmpty) Text(type, style: muted),
                const SizedBox(height: 6),
                if (team.live)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 9,
                        color: Color(0xFFD9363E),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          team.detail,
                          style: const TextStyle(
                            color: Color(0xFFD9363E),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(team.detail, style: muted),
              ],
            ),
          ),
          ?team.menu,
          if (team.onTap != null)
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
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
