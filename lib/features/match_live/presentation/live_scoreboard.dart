import 'package:flutter/material.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';

/// Marcador y cronómetro fijos arriba del partido en directo. Panel oscuro
/// (como [BqScoreboard]) con la flecha de volver y la parte; en [compact]
/// ocupa menos alto para móviles pequeños.
class LiveScoreboard extends StatelessWidget {
  const LiveScoreboard({
    super.key,
    required this.live,
    required this.now,
    required this.teamName,
    required this.onBack,
    this.compact = false,
  });

  final LiveMatch live;
  final DateTime now;
  final String teamName;
  final VoidCallback onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final clock = live.clock;
    final p = clock.current;

    final String period = switch (clock.phase) {
      ClockPhase.notStarted => l.notStartedHint,
      ClockPhase.running => l.periodLabel(p!.index + 1),
      ClockPhase.paused => '${l.periodLabel(p!.index + 1)} · ${l.statePaused}',
      ClockPhase.betweenPeriods =>
        '${l.periodLabel(p!.index + 1)} · ${l.stateBreak}',
      ClockPhase.finished => l.matchFinishedLabel,
    };
    final running = clock.phase == ClockPhase.running;
    final paused = clock.phase == ClockPhase.paused;

    final home = live.info.isHome;
    final left = home ? teamName : live.info.opponent;
    final right = home ? live.info.opponent : teamName;
    final leftGoals = home ? live.ourScore : live.rivalScore;
    final rightGoals = home ? live.rivalScore : live.ourScore;
    final clockText = clock.clockText(now);
    final rowH = compact ? BqTouch.min - 8 : BqTouch.min;

    final scoreStyle = t.score.copyWith(
      color: t.onInk,
      fontSize: compact ? 40 : 52,
    );
    final clockStyle = t.timer.copyWith(
      color: paused ? t.yellowCard : t.inkAccent,
      fontSize: compact ? 26 : 34,
    );

    return Semantics(
      label: '$left $leftGoals, $right $rightGoals, $clockText',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          BqSpace.xs,
          BqSpace.xs,
          BqSpace.sm,
          compact ? BqSpace.sm : BqSpace.md,
        ),
        decoration: BoxDecoration(
          color: t.ink,
          borderRadius: BqRadius.lgAll,
          border: t.isDark ? Border.all(color: t.outline) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SizedBox(
                  width: rowH,
                  height: rowH,
                  child: IconButton(
                    onPressed: onBack,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    icon: Icon(Icons.arrow_back, color: t.onInk),
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LiveDot(running: running, paused: paused),
                      const SizedBox(width: BqSpace.sm),
                      Flexible(
                        child: Text(
                          period.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.label.copyWith(
                            color: paused ? t.yellowCard : t.onInkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: rowH),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: BqSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _Team(
                      name: left,
                      mine: left == teamName,
                      compact: compact,
                    ),
                  ),
                  Flexible(
                    flex: 2,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedSwitcher(
                            duration: BqMotion.base,
                            switchInCurve: BqMotion.curve,
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: Tween(begin: 0.8, end: 1.0).animate(anim),
                              child: FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                            ),
                            child: Text(
                              '$leftGoals – $rightGoals',
                              key: ValueKey('$leftGoals-$rightGoals'),
                              style: scoreStyle,
                            ),
                          ),
                          const SizedBox(height: BqSpace.xs),
                          Text(clockText, style: clockStyle),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _Team(
                      name: right,
                      mine: right == teamName,
                      compact: compact,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Team extends StatelessWidget {
  const _Team({required this.name, required this.mine, required this.compact});

  final String name;
  final bool mine;
  final bool compact;

  String get _initials {
    final w = name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    if (w.length == 1) return w.first.substring(0, w.first.length.clamp(1, 2));
    return (w[0][0] + w[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final size = compact ? 36.0 : 44.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BqRadius.sm),
            color: mine ? t.inkAccent : Colors.transparent,
            border: Border.all(
              color: mine ? t.inkAccent : t.onInkMuted.withAlpha(110),
              width: 1.5,
            ),
          ),
          child: Text(
            _initials,
            style: TextStyle(
              color: mine ? t.onAccent : t.onInk,
              fontSize: compact ? 13 : 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: BqSpace.xs),
        Text(
          name,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: t.onInk,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Punto de estado: relleno si corre, hueco si no (no solo color).
class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.running, required this.paused});

  final bool running;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final c = running
        ? t.redCard
        : paused
        ? t.yellowCard
        : t.onInkMuted;
    return AnimatedContainer(
      duration: BqMotion.fast,
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: running ? c : Colors.transparent,
        border: Border.all(color: c, width: 2),
      ),
    );
  }
}
