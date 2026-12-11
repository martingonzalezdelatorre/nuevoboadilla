import 'package:flutter/material.dart';

import 'bq_event.dart';
import 'bq_tokens.dart';

/// Fila de jugador: dorsal, nombre, posición, minutos y barra frente al
/// objetivo de minutos, con insignias de estado (icono + color).
class BqPlayerCard extends StatelessWidget {
  const BqPlayerCard({
    super.key,
    required this.number,
    required this.name,
    required this.position,
    required this.minutes,
    required this.targetMinutes,
    required this.minutesLabel,
    this.badges = const [],
    this.onField = false,
    this.selected = false,
    this.onTap,
  });

  final int number;
  final String name;
  final String position;
  final int minutes;
  final int targetMinutes;

  /// Texto ya localizado, p. ej. «34'».
  final String minutesLabel;
  final List<BqEvent> badges;
  final bool onField;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final ratio = targetMinutes <= 0
        ? 0.0
        : (minutes / targetMinutes).clamp(0.0, 1.0);
    return AnimatedContainer(
      duration: BqMotion.fast,
      curve: BqMotion.curve,
      decoration: BoxDecoration(
        color: selected ? t.brandSoft : t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(
          color: selected ? t.brand : t.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BqRadius.mdAll,
          onTap: onTap == null
              ? null
              : () {
                  BqHaptics.tap();
                  onTap!();
                },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.primary),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BqSpace.md,
                vertical: BqSpace.md,
              ),
              child: Row(
                children: [
                  BqJersey(number: number, onField: onField),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: t.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            for (final b in badges) ...[
                              const SizedBox(width: BqSpace.xs + 2),
                              BqEventBadge(b, size: 18),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(position.toUpperCase(), style: t.label),
                      ],
                    ),
                  ),
                  const SizedBox(width: BqSpace.md),
                  SizedBox(
                    width: 64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(minutesLabel, style: t.number),
                        const SizedBox(height: BqSpace.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: ratio),
                            duration: BqMotion.base,
                            curve: BqMotion.curve,
                            builder: (_, v, _) => LinearProgressIndicator(
                              value: v,
                              minHeight: 4,
                              color: t.brand,
                              backgroundColor: t.surfaceRaised,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dorsal en un cuadrado de esquinas suaves. En el campo se rellena de
/// marca; en el banquillo es un contorno.
class BqJersey extends StatelessWidget {
  const BqJersey({
    super.key,
    required this.number,
    this.onField = false,
    this.size = 40,
  });

  final int number;
  final bool onField;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BqRadius.sm),
        color: onField ? t.brand : Colors.transparent,
        border: Border.all(color: onField ? t.brand : t.outline, width: 1.5),
      ),
      child: Text(
        '$number',
        style: t.number.copyWith(color: onField ? t.onBrand : t.text),
      ),
    );
  }
}
