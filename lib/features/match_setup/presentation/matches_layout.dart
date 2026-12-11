import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';

enum MatchState { scheduled, live, finished }

/// Resultado de un partido terminado desde nuestro punto de vista: letra
/// (V, E o D) y color. Null si no hay marcador.
({String letter, Color color})? matchOutcome(MatchItem m) {
  final p = m.score?.split('-').map((e) => int.tryParse(e.trim())).toList();
  if (p == null || p.length != 2 || p[0] == null || p[1] == null) return null;
  if (p[0]! > p[1]!) return (letter: 'V', color: AppColors.greenStrong);
  if (p[0]! < p[1]!) return (letter: 'D', color: AppColors.rose);
  return (letter: 'E', color: AppColors.amber);
}

/// Un partido en las listas de «Partidos».
class MatchItem {
  const MatchItem({
    required this.date,
    required this.team,
    required this.opponent,
    required this.isHome,
    required this.state,
    this.score,
    this.competition,
    this.badge,
    this.onTap,
    this.menu,
  });

  final DateTime date;
  final String team;
  final String opponent;
  final bool isHome;
  final MatchState state;

  /// Siempre «nosotros - rival».
  final String? score;
  final String? competition;

  /// Sustituye a la insignia de estado (p. ej. con el reloj en marcha).
  final Widget? badge;
  final VoidCallback? onTap;
  final Widget? menu;
}

/// Pantalla de partidos, igual en la app y en el panel: calendario por días,
/// resultados y partidos en directo.
class MatchesLayout extends StatefulWidget {
  const MatchesLayout({
    super.key,
    required this.matches,
    required this.emptyMessage,
    this.subtitle = 'Consulta y gestiona los partidos de tu club',
    this.actions = const [],
    this.today,
  });

  final List<MatchItem> matches;
  final String emptyMessage;
  final String subtitle;

  /// Botones junto al título.
  final List<Widget> actions;

  /// Para las pruebas; por defecto, hoy.
  final DateTime? today;

  @override
  State<MatchesLayout> createState() => _MatchesLayoutState();
}

class _MatchesLayoutState extends State<MatchesLayout> {
  int _tab = 0;
  DateTime? _day;

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// El día elegido o, si no hay, el próximo con partidos (o el último).
  DateTime _selectedDay(List<DateTime> days) {
    if (days.contains(_day)) return _day!;
    final today = _dayOf(widget.today ?? DateTime.now());
    return days.where((d) => !d.isBefore(today)).firstOrNull ?? days.last;
  }

