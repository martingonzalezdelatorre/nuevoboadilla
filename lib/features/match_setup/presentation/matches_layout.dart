import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/settings_layout.dart' show AccountHeader;
import '../../../app/widgets/underline_tabs.dart';

enum MatchState { scheduled, live, finished }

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
    final theme = Theme.of(context);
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
                constraints: const BoxConstraints(maxWidth: 1000),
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
                              'Partidos',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              widget.subtitle,
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        if (widget.actions.isNotEmpty)
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 8,
                            children: widget.actions,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    UnderlineTabs(
                      labels: [
                        'Calendario',
                        'Resultados',
                        live.isEmpty
                            ? 'En directo'
                            : 'En directo (${live.length})',
                      ],
                      selected: _tab,
                      onTab: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 12),
                    if (_tab == 0 && day != null) ...[
                      _DayStrip(
                        days: days,
                        selected: day,
                        onSelected: (d) => setState(() => _day = d),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Text(empty, textAlign: TextAlign.center),
                      )
                    else
                      Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < shown.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              MatchRow(shown[i], showDate: _tab == 1),
                            ],
                          ],
                        ),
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
      final index = days.indexOf(selected);
      // Tantos días como quepan entre las dos flechas, con el elegido dentro.
      final fit = math.min(
        days.length,
        ((box.maxWidth - 96) / 110).floor().clamp(1, 7),
      );
      final first = (index - fit ~/ 2).clamp(0, days.length - fit);
      final format = DateFormat('EEE d MMM', 'es');
      return Row(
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
                  child: Material(
                    color: d == selected
                        ? AppColors.greenStrong
                        : Theme.of(context).cardTheme.color ??
                              Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelected(d),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Text(
                                format.format(d),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: d == selected ? Colors.white : null,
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
                ? () => onSelected(days[index + 1])
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      );
    },
  );
}

/// Fila de un partido; también la usa la portada.
class MatchRow extends StatelessWidget {
  const MatchRow(this.match, {super.key, required this.showDate});
  final MatchItem match;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final when = DateFormat(
      showDate ? 'd MMM' : 'HH:mm',
      'es',
    ).format(match.date);
    final badge = match.badge ?? _StateBadge(match.state);
    final score = match.score == null
        ? null
        : Text(
            match.score!,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          );
    final place = Tooltip(
      message: match.isHome ? 'Local' : 'Visitante',
      child: Icon(
        match.isHome ? Icons.home_outlined : Icons.directions_bus_outlined,
        size: 18,
        color: muted.color,
      ),
    );
    Widget name(String value) => Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.night,
          foregroundColor: Colors.white,
          child: Text(
            AccountHeader.initials(value),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    final competition = match.competition ?? '';

    return InkWell(
      onTap: match.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth >= 680) {
              return Row(
                children: [
                  SizedBox(width: 56, child: Text(when, style: muted)),
                  place,
                  const SizedBox(width: 12),
                  Expanded(child: name(match.team)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('vs', style: muted),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        name(match.opponent),
                        if (competition.isNotEmpty)
                          Text(
                            competition,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted.copyWith(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 64, child: Center(child: score)),
                  SizedBox(width: 140, child: Center(child: badge)),
                  SizedBox(width: 40, child: match.menu),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name(match.team),
                      const SizedBox(height: 6),
                      name(match.opponent),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          place,
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              [
                                when,
                                if (competition.isNotEmpty) competition,
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted.copyWith(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [?score, badge],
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
    final (label, background, color) = switch (state) {
      MatchState.scheduled => (
        'Pendiente',
        const Color(0xFFE6ECF3),
        const Color(0xFF33445A),
      ),
      MatchState.live => (
        'En juego',
        const Color(0xFFCFF3DD),
        const Color(0xFF0F5C33),
      ),
      MatchState.finished => (
        'Finalizado',
        const Color(0xFFDBE7FD),
        const Color(0xFF1D4296),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
