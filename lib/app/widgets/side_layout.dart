import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import '../theme/app_colors.dart';
import 'page_frame.dart';
import 'side_menu.dart';

/// Marco de tablet, escritorio y web, común a la app y al panel: menú lateral
/// y, a su derecha, una barra superior con el botón del menú (plegarlo o
/// desplegarlo) y la cuenta, sobre el contenido.
class SideLayout extends StatefulWidget {
  const SideLayout({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.footer,
    required this.child,
    this.accountLabel = '',
    this.onAccount,
    this.showTopBar = true,
    this.topBarActions = const [],
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Pie del menú; recibe si el menú está desplegado.
  final Widget Function(bool extended) footer;
  final Widget child;

  /// Nombre de quien usa la app: de él salen las iniciales del avatar.
  final String accountLabel;
  final VoidCallback? onAccount;

  /// La pantalla del partido en directo necesita todo el alto.
  final bool showTopBar;

  /// Controles a la derecha de la barra superior, junto al avatar.
  final List<Widget> topBarActions;

  @override
  State<SideLayout> createState() => _SideLayoutState();
}

class _SideLayoutState extends State<SideLayout> {
  /// Lo que el usuario ha elegido con el botón del menú; si no, según el ancho.
  bool? _extended;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final extended = _extended ?? media.size.width >= kExtendedMenuWidth;
    return Scaffold(
      body: Row(
        children: [
          SideMenu(
            extended: extended,
            selectedIndex: widget.selectedIndex,
            onSelected: widget.onSelected,
            footer: widget.footer(extended),
            destinations: widget.destinations,
          ),
          Expanded(
            child: Column(
              children: [
                if (widget.showTopBar)
                  _TopBar(
                    onMenu: () => setState(() => _extended = !extended),
                    extended: extended,
                    accountLabel: widget.accountLabel,
                    onAccount: widget.onAccount,
                    actions: widget.topBarActions,
                  ),
                Expanded(
                  // Las pantallas miden el sitio que les queda, no la ventana.
                  child: LayoutBuilder(
                    builder: (_, box) => MediaQuery(
                      data: media.copyWith(size: box.biggest),
                      child: widget.child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onMenu,
    required this.extended,
    required this.accountLabel,
    this.onAccount,
    this.actions = const [],
  });

  final List<Widget> actions;
  final VoidCallback onMenu;
  final bool extended;
  final String accountLabel;
  final VoidCallback? onAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = TeamAvatar.initials(accountLabel);
    return Material(
      color: theme.isDark ? AppColors.darkCard : Colors.white,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          bottom: false,
          left: false,
          child: Row(
            children: [
              IconButton(
                tooltip: extended ? 'Plegar el menú' : 'Desplegar el menú',
                onPressed: onMenu,
                icon: const Icon(Icons.menu),
              ),
              const Spacer(),
              ...actions,
              Tooltip(
                message: accountLabel.isEmpty ? 'Cuenta' : accountLabel,
                child: InkResponse(
                  onTap: onAccount,
                  radius: 24,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.night,
                    foregroundColor: Colors.white,
                    child: Text(
                      initials.isEmpty ? 'B' : initials,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
