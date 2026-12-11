import 'package:flutter/material.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import 'teams_visuals.dart';

/// Resultados de un equipo: ganados, empatados y perdidos (y goles).
class TeamRecord {
  const TeamRecord({
    required this.wins,
    required this.draws,
    required this.losses,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
  });

  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;

  int get played => wins + draws + losses;

  /// Goles a favor por partido; 0 sin partidos.
  double get goalsPerMatch => played == 0 ? 0 : goalsFor / played;

  /// Resultado de cada partido terminado como (nuestros, del rival); `null` si
  /// no hay ninguno.
  static TeamRecord? fromScores(Iterable<(int, int)> scores) {
    var w = 0, d = 0, l = 0, gf = 0, ga = 0;
    for (final (ours, theirs) in scores) {
      gf += ours;
      ga += theirs;
      if (ours > theirs) {
        w++;
      } else if (ours == theirs) {
        d++;
      } else {
        l++;
      }
    }
    if (w + d + l == 0) return null;
    return TeamRecord(
      wins: w,
      draws: d,
      losses: l,
      goalsFor: gf,
      goalsAgainst: ga,
    );
  }
}

/// Un equipo en la lista de «Equipos».
class TeamItem {
  const TeamItem({
    required this.name,
    required this.category,
    this.detail = '',
    this.division = '',
    this.football,
    this.live = false,
    this.record,
    this.onTap,
    this.menu,
  });

  final String name;
  final String category;

  /// Competición dentro de la categoría («Preferente»…); solo en el panel.
  final String division;

  /// Línea inferior: jugadores en la app, situación o entrenadores en el panel.
  final String detail;

  /// 7 u 11; `null` si la categoría no lo dice.
  final int? football;
  final bool live;

  /// Ganados/empatados/perdidos; `null` mientras no haya partidos terminados.
  final TeamRecord? record;
  final VoidCallback? onTap;

  /// Botón de acciones (editar, borrar...).
  final Widget? menu;
}

/// Textos de la lista de equipos. El panel usa los de serie (en español); la
/// app pasa los suyos de `app_es.arb`.
class TeamsTexts {
  const TeamsTexts({
    this.title = 'Equipos',
    this.subtitle = 'Gestiona los equipos de tu club',
    this.searchHint = 'Buscar equipo, categoría o división',
    this.all = 'Todos',
    this.noMatch = 'Ningún equipo coincide con los filtros.',
    this.noCategory = 'Sin categoría',
    this.football = _football,
    this.teamCount = _teamCount,
    this.categoryCount = _categoryCount,
    this.liveCount = _liveCount,
    this.recordLabel = _recordLabel,
  });

  final String title;
  final String subtitle;
  final String searchHint;
  final String all;
  final String noMatch;
  final String noCategory;
  final String Function(int) football;
  final String Function(int) teamCount;
  final String Function(int) categoryCount;
  final String Function(int) liveCount;

  /// Para lectores de pantalla: ganados, empatados y perdidos.
  final String Function(int, int, int) recordLabel;

  static String _football(int n) => 'Fútbol $n';
  static String _teamCount(int n) => n == 1 ? '1 equipo' : '$n equipos';
  static String _categoryCount(int n) =>
      n == 1 ? '1 categoría' : '$n categorías';
  static String _liveCount(int n) =>
      n == 1 ? '1 jugando ahora' : '$n jugando ahora';
  static String _recordLabel(int w, int d, int l) =>
      'Ganados $w, empatados $d, perdidos $l';
}

/// Desde cuántos equipos se agrupa la lista por categoría.
const kTeamsGroupThreshold = 8;

/// Pantalla de equipos, igual en la app y en el panel: cabecera y [TeamsBrowser].
class TeamsLayout extends StatelessWidget {
  const TeamsLayout({
    super.key,
    required this.teams,
    required this.emptyMessage,
    this.emptyHint,
    this.emptyAction,
    this.action,
    this.texts = const TeamsTexts(),
    this.categoryOrder = const [],
  });

  final List<TeamItem> teams;
  final String emptyMessage;

  /// Frase de ayuda bajo el mensaje de «sin equipos».
  final String? emptyHint;

  /// Acción del estado vacío (crear el primer equipo).
  final Widget? emptyAction;

  /// Botón junto al título.
  final Widget? action;
  final TeamsTexts texts;

  /// Orden de las categorías (el del catálogo, de menor a mayor edad).
  final List<String> categoryOrder;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: texts.title,
    subtitle: texts.subtitle,
    actions: [?action],
    children: [
      TeamsBrowser(
        teams: teams,
        emptyMessage: emptyMessage,
        emptyHint: emptyHint,
        emptyAction: emptyAction,
        texts: texts,
        categoryOrder: categoryOrder,
      ),
    ],
  );
}

