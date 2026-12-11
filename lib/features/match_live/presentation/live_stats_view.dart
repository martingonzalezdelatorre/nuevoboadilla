import 'package:flutter/material.dart';

import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import 'live_sheets.dart' show LiveBadge;

/// Estadísticas del partido en curso: cifras del equipo y, por jugador, los
/// minutos, goles, asistencias y tarjetas. Se calcula solo con los eventos
/// que ya existen.
class LiveStatsView extends StatelessWidget {
  const LiveStatsView({super.key, required this.live, required this.now});

  final LiveMatch live;
  final DateTime now;

  int _count(EventType t) => live.events.where((e) => e.type == t).length;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final nowSecond = live.clock.secondAt(now);
    final players = [...live.players]
      ..sort((a, b) => a.number.compareTo(b.number));
    int goals(LivePlayer p) => live.events
        .where(
          (e) =>
              e.type == EventType.goal && e.matchPlayer1Id == p.matchPlayerId,
        )
        .length;
    int assists(LivePlayer p) => live.events
        .where(
          (e) =>
              e.type == EventType.goal && e.matchPlayer2Id == p.matchPlayerId,
        )
        .length;
    int injuries(LivePlayer p) => live.events
        .where(
          (e) =>
              e.type == EventType.injury && e.matchPlayer1Id == p.matchPlayerId,
        )
        .length;

    final tiles = <(String, String, Widget)>[
      (
        l.liveStatGoalsFor,
        '${live.ourScore}',
        const BqEventBadge(BqEvent.goal),
      ),
      (
        l.liveStatGoalsAgainst,
        '${live.rivalScore}',
        LiveBadge(Icons.sports_soccer, t.danger),
      ),
      (
        l.liveStatYellow,
        '${_count(EventType.yellow)}',
        const BqEventBadge(BqEvent.yellowCard),
      ),
      (
        l.liveStatRed,
        '${_count(EventType.red)}',
        const BqEventBadge(BqEvent.redCard),
      ),
      (
        l.liveStatSubs,
        '${_count(EventType.substitution)}',
        const BqEventBadge(BqEvent.substitution),
      ),
      (
        l.liveStatInjuries,
        '${_count(EventType.injury)}',
        const BqEventBadge(BqEvent.injury),
      ),
    ];

    final head = t.label;
    Widget cell(String text, {TextStyle? style, TextAlign? align}) => Text(
      text,
      textAlign: align,
      style:
          style ??
          TextStyle(
            color: t.text,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
    );

    return ListView(
      padding: const EdgeInsets.all(BqSpace.md),
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 420 ? 3 : 2;
            final width = (box.maxWidth - BqSpace.sm * (columns - 1)) / columns;
            return Wrap(
              spacing: BqSpace.sm,
              runSpacing: BqSpace.sm,
              children: [
                for (final tile in tiles)
                  Container(
                    width: width,
                    padding: const EdgeInsets.all(BqSpace.md),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BqRadius.mdAll,
                      border: Border.all(color: t.outline),
                    ),
                    child: Row(
                      children: [
                        tile.$3,
                        const SizedBox(width: BqSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tile.$2,
                                style: t.number.copyWith(fontSize: 22),
                              ),
                              Text(
                                tile.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: BqSpace.lg),
        Container(
          padding: const EdgeInsets.fromLTRB(
            BqSpace.md,
            BqSpace.md,
            BqSpace.md,
            BqSpace.sm,
          ),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BqRadius.mdAll,
            border: Border.all(color: t.outline),
          ),
          child: Table(
            columnWidths: const {
              0: FixedColumnWidth(34),
              1: FlexColumnWidth(),
              2: FixedColumnWidth(40),
              3: FixedColumnWidth(30),
              4: FixedColumnWidth(30),
              5: FixedColumnWidth(30),
              6: FixedColumnWidth(34),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  cell('#', style: head),
                  cell(l.liveStatsPlayerCol, style: head),
                  cell(l.liveStatsMinCol, style: head, align: TextAlign.end),
                  cell(l.liveStatsGoalsCol, style: head, align: TextAlign.end),
                  cell(
                    l.liveStatsAssistsCol,
                    style: head,
                    align: TextAlign.end,
                  ),
                  cell(l.liveStatsCardsCol, style: head, align: TextAlign.end),
                  cell(
                    l.liveStatsInjuriesCol,
                    style: head,
                    align: TextAlign.end,
                  ),
                ],
              ),
              for (final p in players)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: cell('${p.number}'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: BqSpace.sm),
                      child: Text(
                        p.player.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.sentOff ? t.textMuted : t.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          decoration: p.sentOff
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    cell(
                      '${MinutesCalculator.minutes(p.playedSeconds(nowSecond))}',
                      align: TextAlign.end,
                    ),
                    cell('${goals(p)}', align: TextAlign.end),
                    cell('${assists(p)}', align: TextAlign.end),
                    cell(
                      p.sentOff ? 'R' : '${p.yellowCount}',
                      align: TextAlign.end,
                    ),
                    cell('${injuries(p)}', align: TextAlign.end),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: BqSpace.sm),
        Text(
          l.liveStatsLegend,
          style: TextStyle(fontSize: 12, color: t.textMuted),
        ),
      ],
    );
  }
}
