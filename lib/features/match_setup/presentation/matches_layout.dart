import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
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
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 18, endIndent: 18),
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
      final theme = Theme.of(context);
      final index = days.indexOf(selected);
      // Tantos días como quepan entre las dos flechas, con el elegido dentro.
      final fit = math.min(
        days.length,
        ((box.maxWidth - 96) / 96).floor().clamp(1, 7),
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
                onPressed: index > 0 ? () => onSelected(days[index - 1]) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              for (final d in days.skip(first).take(fit))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      selected: d == selected,
                      button: true,
                      child: Material(
                        color: d == selected
                            ? AppColors.greenStrong
                            : theme.cardTheme.color,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: d == selected
                              ? BorderSide.none
                              : BorderSide(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                        ),
                        child: InkWell(
                          onTap: () => onSelected(d),
                          child: SizedBox(
                            height: 58,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        DateFormat(
                                          'EEE',
                                          'es',
                                        ).format(d).toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                          color: d == selected
                                              ? Colors.white.withAlpha(200)
                                              : theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('d MMM', 'es').format(d),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: d == selected
                                              ? Colors.white
                                              : null,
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
              IconButton(
                tooltip: 'Día siguiente',
                onPressed: index < days.length - 1
                    ? () => onSelected(days[index + 1])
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
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final badge = match.badge ?? _StateBadge(match.state);
    final competition = match.competition ?? '';
    final goals = _goals;
    final live = match.state == MatchState.live;

    final dateBlock = Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: live
            ? AppColors.greenStrong.withAlpha(30)
            : theme.colorScheme.onSurface.withAlpha(theme.isDark ? 20 : 10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: showDate
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${match.date.day}',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                Text(
                  DateFormat('MMM', 'es').format(match.date).toUpperCase(),
                  style: muted.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(match.date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Tooltip(
                  message: match.isHome ? 'Local' : 'Visitante',
                  child: Icon(
                    match.isHome
                        ? Icons.home_outlined
                        : Icons.directions_bus_outlined,
                    size: 15,
                    color: muted.color,
                  ),
                ),
              ],
            ),
    );

    Widget name(String value, {bool end = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!end) ...[TeamAvatar(value, size: 30), const SizedBox(width: 10)],
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        if (end) ...[const SizedBox(width: 10), TeamAvatar(value, size: 30)],
      ],
    );

    final outcome = matchOutcome(match);
    final edge = live ? AppColors.rose : outcome?.color ?? Colors.transparent;
    return InkWell(
      onTap: match.onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(width: 4, color: edge)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth >= 640) {
              final scoreBox = Container(
                constraints: const BoxConstraints(minWidth: 76),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: goals == null
                      ? Colors.transparent
                      : theme.colorScheme.onSurface.withAlpha(
                          theme.isDark ? 24 : 12,
                        ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  goals == null ? 'vs' : '${goals.$1}  -  ${goals.$2}',
                  textAlign: TextAlign.center,
                  style: goals == null
                      ? muted.copyWith(fontWeight: FontWeight.w700)
                      : TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: outcome?.color == AppColors.greenStrong
                              ? theme.accent
                              : outcome?.color,
                        ),
                ),
              );
              return Row(
                children: [
                  dateBlock,
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: name(match.team, end: true),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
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
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          competition,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: muted.copyWith(fontSize: 13),
                        ),
                      ),
                    ),
                  SizedBox(width: 150, child: Center(child: badge)),
                  SizedBox(width: 40, child: match.menu),
                ],
              );
            }
            Widget line(String team, String? goal) => Row(
              children: [
                TeamAvatar(team, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (goal != null)
                  Text(
                    goal,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateBlock,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      line(match.team, goals?.$1),
                      const SizedBox(height: 6),
                      line(match.opponent, goals?.$2),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          badge,
                          if (competition.isNotEmpty) ...[
                            const SizedBox(width: 8),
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
    final dark = Theme.of(context).isDark;
    final (label, color) = switch (state) {
      MatchState.scheduled => (
        'Pendiente',
        dark ? const Color(0xFF9AA9BC) : const Color(0xFF52627A),
      ),
      MatchState.live => (
        'En juego',
        dark ? AppColors.green : AppColors.greenStrong,
      ),
      MatchState.finished => (
        'Finalizado',
        dark ? const Color(0xFF7FA8FF) : const Color(0xFF2563EB),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(dark ? 36 : 26),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
