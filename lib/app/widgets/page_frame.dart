import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Marco común de las pantallas: fondo de página, columna centrada con ancho
/// máximo, cabecera (título, descripción y acciones) y márgenes que crecen con
/// la pantalla. Lo usan la app y el panel, así todas se ven y se comportan igual.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.tabs,
    this.maxWidth = AppSpace.content,
  });

  final String title;
  final String? subtitle;

  /// Escudo o icono a la izquierda del título.
  final Widget? leading;

  /// Botones junto al título; en pantallas estrechas pasan debajo.
  final List<Widget> actions;

  /// Pestañas bajo la cabecera.
  final Widget? tabs;
  final List<Widget> children;
  final double maxWidth;

  /// Margen horizontal según el ancho disponible.
  static double marginFor(double width) => width >= 1000
      ? 32
      : width >= 600
      ? 24
      : 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.pageColor,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final margin = marginFor(box.maxWidth);
            return ListView(
              padding: EdgeInsets.fromLTRB(margin, margin, margin, 96),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageHeader(
                          title: title,
                          subtitle: subtitle,
                          leading: leading,
                          actions: actions,
                        ),
                        if (tabs != null) ...[
                          const SizedBox(height: AppSpace.gap),
                          tabs!,
                        ],
                        const SizedBox(height: 20),
                        ...children,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Título de pantalla con descripción y acciones a la derecha.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    if (actions.isEmpty) return heading;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        heading,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: actions,
        ),
      ],
    );
  }
}

/// Tarjeta de superficie con borde fino y sombra suave; pulsable si hay [onTap].
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradient,
    this.color,
    this.radius = AppSpace.radius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: theme.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0F0E1A2B),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: gradient != null
            ? Colors.transparent
            : color ?? theme.cardTheme.color,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: shape,
            border: gradient != null
                ? null
                : Border.all(
                    color: theme.isDark ? AppColors.lineDark : AppColors.line,
                  ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Título de un bloque, con un enlace o botón opcional a la derecha.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.icon});
  final String title;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: theme.accent),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Icono sobre un cuadrado de color suave.
class IconChip extends StatelessWidget {
  const IconChip(
    this.icon, {
    super.key,
    this.color = AppColors.greenStrong,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withAlpha(Theme.of(context).isDark ? 46 : 28),
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}

/// Pestañas de pantalla: la elegida en verde y subrayada. Se desplazan si no
/// caben.
class PageTabs extends StatelessWidget {
  const PageTabs({
    super.key,
    required this.labels,
    required this.selected,
    this.onTab,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int>? onTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              selected: i == selected,
              button: true,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () => onTab?.call(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: i == selected
                          ? (theme.isDark ? AppColors.green : AppColors.night)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: i == selected
                            ? Colors.transparent
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: i == selected
                              ? (theme.isDark ? AppColors.night : Colors.white)
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Estado vacío: icono, mensaje y, si hace falta, una acción.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconChip(icon, size: 56, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

/// Círculo con las iniciales de un equipo; el color sale del nombre, así cada
/// equipo se reconoce de un vistazo.
class TeamAvatar extends StatelessWidget {
  const TeamAvatar(this.name, {super.key, this.size = 36, this.onDark = false});
  final String name;
  final double size;

  /// Sobre un fondo oscuro o degradado, en blanco translúcido.
  final bool onDark;

  static const _colors = [
    Color(0xFF2563EB),
    Color(0xFF2E7D5E),
    Color(0xFFD9363E),
    Color(0xFF7C3AED),
    Color(0xFFB7791F),
    Color(0xFF0E7490),
    Color(0xFFBE185D),
    Color(0xFF475569),
  ];

  /// Una o dos iniciales del nombre.
  static String initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final color = _colors[name.runes.fold(0, (a, b) => a + b) % _colors.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark
            ? Colors.white.withAlpha(36)
            : color.withAlpha(Theme.of(context).isDark ? 70 : 30),
        border: Border.all(
          color: onDark ? Colors.white.withAlpha(70) : color.withAlpha(110),
          width: 1.5,
        ),
      ),
      child: Text(
        initials(name),
        style: TextStyle(
          color: onDark ? Colors.white : color,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
    );
  }
}
