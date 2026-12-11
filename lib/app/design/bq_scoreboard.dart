import 'package:flutter/material.dart';

import 'bq_tokens.dart';

/// Marcador y cronómetro fijos arriba del partido. Panel oscuro tipo
/// retransmisión: escudo (iniciales) y nombre a cada lado, resultado y reloj
/// al centro.
class BqScoreboard extends StatelessWidget {
  const BqScoreboard({
    super.key,
    required this.home,
    required this.away,
    required this.homeGoals,
    required this.awayGoals,
    required this.clock,
    required this.periodLabel,
    required this.running,
    this.semanticsLabel,
  });

  final String home;
  final String away;
  final int homeGoals;
  final int awayGoals;

  /// Tiempo ya formateado, p. ej. «34:12».
  final String clock;

  /// Texto localizado de la parte, p. ej. «1.ª parte».
  final String periodLabel;
  final bool running;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final onInk = t.score.copyWith(color: t.onInk);
    return Semantics(
      label: semanticsLabel ?? '$home $homeGoals, $away $awayGoals, $clock',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: BqSpace.lg,
          vertical: BqSpace.md,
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LiveDot(running: running),
                const SizedBox(width: BqSpace.sm),
                Text(
                  periodLabel.toUpperCase(),
                  style: t.label.copyWith(color: t.onInkMuted),
                ),
              ],
            ),
            const SizedBox(height: BqSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _Team(name: home)),
                Flexible(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: BqSpace.sm),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$homeGoals  –  $awayGoals', style: onInk),
                          const SizedBox(height: BqSpace.xs),
                          Text(
                            clock,
                            style: t.timer.copyWith(
                              color: t.inkAccent,
                              fontSize: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(child: _Team(name: away)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Team extends StatelessWidget {
  const _Team({required this.name});

  final String name;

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
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BqRadius.sm),
            border: Border.all(color: t.onInkMuted.withAlpha(110), width: 1.5),
          ),
          child: Text(
            _initials,
            style: TextStyle(
              color: t.onInk,
              fontSize: 15,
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
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

/// Punto de estado: relleno si corre, hueco si está parado (no solo color).
class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final c = running ? t.redCard : t.onInkMuted;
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
