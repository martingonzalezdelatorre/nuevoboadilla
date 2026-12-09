import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../domain/live_match.dart';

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

    final tiles = [
      (
        'Goles a favor',
        '${live.ourScore}',
        Icons.sports_soccer,
        AppColors.greenStrong,
      ),
      (
        'Goles en contra',
        '${live.rivalScore}',
        Icons.sports_soccer_outlined,
        AppColors.rose,
      ),
      (
        'Amarillas',
        '${_count(EventType.yellow)}',
        Icons.square_rounded,
        AppColors.amber,
      ),
      (
        'Rojas',
        '${_count(EventType.red)}',
        Icons.square_rounded,
        AppColors.rose,
      ),
      (
        'Cambios',
        '${_count(EventType.substitution)}',
        Icons.swap_horiz,
        AppColors.blue,
      ),
      (
        'Lesiones',
        '${_count(EventType.injury)}',
        Icons.healing,
        AppColors.violet,
      ),
    ];
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final head = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
      color: muted,
    );

    Widget cell(String text, {TextStyle? style, TextAlign? align}) => Text(
      text,
      textAlign: align,
      style: style ?? const TextStyle(fontWeight: FontWeight.w700),
    );

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        LayoutBuilder(
          builder: (context, box) {
            const gap = 10.0;
            final columns = box.maxWidth >= 420 ? 3 : 2;
            final width = (box.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final t in tiles)
                  SizedBox(
                    width: width,
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(12),
                      radius: 16,
                      child: Row(
                        children: [
                          IconChip(t.$3, color: t.$4, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.$2,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  t.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          radius: 16,
          child: Table(
            columnWidths: const {
              0: FixedColumnWidth(34),
              1: FlexColumnWidth(),
              2: FixedColumnWidth(40),
              3: FixedColumnWidth(30),
              4: FixedColumnWidth(30),
              5: FixedColumnWidth(30),
              6: FixedColumnWidth(30),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  cell('#', style: head),
                  cell('JUGADOR', style: head),
                  cell('MIN', style: head, align: TextAlign.end),
                  cell('G', style: head, align: TextAlign.end),
                  cell('A', style: head, align: TextAlign.end),
                  cell('TA', style: head, align: TextAlign.end),
                  cell('LES', style: head, align: TextAlign.end),
                ],
              ),
              for (final p in players)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: cell('${p.number}'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        p.player.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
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
        const SizedBox(height: 8),
        Text(
          'MIN minutos jugados · G goles · A asistencias · TA tarjetas '
          '(R = expulsado) · LES lesiones',
          style: TextStyle(fontSize: 12, color: muted),
        ),
      ],
    );
  }
}
