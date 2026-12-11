import 'package:flutter/material.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import 'teams_visuals.dart';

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
    this.emptyHint,
    this.emptyAction,
    this.action,
  });

  final List<TeamItem> teams;
  final String emptyMessage;

  /// Frase de ayuda bajo el mensaje de «sin equipos».
  final String? emptyHint;

  /// Acción del estado vacío (crear el primer equipo).
  final Widget? emptyAction;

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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('Todos', null, filter),
                for (final f in types) ...[
                  const SizedBox(width: BqSpace.sm),
                  _filterChip('Fútbol $f', f, filter),
                ],
              ],
            ),
          ),
          const SizedBox(height: BqSpace.lg),
        ],
        if (shown.isEmpty)
          BqPanel(
            child: FriendlyEmpty(
              message: widget.emptyMessage,
              hint: widget.emptyHint,
              icon: Icons.groups_outlined,
              actions: [?widget.emptyAction],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              const gap = BqSpace.md;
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

  Widget _filterChip(String label, int? value, int? selected) =>
      RosterFilterChip(
        label: label,
        selected: value == selected,
        onSelected: (_) => setState(() => _football = value),
      );
}

class _TeamCard extends StatelessWidget {
  const _TeamCard(this.team);
  final TeamItem team;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final muted = TextStyle(color: t.textMuted, fontSize: 14);
    final tags = [
      if (team.category.isNotEmpty) team.category,
      if (team.football != null) 'Fútbol ${team.football}',
    ].join(' · ');
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BqRadius.mdAll,
          onTap: team.onTap == null
              ? null
              : () {
                  BqHaptics.tap();
                  team.onTap!();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.primary + 8),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                BqSpace.md,
                BqSpace.md,
                BqSpace.xs,
                BqSpace.md,
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.brandSoft,
                      borderRadius: BorderRadius.circular(BqRadius.sm),
                    ),
                    child: Text(
                      TeamAvatar.initials(team.name),
                      style: TextStyle(
                        color: t.onBrandSoft,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (tags.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(tags.toUpperCase(), style: t.label),
                        ],
                        const SizedBox(height: BqSpace.xs),
                        if (team.live)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: t.redCard,
                                ),
                              ),
                              const SizedBox(width: BqSpace.sm - 2),
                              Flexible(
                                child: Text(
                                  team.detail,
                                  style: TextStyle(
                                    color: t.danger,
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
                    Icon(Icons.chevron_right, color: t.textMuted),
                  if (team.menu == null && team.onTap != null)
                    const SizedBox(width: BqSpace.xs),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
