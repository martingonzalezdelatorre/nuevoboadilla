import 'package:flutter/material.dart';

import '../../features/auth/presentation/login_art.dart';
import '../theme/app_colors.dart';

typedef SideDestination = ({String label, IconData icon, IconData selected});

/// Menú lateral azul noche de tablet, escritorio y web, común a la app y al
/// panel. Completo en pantallas anchas y compacto en las demás.
class SideMenu extends StatelessWidget {
  const SideMenu({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.night,
    child: SafeArea(
      right: false,
      child: SizedBox(
        width: extended ? 210 : 96,
        // Con muchas entradas o letra grande, el menú se desplaza.
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          children: [
            const Center(child: BanquilloLogo(size: 48)),
            const SizedBox(height: 6),
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Banquillo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < destinations.length; i++)
              _Item(
                destination: destinations[i],
                selected: i == selectedIndex,
                extended: extended,
                onTap: () => onSelected(i),
              ),
          ],
        ),
      ),
    ),
  );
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
    final color = selected ? Colors.white : const Color(0xFFD5DEE9);
    final icon = Icon(
      selected ? destination.selected : destination.icon,
      color: color,
    );
    final label = Text(
      destination.label,
      maxLines: extended ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: extended ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: extended ? 14 : 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.greenStrong : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: extended
                    ? Row(
                        children: [
                          const SizedBox(width: 4),
                          icon,
                          const SizedBox(width: 12),
                          Expanded(child: label),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [icon, const SizedBox(height: 2), label],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
