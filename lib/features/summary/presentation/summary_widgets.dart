import 'package:flutter/material.dart';

import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_player_card.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/domain/live_match.dart' show EventType;
import '../domain/match_summary.dart';
import 'summary_text.dart';

/// Marcador del resumen: panel oscuro con los dos equipos, el resultado final
/// grande y la fecha y competición debajo. Todo lo que se ve aquí sale en la
/// imagen compartida.
class SummaryScoreboard extends StatelessWidget {
  const SummaryScoreboard({super.key, required this.summary});
  final MatchSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final s = summary;
    final homeGoals = s.isHome ? s.ourScore : s.rivalScore;
    final awayGoals = s.isHome ? s.rivalScore : s.ourScore;
    final detail = [
      summaryDate(s.date),
      if ((s.competition ?? '').isNotEmpty) s.competition!,
    ].join(' · ');
    return Semantics(
      label: '${s.homeName} $homeGoals, ${s.awayName} $awayGoals',
      container: true,
      child: Container(
        padding: const EdgeInsets.all(BqSpace.lg),
        decoration: BoxDecoration(
          color: t.ink,
          borderRadius: BqRadius.lgAll,
          border: t.isDark ? Border.all(color: t.outline) : null,
        ),
        child: Column(
          children: [
            Text(
              (s.finished ? l.summaryFinalResult : l.result).toUpperCase(),
              style: t.label.copyWith(color: t.onInkMuted),
            ),
            const SizedBox(height: BqSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _Side(name: s.homeName, us: s.isHome),
                ),
                Flexible(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BqSpace.sm),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$homeGoals  –  $awayGoals',
                        style: t.score.copyWith(color: t.onInk),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _Side(name: s.awayName, us: !s.isHome),
                ),
              ],
            ),
            const SizedBox(height: BqSpace.md),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.onInkMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.name, required this.us});
  final String name;
  final bool us;

  String get _initials {
    final w = name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    if (w.length == 1) return w.first.substring(0, w.first.length.clamp(1, 2));
    return (w[0][0] + w[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BqRadius.sm),
            // El equipo propio lleva el acento lima.
            border: Border.all(
              color: us ? t.inkAccent : t.onInkMuted.withAlpha(110),
              width: 2,
            ),
          ),
          child: Text(
            _initials,
            style: TextStyle(
              color: t.onInk,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: BqSpace.sm),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: t.onInk,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Bloque del resumen con título, icono y, si hace falta, un texto de ayuda.
class SummaryPanel extends StatelessWidget {
  const SummaryPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.caption,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      padding: const EdgeInsets.all(BqSpace.lg),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: t.textMuted),
              const SizedBox(width: BqSpace.sm),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (caption != null) ...[
            const SizedBox(height: BqSpace.xs),
            Text(caption!, style: TextStyle(color: t.textMuted, fontSize: 13)),
          ],
          const SizedBox(height: BqSpace.md),
          child,
        ],
      ),
    );
  }
}

/// Texto gris de un bloque sin datos.
class SummaryEmptyLine extends StatelessWidget {
  const SummaryEmptyLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: BqSpace.xs),
    child: Text(
      text,
      style: TextStyle(color: context.bq.textMuted, fontSize: 14),
    ),
  );
}

/// Marca de una incidencia de la cronología: color e icono de forma distinta.
/// Reutiliza [BqEventBadge] y completa los dos casos que el sistema de diseño
/// no cubre (gol del rival y gol en propia puerta).
class SummaryEventMark extends StatelessWidget {
  const SummaryEventMark(this.type, {super.key, this.size = 28});
  final EventType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return switch (type) {
      EventType.goal => BqEventBadge(BqEvent.goal, size: size),
      EventType.yellow => BqEventBadge(BqEvent.yellowCard, size: size),
      EventType.red => BqEventBadge(BqEvent.redCard, size: size),
      EventType.substitution => BqEventBadge(BqEvent.substitution, size: size),
      EventType.injury => BqEventBadge(BqEvent.injury, size: size),
      // Gol encajado: balón con contorno, en rojo de peligro.
      EventType.opponentGoal => _Outlined(
        icon: Icons.sports_soccer,
        color: t.danger,
        size: size,
      ),
      // Propia puerta: balón con contorno, en naranja.
      EventType.ownGoal => _Outlined(
        icon: Icons.sports_soccer,
        color: t.injured,
        size: size,
      ),
    };
  }
}

class _Outlined extends StatelessWidget {
  const _Outlined({
    required this.icon,
    required this.color,
    required this.size,
  });
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: color, width: 2),
    ),
    child: Icon(icon, size: size * 0.66, color: color),
  );
}

