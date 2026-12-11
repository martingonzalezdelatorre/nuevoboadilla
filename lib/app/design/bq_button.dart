import 'package:flutter/material.dart';

import 'bq_tokens.dart';

enum BqButtonKind { primary, accent, tonal, outline, danger }

/// Botón de la app. 56 dp de alto (64 si [large]), pensado para el pulgar;
/// da respuesta háptica al pulsar y se encoge ligeramente mientras se pulsa.
class BqButton extends StatefulWidget {
  const BqButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = BqButtonKind.primary,
    this.large = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BqButtonKind kind;
  final bool large;
  final bool expand;

  @override
  State<BqButton> createState() => _BqButtonState();
}

class _BqButtonState extends State<BqButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final (bg, fg, side) = switch (widget.kind) {
      BqButtonKind.primary => (t.brand, t.onBrand, Colors.transparent),
      BqButtonKind.accent => (t.accent, t.onAccent, Colors.transparent),
      BqButtonKind.tonal => (t.brandSoft, t.onBrandSoft, t.outline),
      BqButtonKind.outline => (t.surface, t.text, t.outline),
      BqButtonKind.danger => (t.danger, Colors.white, Colors.transparent),
    };
    final enabled = widget.onPressed != null;
    final height = widget.large ? BqTouch.primary : BqTouch.comfy;
    final child = AnimatedScale(
      scale: _down ? 0.97 : 1,
      duration: BqMotion.fast,
      curve: BqMotion.curve,
      child: Material(
        color: enabled ? bg : t.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BqRadius.mdAll,
          side: BorderSide(color: side, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled
              ? () {
                  BqHaptics.action();
                  widget.onPressed!();
                }
              : null,
          onHighlightChanged: (v) => setState(() => _down = v),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height, minWidth: height),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BqSpace.xl),
              child: Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      size: widget.large ? 28 : 24,
                      color: enabled ? fg : t.textMuted,
                    ),
                    const SizedBox(width: BqSpace.sm),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: enabled ? fg : t.textMuted,
                        fontSize: widget.large ? 18 : 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return widget.expand
        ? SizedBox(width: double.infinity, child: child)
        : child;
  }
}
