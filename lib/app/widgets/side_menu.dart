import 'package:flutter/material.dart';

import '../../features/auth/presentation/login_art.dart';
import '../design/bq_tokens.dart';

/// Una entrada del menú lateral. Las que traen [section] abren un grupo nuevo
/// con ese título; las [pinned] van fijas en el pie de la tarjeta.
class SideDestination {
  const SideDestination({
    required this.label,
    required this.icon,
    required this.selected,
    this.section,
    this.subtitle = '',
    this.pinned = false,
  });

  final String label;
  final IconData icon;
  final IconData selected;
  final String? section;

  /// Frase corta de la entrada; el menú ya no la pinta, pero la paleta de
  /// comandos la usa como ayuda.
  final String subtitle;

  /// Se coloca abajo, separada del resto y siempre visible (Ajustes).
  final bool pinned;
}

/// Menú lateral de tablet, escritorio y web, común a la app y al panel: una
/// tarjeta flotante con la marca arriba, las entradas agrupadas en secciones y
/// las fijas (Ajustes) al pie. Plegado, solo muestra iconos con su rótulo
/// emergente. En móvil se muestra dentro de un cajón ([SideDrawer]).
class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
    this.title = 'Banquillo',
    this.subtitle = '',
    this.footer,
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;
  final String title;

  /// Línea pequeña bajo el nombre: el rol o el club.
  final String subtitle;

  /// Bloque opcional bajo las entradas fijas.
  final Widget? footer;

  static const double extendedWidth = 264;
  static const double compactWidth = 72;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final pad = extended ? BqSpace.md : BqSpace.sm;
    final main = [
      for (var i = 0; i < destinations.length; i++)
        if (!destinations[i].pinned) i,
    ];
    final pinned = [
      for (var i = 0; i < destinations.length; i++)
        if (destinations[i].pinned) i,
    ];

    Widget item(int i) => _Item(
      destination: destinations[i],
      selected: i == selectedIndex,
      extended: extended,
      onTap: () => onSelected(i),
    );

    return Container(
      width: extended ? extendedWidth : compactWidth,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.lgAll,
        border: Border.all(color: t.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad + 4, BqSpace.lg, pad, BqSpace.sm),
              child: _Brand(
                extended: extended,
                title: title,
                subtitle: subtitle,
              ),
            ),
            Expanded(
              // Con muchas entradas o letra grande, el menú se desplaza.
              child: ListView(
                padding: EdgeInsets.fromLTRB(pad, BqSpace.xs, pad, BqSpace.sm),
                children: [
                  for (var n = 0; n < main.length; n++) ...[
                    if (destinations[main[n]].section != null)
                      _SectionLabel(
                        destinations[main[n]].section!,
                        extended: extended,
                        first: n == 0,
                      ),
                    item(main[n]),
                  ],
                ],
              ),
            ),
            if (pinned.isNotEmpty || footer != null) ...[
              Divider(height: 1, color: t.outline),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, BqSpace.sm, pad, pad),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final i in pinned) item(i),
                    ?footer,
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cajón del móvil con la misma estética que el menú de escritorio: la tarjeta
/// del menú sobre el fondo, con las esquinas del lado interior redondeadas.
class SideDrawer extends StatelessWidget {
  const SideDrawer({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.title = 'Banquillo',
    this.subtitle = '',
    this.footer,
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String title;
  final String subtitle;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Drawer(
      width: SideMenu.extendedWidth + 2 * BqSpace.md,
      backgroundColor: t.background,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BqSpace.md),
          child: SideMenu(
            extended: true,
            title: title,
            subtitle: subtitle,
            footer: footer,
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelected: (i) {
              Navigator.of(context).pop();
              onSelected(i);
            },
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({
    required this.extended,
    required this.title,
    required this.subtitle,
  });
  final bool extended;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    if (!extended) return const Center(child: BanquilloLogo(size: 36));
    return Row(
      children: [
        const BanquilloLogo(size: 34),
        const SizedBox(width: BqSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: t.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.textMuted, fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.extended, required this.first});
  final String text;
  final bool extended;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    if (!extended) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: BqSpace.sm, horizontal: 12),
        child: first ? null : Divider(height: 1, color: t.outline),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(12, first ? BqSpace.xs : BqSpace.lg, 12, 6),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: t.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final SideDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final color = selected ? t.brand : t.textMuted;
    final icon = Icon(
      selected ? destination.selected : destination.icon,
      color: color,
      size: 20,
    );
    final content = extended
        ? Row(
            children: [
              icon,
              const SizedBox(width: BqSpace.md),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? t.onBrandSoft : t.text,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          )
        : Center(child: icon);
    Widget tile = Material(
      color: selected ? t.brandSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? 12 : 0,
              vertical: 10,
            ),
            child: content,
          ),
        ),
      ),
    );
    if (!extended) {
      tile = Tooltip(message: destination.label, child: tile);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        selected: selected,
        button: true,
        label: destination.label,
        child: tile,
      ),
    );
  }
}

/// Bloque opcional bajo las entradas fijas con el club o la cuenta; en
/// compacto, solo la inicial.
class SideMenuFooter extends StatelessWidget {
  const SideMenuFooter({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.extended,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool extended;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final initial = title.trim().isEmpty
        ? 'B'
        : title.trim().characters.first.toUpperCase();
    final avatar = CircleAvatar(
      radius: 16,
      backgroundColor: t.brand,
      foregroundColor: t.onBrand,
      child: Text(
        initial,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: BqSpace.sm),
      child: Material(
        color: t.surfaceRaised,
        borderRadius: BqRadius.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(extended ? 10 : 8),
            child: extended
                ? Row(
                    children: [
                      avatar,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: t.text,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            if (subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: t.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(child: Tooltip(message: title, child: avatar)),
          ),
        ),
      ),
    );
  }
}