/// Goleadores: una línea por jugador con el minuto de cada gol.
class ScorersList extends StatelessWidget {
  const ScorersList({super.key, required this.scorers});
  final List<ScorerLine> scorers;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    if (scorers.isEmpty) return SummaryEmptyLine(l.noScorers);
    return Column(
      children: [
        for (final g in scorers)
          _Line(
            mark: SummaryEventMark(
              g.ownGoal ? EventType.ownGoal : EventType.goal,
            ),
            title:
                '${g.number}  ${g.name}'
                '${g.ownGoal ? ' (${l.ownGoalShort})' : ''}',
            trailing: Text(
              g.minutes.join(', '),
              style: t.number.copyWith(fontSize: 14, color: t.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Tarjetas: amarilla o roja con su minuto.
class CardsList extends StatelessWidget {
  const CardsList({super.key, required this.cards});
  final List<CardLine> cards;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    if (cards.isEmpty) return SummaryEmptyLine(l.noCards);
    return Column(
      children: [
        for (final c in cards)
          _Line(
            mark: SummaryEventMark(c.red ? EventType.red : EventType.yellow),
            title: '${c.number}  ${c.name}',
            trailing: Text(
              c.minute,
              style: t.number.copyWith(fontSize: 14, color: t.textMuted),
            ),
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.mark,
    required this.title,
    required this.trailing,
  });
  final Widget mark;
  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: BqTouch.min),
      child: Row(
        children: [
          mark,
          const SizedBox(width: BqSpace.md),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: t.text,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: BqSpace.sm),
          trailing,
        ],
      ),
    );
  }
}

/// Cronología: minuto, marca del evento y descripción.
class TimelineList extends StatelessWidget {
  const TimelineList({super.key, required this.timeline});
  final List<TimelineLine> timeline;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    if (timeline.isEmpty) return SummaryEmptyLine(l.noEvents);
    return Column(
      children: [
        for (final e in timeline)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.min),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(e.minute, style: t.number.copyWith(fontSize: 15)),
                ),
                SummaryEventMark(e.type),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Text(
                    timelineText(l, e),
                    style: TextStyle(color: t.text, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Minutos por jugador como barras horizontales: dorsal (relleno si fue
/// titular), nombre, barra proporcional al que más ha jugado y el total.
class MinutesChart extends StatelessWidget {
  const MinutesChart({super.key, required this.rows, this.onTapPlayer});
  final List<PlayerMinutes> rows;

  /// Si no es null, tocar un jugador permite corregir sus minutos.
  final void Function(PlayerMinutes row)? onTapPlayer;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final l = AppLocalizations.of(context);
    var longest = 1;
    for (final r in rows) {
      if (r.minutes > longest) longest = r.minutes;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: BqSpace.sm),
          child: Wrap(
            spacing: BqSpace.lg,
            runSpacing: BqSpace.xs,
            children: [
              _Legend(starter: true, label: l.playedAsStarter),
              _Legend(starter: false, label: l.substitute),
            ],
          ),
        ),
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Divider(height: 1, color: t.outline),
          _MinutesRow(
            row: rows[i],
            longest: longest,
            onTap: onTapPlayer == null || rows[i].matchPlayerId == null
                ? null
                : () => onTapPlayer!(rows[i]),
          ),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.starter, required this.label});
  final bool starter;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: starter ? t.brand : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: starter ? t.brand : t.outline,
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: BqSpace.sm - 2),
        Text(label.toUpperCase(), style: t.label),
      ],
    );
  }
}

class _MinutesRow extends StatelessWidget {
  const _MinutesRow({required this.row, required this.longest, this.onTap});
  final PlayerMinutes row;
  final int longest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final ratio = (row.minutes / longest).clamp(0.0, 1.0);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BqTouch.comfy),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: BqSpace.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              BqJersey(number: row.number, onField: row.starter, size: 36),
              const SizedBox(width: BqSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            row.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: t.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (row.goals > 0) ...[
                          const SizedBox(width: BqSpace.sm),
                          _Count(BqEvent.goal, row.goals),
                        ],
                        if (row.assists > 0) ...[
                          const SizedBox(width: BqSpace.sm),
                          _AssistCount(row.assists),
                        ],
                        if (row.yellows > 0) ...[
                          const SizedBox(width: BqSpace.sm),
                          _Count(BqEvent.yellowCard, row.yellows),
                        ],
                        if (row.red) ...[
                          const SizedBox(width: BqSpace.sm),
                          const _Count(BqEvent.redCard, 1),
                        ],
                      ],
                    ),
                    const SizedBox(height: BqSpace.sm - 2),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(end: ratio),
                              duration: BqMotion.base,
                              curve: BqMotion.curve,
                              builder: (_, v, _) => LinearProgressIndicator(
                                value: v,
                                minHeight: 8,
                                color: row.starter
                                    ? t.brand
                                    : t.brand.withAlpha(140),
                                backgroundColor: t.surfaceRaised,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: BqSpace.md),
                        SizedBox(
                          width: 72,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              l.totalMin(row.minutes),
                              style: t.number.copyWith(fontSize: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (row.stints.isNotEmpty) ...[
                      const SizedBox(height: BqSpace.xs),
                      Text(
                        stintsText(l, row),
                        style: TextStyle(color: t.textMuted, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Insignia de evento con el número de veces si hay más de una.
class _Count extends StatelessWidget {
  const _Count(this.event, this.count);
  final BqEvent event;
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BqEventBadge(event, size: 18),
        if (count > 1) ...[
          const SizedBox(width: 2),
          Text(
            '×$count',
            style: TextStyle(
              color: t.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _AssistCount extends StatelessWidget {
  const _AssistCount(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: t.goal, width: 1.5),
      ),
      child: Text(
        '${l.colAssists} $count',
        style: TextStyle(
          color: t.text,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