/// Esqueleto de la pantalla de equipos mientras cargan.
class TeamsSkeleton extends StatelessWidget {
  const TeamsSkeleton({super.key, this.texts = const TeamsTexts()});
  final TeamsTexts texts;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: texts.title,
    subtitle: texts.subtitle,
    children: const [SkeletonList(count: 6)],
  );
}

/// Buscador, filtros por categoría y tipo de fútbol, franja de resumen y
/// tarjetas de equipo (agrupadas por categoría si hay muchos).
class TeamsBrowser extends StatefulWidget {
  const TeamsBrowser({
    super.key,
    required this.teams,
    required this.emptyMessage,
    this.emptyHint,
    this.emptyAction,
    this.texts = const TeamsTexts(),
    this.categoryOrder = const [],
  });

  final List<TeamItem> teams;
  final String emptyMessage;
  final String? emptyHint;
  final Widget? emptyAction;
  final TeamsTexts texts;
  final List<String> categoryOrder;

  @override
  State<TeamsBrowser> createState() => _TeamsBrowserState();
}

class _TeamsBrowserState extends State<TeamsBrowser> {
  final _search = TextEditingController();
  String? _category; // null = todas
  int? _football; // null = todos

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int _rank(String category) {
    final i = widget.categoryOrder.indexOf(category);
    return i < 0 ? widget.categoryOrder.length : i;
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;
    if (widget.teams.isEmpty) {
      return BqPanel(
        child: FriendlyEmpty(
          message: widget.emptyMessage,
          hint: widget.emptyHint,
          icon: Icons.groups_outlined,
          actions: [?widget.emptyAction],
        ),
      );
    }

    final categories =
        {
          for (final t in widget.teams)
            if (t.category.isNotEmpty) t.category,
        }.toList()..sort(
          (a, b) => _rank(a) != _rank(b) ? _rank(a) - _rank(b) : a.compareTo(b),
        );
    final types = {for (final t in widget.teams) ?t.football}.toList()
      ..sort((a, b) => a.compareTo(b));
    // Un filtro elegido puede desaparecer al borrar o cambiar equipos.
    final category = categories.contains(_category) ? _category : null;
    final football = types.contains(_football) ? _football : null;
    final query = _search.text.trim().toLowerCase();

    final shown = [
      for (final t in widget.teams)
        if ((category == null || t.category == category) &&
            (football == null || t.football == football) &&
            (query.isEmpty ||
                t.name.toLowerCase().contains(query) ||
                t.category.toLowerCase().contains(query) ||
                t.division.toLowerCase().contains(query)))
          t,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final grouped =
        category == null &&
        categories.length > 1 &&
        shown.length > kTeamsGroupThreshold;

    final Widget body;
    if (shown.isEmpty) {
      body = BqPanel(
        child: FriendlyEmpty(icon: Icons.search_off, message: texts.noMatch),
      );
    } else if (grouped) {
      final names = [
        for (final c in categories)
          if (shown.any((t) => t.category == c)) c,
        if (shown.any((t) => t.category.isEmpty)) '',
      ];
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < names.length; i++) ...[
            if (i > 0) const SizedBox(height: BqSpace.xl),
            Builder(
              builder: (_) {
                final inGroup = [
                  for (final t in shown)
                    if (t.category == names[i]) t,
                ];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TeamSectionTitle(
                      names[i].isEmpty ? texts.noCategory : names[i],
                      count: inGroup.length,
                    ),
                    const SizedBox(height: BqSpace.md),
                    _TeamGrid(teams: inGroup, texts: texts),
                  ],
                );
              },
            ),
          ],
        ],
      );
    } else {
      body = _TeamGrid(teams: shown, texts: texts);
    }

    final liveCount = shown.where((t) => t.live).length;
    final summary = [
      texts.teamCount(shown.length),
      texts.categoryCount({for (final t in shown) t.category}.length),
      if (liveCount > 0) texts.liveCount(liveCount),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: texts.searchHint,
            prefixIcon: const Icon(Icons.search),
            constraints: const BoxConstraints(minHeight: BqTouch.comfy),
          ),
        ),
        if (categories.isNotEmpty || types.length > 1) ...[
          const SizedBox(height: BqSpace.sm),
          _Filters(
            texts: texts,
            categories: categories,
            category: category,
            types: types.length > 1 ? types : const [],
            football: football,
            onAll: () => setState(() {
              _category = null;
              _football = null;
            }),
            onCategory: (c) => setState(() => _category = c),
            onFootball: (f) => setState(() => _football = f),
          ),
        ],
        const SizedBox(height: BqSpace.md),
        _SummaryStrip(text: summary),
        const SizedBox(height: BqSpace.md),
        body,
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.texts,
    required this.categories,
    required this.category,
    required this.types,
    required this.football,
    required this.onAll,
    required this.onCategory,
    required this.onFootball,
  });

  final TeamsTexts texts;
  final List<String> categories;
  final String? category;
  final List<int> types;
  final int? football;
  final VoidCallback onAll;
  final ValueChanged<String?> onCategory;
  final ValueChanged<int?> onFootball;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    const gap = SizedBox(width: BqSpace.sm);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          RosterFilterChip(
            label: texts.all,
            selected: category == null && football == null,
            onSelected: (_) => onAll(),
          ),
          for (final c in categories) ...[
            gap,
            RosterFilterChip(
              label: c,
              selected: category == c,
              onSelected: (v) => onCategory(v ? c : null),
            ),
          ],
          if (types.isNotEmpty) ...[
            const SizedBox(width: BqSpace.md),
            SizedBox(
              height: 28,
              child: VerticalDivider(width: 1, color: t.outline),
            ),
            const SizedBox(width: BqSpace.md),
            for (var i = 0; i < types.length; i++) ...[
              if (i > 0) gap,
              RosterFilterChip(
                label: texts.football(types[i]),
                selected: football == types[i],
                onSelected: (v) => onFootball(v ? types[i] : null),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Franja sobre la lista: cuántos equipos se ven.
class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BqSpace.md,
        vertical: BqSpace.sm,
      ),
      decoration: BoxDecoration(
        color: t.brandSoft,
        borderRadius: BqRadius.smAll,
      ),
      child: Row(
        children: [
          Icon(Icons.groups_outlined, size: 20, color: t.onBrandSoft),
          const SizedBox(width: BqSpace.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: t.onBrandSoft,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjetas en una columna (móvil) o dos (tablet y escritorio).
class _TeamGrid extends StatelessWidget {
  const _TeamGrid({required this.teams, required this.texts});
  final List<TeamItem> teams;
  final TeamsTexts texts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 720 ? 2 : 1;
      const gap = BqSpace.sm;
      final width = (box.maxWidth - gap * (columns - 1)) / columns - 0.01;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final t in teams)
            SizedBox(
              width: width,
              child: TeamTile(t, texts: texts),
            ),
        ],
      );
    },
  );
}