  @override
  Widget build(BuildContext context) {
    final all = [...widget.matches]..sort((a, b) => a.date.compareTo(b.date));
    final days = {for (final m in all) _dayOf(m.date)}.toList();
    final day = days.isEmpty ? null : _selectedDay(days);
    final live = all.where((m) => m.state == MatchState.live).toList();

    final shown = switch (_tab) {
      0 => all.where((m) => _dayOf(m.date) == day).toList(),
      1 => all.reversed.where((m) => m.state == MatchState.finished).toList(),
      _ => live,
    };
    final empty = all.isEmpty
        ? widget.emptyMessage
        : _tab == 1
        ? 'Todavía no hay resultados.'
        : 'No hay ningún partido en directo.';

    return PageFrame(
      title: 'Partidos',
      subtitle: widget.subtitle,
      actions: widget.actions,
      maxWidth: 1000,
      tabs: PageTabs(
        labels: [
          'Calendario',
          'Resultados',
          live.isEmpty ? 'En directo' : 'En directo (${live.length})',
        ],
        selected: _tab,
        onTab: (i) => setState(() => _tab = i),
      ),
      children: [
        if (_tab == 0 && day != null) ...[
          _DayStrip(
            days: days,
            selected: day,
            onSelected: (d) => setState(() => _day = d),
          ),
          const SizedBox(height: 16),
        ],
        if (shown.isEmpty)
          SurfaceCard(
            child: EmptyState(
              message: empty,
              icon: Icons.calendar_month_outlined,
            ),
          )
        else
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: BqSpace.xs),
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: BqSpace.lg,
                      endIndent: BqSpace.lg,
                    ),
                  MatchRow(shown[i], showDate: _tab == 1),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Días con partidos, con flechas para pasar al anterior o al siguiente.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.days,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.bq;
      final index = days.indexOf(selected);
      // Tantos días como quepan entre las dos flechas, con el elegido dentro.
      final fit = math.min(
        days.length,
        ((box.maxWidth - 96) / 88).floor().clamp(1, 7),
      );
      final first = (index - fit ~/ 2).clamp(0, days.length - fit);
      // Con pocos días, cada uno no se estira de más.
      return Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 150.0 * fit + 96),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Día anterior',
                onPressed: index > 0
                    ? () {
                        BqHaptics.tap();
                        onSelected(days[index - 1]);
                      }
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              for (final d in days.skip(first).take(fit))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      selected: d == selected,
                      button: true,
                      child: AnimatedContainer(
                        duration: BqMotion.fast,
                        curve: BqMotion.curve,
                        decoration: BoxDecoration(
                          color: d == selected ? t.brand : t.surface,
                          borderRadius: BqRadius.mdAll,
                          border: Border.all(
                            color: d == selected ? t.brand : t.outline,
                          ),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            borderRadius: BqRadius.mdAll,
                            onTap: () {
                              BqHaptics.tap();
                              onSelected(d);
                            },
                            child: SizedBox(
                              height: BqTouch.primary,
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: BqSpace.sm,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          DateFormat(
                                            'EEE',
                                            'es',
                                          ).format(d).toUpperCase(),
                                          style: t.label.copyWith(
                                            color: d == selected
                                                ? t.onBrand.withAlpha(210)
                                                : t.textMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DateFormat('d MMM', 'es').format(d),
                                          style: t.number.copyWith(
                                            fontSize: 16,
                                            color: d == selected
                                                ? t.onBrand
                                                : t.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Día siguiente',
                onPressed: index < days.length - 1
                    ? () {
                        BqHaptics.tap();
                        onSelected(days[index + 1]);
                      }
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Fila de un partido; también la usa la portada.
class MatchRow extends StatelessWidget {
  const MatchRow(this.match, {super.key, required this.showDate});
  final MatchItem match;
  final bool showDate;

  /// Marcador «nosotros - rival» separado en sus dos cifras.
  (String, String)? get _goals {
    final parts = match.score?.split('-').map((e) => e.trim()).toList();
    return parts != null && parts.length == 2 ? (parts[0], parts[1]) : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final muted = TextStyle(color: t.textMuted);
    final badge = match.badge ?? _StateBadge(match.state);
    final competition = match.competition ?? '';
    final goals = _goals;
    final live = match.state == MatchState.live;
    final outcome = matchOutcome(match);
    // Color del resultado desde los tokens (V, E, D).
    final outcomeColor = switch (outcome?.letter) {
      'V' => t.goal,
      'D' => t.danger,
      'E' => t.textMuted,
      _ => null,
    };
    final edge = live ? t.accent : outcomeColor ?? Colors.transparent;

    final dateBlock = Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: BqSpace.sm),
      decoration: BoxDecoration(
        color: live ? t.accent : t.surfaceRaised,
        borderRadius: BqRadius.smAll,
      ),
      child: showDate
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${match.date.day}',
                  style: t.number.copyWith(
                    fontSize: 20,
                    color: live ? t.onAccent : t.text,
                  ),
                ),
                Text(
                  DateFormat('MMM', 'es').format(match.date).toUpperCase(),
                  style: t.label.copyWith(
                    color: live ? t.onAccent : t.textMuted,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(match.date),
                  style: t.number.copyWith(
                    fontSize: 16,
                    color: live ? t.onAccent : t.text,
                  ),
                ),
                const SizedBox(height: 2),
                Tooltip(
                  message: match.isHome ? 'Local' : 'Visitante',
                  child: Icon(
                    match.isHome
                        ? Icons.home_outlined
                        : Icons.directions_bus_outlined,
                    size: 16,
                    color: live ? t.onAccent : t.textMuted,
                  ),
                ),
              ],
            ),
    );

    Widget name(String value, {bool end = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!end) ...[
          TeamAvatar(value, size: 30),
          const SizedBox(width: BqSpace.sm),
        ],
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: t.text,
            ),
          ),
        ),
        if (end) ...[
          const SizedBox(width: BqSpace.sm),
          TeamAvatar(value, size: 30),
        ],
      ],
    );

    return InkWell(
      onTap: match.onTap == null
          ? null
          : () {
              BqHaptics.tap();
              match.onTap!();
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: BqTouch.primary + 16),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(width: 4, color: edge)),
        ),
        padding: const EdgeInsets.fromLTRB(
          BqSpace.md,
          BqSpace.md,
          BqSpace.sm,
          BqSpace.md,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth >= 640) {
              final scoreBox = Container(
                constraints: const BoxConstraints(minWidth: 76),
                padding: const EdgeInsets.symmetric(
                  horizontal: BqSpace.md,
                  vertical: BqSpace.sm - 2,
                ),
                decoration: BoxDecoration(
                  color: goals == null ? Colors.transparent : t.surfaceRaised,
                  borderRadius: BqRadius.smAll,
                ),
                child: Text(
                  goals == null ? 'vs' : '${goals.$1}  -  ${goals.$2}',
                  textAlign: TextAlign.center,
                  style: goals == null
                      ? muted.copyWith(fontWeight: FontWeight.w700)
                      : t.number.copyWith(
                          fontSize: 20,
                          color: outcomeColor == t.goal && t.isDark
                              ? t.goal
                              : outcomeColor ?? t.text,
                        ),
                ),
              );
              return Row(
                children: [
                  dateBlock,
                  const SizedBox(width: BqSpace.lg),
                  Expanded(
                    flex: 5,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: name(match.team, end: true),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BqSpace.md),
                    child: scoreBox,
                  ),
                  Expanded(
                    flex: 5,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: name(match.opponent),
                    ),
                  ),
                  if (competition.isNotEmpty)
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(left: BqSpace.md),
                        child: Text(
                          competition,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: muted.copyWith(fontSize: 13),
                        ),
                      ),
                    ),
                  SizedBox(width: 150, child: Center(child: badge)),
                  SizedBox(width: BqTouch.min, child: match.menu),
                ],
              );
            }
            Widget line(String team, String? goal) => Row(
              children: [
                TeamAvatar(team, size: 26),
                const SizedBox(width: BqSpace.sm),
                Expanded(
                  child: Text(
                    team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: t.text,
                    ),
                  ),
                ),
                if (goal != null)
                  Text(goal, style: t.number.copyWith(fontSize: 20)),
              ],
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateBlock,
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      line(match.team, goals?.$1),
                      const SizedBox(height: BqSpace.xs + 2),
                      line(match.opponent, goals?.$2),
                      const SizedBox(height: BqSpace.sm),
                      Row(
                        children: [
                          badge,
                          if (competition.isNotEmpty) ...[
                            const SizedBox(width: BqSpace.sm),
                            Expanded(
                              child: Text(
                                competition,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted.copyWith(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                ?match.menu,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  const _StateBadge(this.state);
  final MatchState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final (label, bg, fg, dot) = switch (state) {
      MatchState.scheduled => (
        'Pendiente',
        t.surfaceRaised,
        t.textMuted,
        t.textMuted,
      ),
      MatchState.live => ('En juego', t.accent, t.onAccent, t.onAccent),
      MatchState.finished => (
        'Finalizado',
        t.brandSoft,
        t.onBrandSoft,
        t.onBrandSoft,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BqSpace.sm + 2,
        vertical: BqSpace.xs + 1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BqRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: BqSpace.xs + 2),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
