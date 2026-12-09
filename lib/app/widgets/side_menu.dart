import 'package:flutter/material.dart';

import '../../features/auth/presentation/login_art.dart';
import '../theme/app_colors.dart';

/// Una entrada del menú lateral. Las que traen [section] abren un grupo nuevo
/// con ese título.
class SideDestination {
  const SideDestination({
    required this.label,
    required this.icon,
    required this.selected,
    this.section,
  });

  final String label;
  final IconData icon;
  final IconData selected;
  final String? section;
}

/// Menú lateral azul noche de tablet, escritorio y web, común a la app y al
/// panel. Completo en pantallas anchas y compacto (icono con su rótulo debajo)
/// en las demás.
class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
    this.footer,
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  /// Bloque fijo al pie (club o cuenta).
  final Widget? footer;

  static const double extendedWidth = 256;
  static const double compactWidth = 96;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.night,
    child: SafeArea(
      right: false,
      child: SizedBox(
        width: extended ? extendedWidth : compactWidth,
        child: Column(
          children: [
            Expanded(
              // Con muchas entradas o letra grande, el menú se desplaza.
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  extended ? 14 : 8,
                  20,
                  extended ? 14 : 8,
                  12,
                ),
                children: [
                  _Brand(extended: extended),
                  const SizedBox(height: 26),
                  for (var i = 0; i < destinations.length; i++) ...[
                    if (destinations[i].section != null)
                      _SectionLabel(
                        destinations[i].section!,
                        extended: extended,
                        first: i == 0,
                      ),
                    _Item(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      extended: extended,
                      onTap: () => onSelected(i),
                    ),
                  ],
                ],
              ),
            ),
            if (footer != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  extended ? 14 : 8,
                  0,
                  extended ? 14 : 8,
                  16,
                ),
                child: footer,
              ),
          ],
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});
  final bool extended;

  @override
  Widget build(BuildContext context) {
    if (!extended) return const Center(child: BanquilloLogo(size: 44));
    return const Column(
      children: [
        BanquilloLogo(size: 60),
        SizedBox(height: 8),
        Text(
          'Banquillo',
          maxLines: 1,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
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
    if (!extended) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: first ? 0 : 10, horizontal: 14),
        child: first
            ? null
            : Divider(height: 1, color: Colors.white.withAlpha(22)),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(10, first ? 0 : 20, 10, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFF6F8199),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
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
    final color = selected ? Colors.white : const Color(0xFFA7B5C7);
    final icon = Icon(
      selected ? destination.selected : destination.icon,
      color: color,
      size: 22,
    );
    final content = extended
        ? Row(
            children: [
              icon,
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 3),
              // Una sola línea: si la palabra no cabe, se encoge.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        label: destination.label,
        child: Tooltip(
          message: '',
          waitDuration: const Duration(milliseconds: 300),
          child: Material(
            color: selected ? AppColors.greenStrong : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              hoverColor: Colors.white.withAlpha(12),
              highlightColor: Colors.white.withAlpha(10),
              splashColor: Colors.white.withAlpha(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: extended ? 48 : 58),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: extended ? 14 : 2,
                    vertical: extended ? 0 : 6,
                  ),
                  child: Align(
                    alignment: extended
                        ? Alignment.centerLeft
                        : Alignment.center,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloque al pie del menú con el club o la cuenta; en compacto, solo la inicial.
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
    final initial = title.trim().isEmpty
        ? 'B'
        : title.trim().characters.first.toUpperCase();
    final avatar = CircleAvatar(
      radius: 19,
      backgroundColor: AppColors.greenStrong,
      foregroundColor: Colors.white,
      child: Text(
        initial,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    );
    return Material(
      color: Colors.white.withAlpha(14),
      borderRadius: BorderRadius.circular(16),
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
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF8FA0B5),
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Tooltip(message: title, child: avatar),
                ),
        ),
      ),
    );
  }
}
