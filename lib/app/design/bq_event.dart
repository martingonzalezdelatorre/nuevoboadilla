import 'package:flutter/material.dart';

import 'bq_tokens.dart';

/// Tipos de evento del partido. Cada uno combina color e icono con forma
/// distinta, para que no dependa solo del color.
enum BqEvent { goal, yellowCard, redCard, substitution, injury }

extension BqEventStyle on BqEvent {
  IconData get icon => switch (this) {
    BqEvent.goal => Icons.sports_soccer,
    BqEvent.yellowCard => Icons.crop_portrait,
    BqEvent.redCard => Icons.cancel,
    BqEvent.substitution => Icons.swap_vert,
    BqEvent.injury => Icons.healing,
  };

  Color color(BqTokens t) => switch (this) {
    BqEvent.goal => t.goal,
    BqEvent.yellowCard => t.yellowCard,
    BqEvent.redCard => t.redCard,
    BqEvent.substitution => t.substitution,
    BqEvent.injury => t.injured,
  };
}

/// Insignia de evento: cuadrado de color con el icono dentro. La forma del
/// icono distingue el evento aunque no se vea el color.
class BqEventBadge extends StatelessWidget {
  const BqEventBadge(this.event, {super.key, this.size = 26});

  final BqEvent event;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final c = event.color(t);
    final dark = ThemeData.estimateBrightnessForColor(c) == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(
        event.icon,
        size: size * 0.72,
        color: dark ? Colors.white : const Color(0xFF16120A),
      ),
    );
  }
}
