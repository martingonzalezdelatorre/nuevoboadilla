import 'package:flutter/material.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';

final _lightTokens = BqTokens.light();
final _darkTokens = BqTokens.dark();

/// Tokens del tema; si la pantalla se monta bajo un tema sin ellos (p. ej. en
/// una prueba con `MaterialApp` a secas) usa los del brillo activo.
BqTokens tokensOf(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<BqTokens>() ??
      (theme.brightness == Brightness.dark ? _darkTokens : _lightTokens);
}

/// Estado vacío amable: icono en un círculo suave, mensaje y, si hace falta,
/// una pista y las acciones.
class FriendlyEmpty extends StatelessWidget {
  const FriendlyEmpty({
    super.key,
    required this.icon,
    required this.message,
    this.hint,
    this.actions = const [],
  });

  final IconData icon;
  final String message;
  final String? hint;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: BqSpace.xxl,
        horizontal: BqSpace.lg,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: t.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: t.onBrandSoft),
              ),
              const SizedBox(height: BqSpace.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: t.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              if (hint != null) ...[
                const SizedBox(height: BqSpace.xs),
                Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.textMuted, fontSize: 14),
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: BqSpace.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: BqSpace.sm,
                  runSpacing: BqSpace.sm,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Contenedor de la pulsación suave de los esqueletos de carga.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});
  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: BqMotion.base * 4,
  );

  @override
  void initState() {
    super.initState();
    _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.55,
        end: 1,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// Bloque gris de un esqueleto de carga.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 14, this.radius});
  final double? width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: tokensOf(context).surfaceRaised,
      borderRadius: BorderRadius.circular(radius ?? BqRadius.sm / 2),
    ),
  );
}

/// Esqueleto de una tarjeta de lista (dorsal, dos líneas y un dato a la derecha).
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Container(
      constraints: const BoxConstraints(minHeight: BqTouch.primary),
      padding: const EdgeInsets.all(BqSpace.md),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: const Row(
        children: [
          SkeletonBox(width: 40, height: 40, radius: BqRadius.sm),
          SizedBox(width: BqSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 14),
                SizedBox(height: BqSpace.sm),
                SkeletonBox(width: 80, height: 10),
              ],
            ),
          ),
          SizedBox(width: BqSpace.md),
          SkeletonBox(width: 48, height: 14),
        ],
      ),
    );
  }
}

/// Lista de [count] esqueletos de tarjeta con pulsación suave.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 6});
  final int count;

  @override
  Widget build(BuildContext context) => SkeletonPulse(
    child: Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(height: BqSpace.sm),
          const SkeletonRow(),
        ],
      ],
    ),
  );
}

/// Panel con borde fino, el contenedor de bloques de esta funcionalidad.
class BqPanel extends StatelessWidget {
  const BqPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BqSpace.lg),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.mdAll,
        border: Border.all(color: t.outline),
      ),
      child: child,
    );
  }
}

/// Botón flotante de la acción principal de una pantalla (acento lima), con
/// una sombra suave para separarlo de la lista que pasa por debajo.
class FloatingAction extends StatelessWidget {
  const FloatingAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BqRadius.mdAll,
        boxShadow: [
          BoxShadow(
            color: t.ink.withAlpha(40),
            blurRadius: BqSpace.md,
            offset: const Offset(0, BqSpace.xs),
          ),
        ],
      ),
      child: BqButton(
        label: label,
        icon: icon,
        kind: BqButtonKind.accent,
        onPressed: onPressed,
      ),
    );
  }
}

/// Chip de filtro con zona táctil de 48 dp y colores del sistema de diseño.
class RosterFilterChip extends StatelessWidget {
  const RosterFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: onSelected,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      selectedColor: t.brand,
      backgroundColor: t.surface,
      side: BorderSide(color: selected ? t.brand : t.outline),
      shape: RoundedRectangleBorder(borderRadius: BqRadius.smAll),
      padding: const EdgeInsets.symmetric(
        horizontal: BqSpace.sm,
        vertical: BqSpace.sm,
      ),
      labelStyle: TextStyle(
        color: selected ? t.onBrand : t.text,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
