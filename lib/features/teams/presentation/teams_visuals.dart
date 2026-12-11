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

/// Chapa del equipo: cuadrado de esquinas suaves con sus iniciales y el color
/// de su categoría (el mismo equipo o categoría se reconoce de un vistazo).
class TeamBadge extends StatelessWidget {
  const TeamBadge({
    super.key,
    required this.name,
    this.category = '',
    this.size = 48,
  });

  final String name;
  final String category;
  final double size;

  /// Color de la categoría, siempre de los tokens; neutro si no tiene.
  static Color colorFor(BqTokens t, String category) {
    final key = category.trim().toLowerCase();
    if (key.isEmpty) return t.textMuted;
    final palette = [t.brand, t.goal, t.substitution, t.injured];
    return palette[key.runes.fold<int>(0, (a, b) => a + b) % palette.length];
  }

  /// Dos letras: «Infantil A» → «IA», «Juvenil» → «JU». Se saltan siglas con
  /// punto («C.D.») y las comillas de los nombres de la federación.
  static String initials(String name) {
    final words = name
        .replaceAll(RegExp('[\'"`´‘’“”]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !w.contains('.'))
        .toList();
    if (words.isEmpty) return '?';
    String first(String w) => w.characters.first.toUpperCase();
    if (words.length == 1) {
      return words.first.characters.take(2).toString().toUpperCase();
    }
    final last = words.last;
    return last.characters.length <= 2
        ? first(words.first) + last.characters.take(1).toString().toUpperCase()
        : first(words[0]) + first(words[1]);
  }

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    final color = colorFor(t, category);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withAlpha(t.isDark ? 56 : 28),
        borderRadius: BorderRadius.circular(
          size >= 80 ? BqRadius.md : BqRadius.sm,
        ),
        border: Border.all(
          color: color.withAlpha(t.isDark ? 150 : 120),
          width: 1.5,
        ),
      ),
      child: Text(
        initials(name),
        style: TextStyle(
          color: color,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          height: 1,
        ),
      ),
    );
  }
}

/// Título de sección en mayúsculas, subrayado, con un contador opcional.
class TeamSectionTitle extends StatelessWidget {
  const TeamSectionTitle(this.text, {super.key, this.count});
  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Semantics(
      header: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.only(bottom: BqSpace.xs),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.brand, width: 2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.label.copyWith(
                  color: t.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
            if (count != null)
              Text(
                '$count',
                style: t.label.copyWith(color: t.textMuted, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta pequeña en gris sobre un valor en negrita.
class TeamField extends StatelessWidget {
  const TeamField(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: t.label.copyWith(color: t.textMuted, fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: t.text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Fila «etiqueta ······ valor» con línea fina debajo.
class TeamStatRow extends StatelessWidget {
  const TeamStatRow(this.label, this.value, {super.key, this.last = false});
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = tokensOf(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: t.textMuted, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: t.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