/// Fila de equipo, con el lenguaje de la fila de jugador: chapa, nombre,
/// categoría · división · fútbol, detalle y a la derecha el balance G-E-P con
/// una barra fina; menú de 48 dp.
class TeamTile extends StatelessWidget {
  const TeamTile(this.team, {super.key, this.texts = const TeamsTexts()});
  final TeamItem team;
  final TeamsTexts texts;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final tags = [
      if (team.category.isNotEmpty) team.category,
      if (team.division.isNotEmpty) team.division,
      if (team.football != null) texts.football(team.football!),
    ].join(' · ');
    final record = team.record;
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
            constraints: const BoxConstraints(minHeight: BqTouch.primary),
            child: Padding(
              padding: EdgeInsets.only(
                left: BqSpace.md,
                top: BqSpace.sm,
                bottom: BqSpace.sm,
                right: team.menu == null ? BqSpace.md : 0,
              ),
              child: Row(
                children: [
                  TeamBadge(name: team.name, category: team.category),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          team.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (tags.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            tags.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: t.label,
                          ),
                        ],
                        if (team.detail.isNotEmpty) ...[
                          const SizedBox(height: BqSpace.xs),
                          if (team.live)
                            Row(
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
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: t.danger,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              team.detail,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: t.textMuted,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  if (record != null) ...[
                    const SizedBox(width: BqSpace.sm),
                    _RecordMark(record: record, texts: texts),
                  ],
                  if (team.menu != null)
                    team.menu!
                  else if (team.onTap != null) ...[
                    const SizedBox(width: BqSpace.xs),
                    Icon(Icons.chevron_right, color: t.textMuted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Balance «G-E-P» con una barra fina de tres tramos debajo.
class _RecordMark extends StatelessWidget {
  const _RecordMark({required this.record, required this.texts});
  final TeamRecord record;
  final TeamsTexts texts;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final r = record;
    Widget seg(int n, Color color) => n == 0
        ? const SizedBox.shrink()
        : Expanded(
            flex: n,
            child: ColoredBox(color: color),
          );
    return Semantics(
      label: texts.recordLabel(r.wins, r.draws, r.losses),
      excludeSemantics: true,
      child: SizedBox(
        width: 64,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${r.wins}-${r.draws}-${r.losses}',
                style: t.number.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(height: BqSpace.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    seg(r.wins, t.goal),
                    seg(r.draws, t.textMuted),
                    seg(r.losses, t.danger),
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
