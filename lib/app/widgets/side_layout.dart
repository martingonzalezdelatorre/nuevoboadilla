import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/responsive/breakpoints.dart';
import '../design/bq_tokens.dart';
import 'page_frame.dart';
import 'side_menu.dart';

/// Marco de tablet, escritorio y web, común a la app y al panel: una tarjeta de
/// menú flotante sobre el fondo y, a su derecha, una barra superior flotante
/// (plegar el menú, entidad, buscador con paleta Ctrl+K y cuenta) sobre el
/// contenido.
class SideLayout extends StatefulWidget {
  const SideLayout({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
    this.footer,
    this.menuTitle = 'Banquillo',
    this.menuSubtitle = '',
    this.entity,
    this.accountLabel = '',
    this.accountRole = '',
    this.onAccount,
    this.onSignOut,
    this.showTopBar = true,
    this.topBarActions = const [],
  });

  final List<SideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Bloque opcional al pie del menú; recibe si el menú está desplegado.
  final Widget Function(bool extended)? footer;
  final Widget child;

  /// Nombre y línea pequeña bajo él en la cabecera del menú (rol o club).
  final String menuTitle;
  final String menuSubtitle;

  /// Selector de entidad o club de la barra superior (una [BarPill]).
  final Widget? entity;

  /// Nombre de quien usa la app: de él salen las iniciales del avatar.
  final String accountLabel;

  /// Rol, en pequeño bajo el nombre en el menú de la cuenta.
  final String accountRole;

  /// «Ajustes» del menú de la cuenta.
  final VoidCallback? onAccount;

  /// «Cerrar sesión» del menú de la cuenta; sin él, la opción no aparece.
  final VoidCallback? onSignOut;

  /// La pantalla del partido en directo necesita todo el alto.
  final bool showTopBar;

  /// Controles a la derecha de la barra superior, junto a la cuenta.
  final List<Widget> topBarActions;

  @override
  State<SideLayout> createState() => _SideLayoutState();
}

class _OpenPaletteIntent extends Intent {
  const _OpenPaletteIntent();
}

class _SideLayoutState extends State<SideLayout> {
  /// Lo que el usuario ha elegido con el botón del menú; si no, según el ancho.
  bool? _extended;

  void _openPalette() => showCommandPalette(
    context,
    destinations: widget.destinations,
    onSelected: widget.onSelected,
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final extended = _extended ?? media.size.width >= kExtendedMenuWidth;
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _OpenPaletteIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _OpenPaletteIntent(),
      },
      child: Actions(
        actions: {
          _OpenPaletteIntent: CallbackAction<_OpenPaletteIntent>(
            onInvoke: (_) {
              _openPalette();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          skipTraversal: true,
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(BqSpace.md),
                child: Row(
                  children: [
                    SideMenu(
                      extended: extended,
                      selectedIndex: widget.selectedIndex,
                      onSelected: widget.onSelected,
                      title: widget.menuTitle,
                      subtitle: widget.menuSubtitle,
                      footer: widget.footer?.call(extended),
                      destinations: widget.destinations,
                    ),
                    const SizedBox(width: BqSpace.md),
                    Expanded(
                      child: Column(
                        children: [
                          if (widget.showTopBar) ...[
                            _TopBar(
                              onMenu: () => setState(() => _extended = !extended),
                              onSearch: _openPalette,
                              extended: extended,
                              entity: widget.entity,
                              accountLabel: widget.accountLabel,
                              accountRole: widget.accountRole,
                              onAccount: widget.onAccount,
                              onSignOut: widget.onSignOut,
                              actions: widget.topBarActions,
                            ),
                            const SizedBox(height: BqSpace.md),
                          ],
                          Expanded(
                            // Las pantallas miden el sitio que les queda.
                            child: LayoutBuilder(
                              builder: (_, box) => MediaQuery(
                                data: media.copyWith(
                                  size: box.biggest,
                                  padding: EdgeInsets.zero,
                                  viewPadding: EdgeInsets.zero,
                                ),
                                child: widget.child,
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
      ),
    );
  }
}

/// Píldora de la barra superior: superficie con borde fino y radio completo.
class BarPill extends StatelessWidget {
  const BarPill({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: BqSpace.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  static const double height = 44;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Material(
      color: t.surface,
      shape: StadiumBorder(side: BorderSide(color: t.outline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Contenido de la píldora de entidad: etiqueta pequeña, nombre y, si se puede
/// elegir otra, el chevron.
class EntityLabel extends StatelessWidget {
  const EntityLabel({
    super.key,
    required this.name,
    this.caption = 'ENTIDAD',
    this.chevron = false,
  });

  final String name;
  final String caption;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                caption,
                maxLines: 1,
                style: TextStyle(
                  color: t.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  height: 1.1,
                ),
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: t.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        if (chevron) ...[
          const SizedBox(width: BqSpace.xs),
          Icon(Icons.unfold_more, size: 18, color: t.textMuted),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onMenu,
    required this.onSearch,
    required this.extended,
    required this.entity,
    required this.accountLabel,
    required this.accountRole,
    required this.onAccount,
    required this.onSignOut,
    required this.actions,
  });

  final VoidCallback onMenu;
  final VoidCallback onSearch;
  final bool extended;
  final Widget? entity;
  final String accountLabel;
  final String accountRole;
  final VoidCallback? onAccount;
  final VoidCallback? onSignOut;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return LayoutBuilder(
      builder: (context, box) {
        // Con poco ancho, la cuenta se queda en el avatar.
        final slim = box.maxWidth < 760;
        return Row(
          children: [
            Tooltip(
              message: extended ? 'Plegar el menú' : 'Desplegar el menú',
              child: BarPill(
                onTap: onMenu,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.view_sidebar_outlined,
                  size: 20,
                  color: t.textMuted,
                ),
              ),
            ),
            if (entity != null) ...[
              const SizedBox(width: BqSpace.sm),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: box.maxWidth < 700 ? 150 : 240,
                ),
                child: entity,
              ),
            ],
            const SizedBox(width: BqSpace.sm),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _SearchPill(onTap: onSearch),
                ),
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: BqSpace.sm),
              ...actions,
            ],
            const SizedBox(width: BqSpace.sm),
            _AccountPill(
              label: accountLabel,
              role: accountRole,
              slim: slim,
              onSettings: onAccount,
              onSignOut: onSignOut,
            ),
          ],
        );
      },
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return BarPill(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Icon(Icons.search, size: 20, color: t.textMuted),
            if (box.maxWidth > 70) ...[
              const SizedBox(width: BqSpace.sm),
              Expanded(
                child: Text(
                  'Buscar pantallas y acciones…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.textMuted, fontSize: 14),
                ),
              ),
            ],
            if (box.maxWidth > 280) ...[
              const SizedBox(width: BqSpace.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: BqSpace.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: t.surfaceRaised,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.outline),
                ),
                child: Text(
                  'Ctrl K',
                  style: TextStyle(
                    color: t.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountPill extends StatelessWidget {
  const _AccountPill({
    required this.label,
    required this.role,
    required this.slim,
    required this.onSettings,
    required this.onSignOut,
  });

  final String label;
  final String role;
  final bool slim;
  final VoidCallback? onSettings;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final initials = TeamAvatar.initials(label);
    final avatar = CircleAvatar(
      radius: 15,
      backgroundColor: t.brand,
      foregroundColor: t.onBrand,
      child: Text(
        initials.isEmpty ? 'B' : initials,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
    return PopupMenuButton<String>(
      tooltip: label.isEmpty ? 'Cuenta' : label,
      offset: const Offset(0, BarPill.height + 4),
      color: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BqRadius.mdAll,
        side: BorderSide(color: t.outline),
      ),
      onSelected: (v) => v == 'signout' ? onSignOut?.call() : onSettings?.call(),
      itemBuilder: (context) => [
        if (label.isNotEmpty)
          PopupMenuItem<String>(
            enabled: false,
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (role.isNotEmpty)
                  Text(
                    role,
                    style: TextStyle(color: t.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
        if (label.isNotEmpty) const PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined, size: 20, color: t.textMuted),
              const SizedBox(width: BqSpace.md),
              Text('Ajustes', style: TextStyle(color: t.text)),
            ],
          ),
        ),
        if (onSignOut != null)
          PopupMenuItem<String>(
            value: 'signout',
            child: Row(
              children: [
                Icon(Icons.logout, size: 20, color: t.danger),
                const SizedBox(width: BqSpace.md),
                Text('Cerrar sesión', style: TextStyle(color: t.danger)),
              ],
            ),
          ),
      ],
      child: BarPill(
        padding: EdgeInsets.only(
          left: BqSpace.sm,
          right: slim ? BqSpace.sm : BqSpace.md,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            avatar,
            if (!slim) ...[
              const SizedBox(width: BqSpace.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  label.isEmpty ? 'Cuenta' : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: BqSpace.xs),
              Icon(Icons.expand_more, size: 18, color: t.textMuted),
            ],
          ],
        ),
      ),
    );
  }
}

String _plain(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ü', 'u');

/// Paleta de comandos: diálogo con un campo de búsqueda que filtra las
/// entradas del menú y navega a la elegida (Intro elige la primera).
Future<void> showCommandPalette(
  BuildContext context, {
  required List<SideDestination> destinations,
  required ValueChanged<int> onSelected,
}) async {
  final picked = await showDialog<int>(
    context: context,
    builder: (_) => _CommandPalette(destinations: destinations),
  );
  if (picked != null) onSelected(picked);
}

class _CommandPalette extends StatefulWidget {
  const _CommandPalette({required this.destinations});
  final List<SideDestination> destinations;

  @override
  State<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<_CommandPalette> {
  String _query = '';

  /// Sección de cada entrada (la de su grupo), para mostrarla como etiqueta.
  late final List<String?> _sections = () {
    String? current;
    return [
      for (final d in widget.destinations)
        if (d.pinned)
          null
        else
          current = d.section ?? current,
    ];
  }();

  List<int> get _matches {
    final q = _plain(_query.trim());
    return [
      for (var i = 0; i < widget.destinations.length; i++)
        if (q.isEmpty ||
            _plain(
              '${widget.destinations[i].label} '
              '${_sections[i] ?? ''} '
              '${widget.destinations[i].subtitle}',
            ).contains(q))
          i,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final matches = _matches;
    return Dialog(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(BqSpace.lg),
      alignment: Alignment.topCenter,
      shape: RoundedRectangleBorder(
        borderRadius: BqRadius.lgAll,
        side: BorderSide(color: t.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(BqSpace.md),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                onSubmitted: (_) {
                  if (matches.isNotEmpty) Navigator.pop(context, matches.first);
                },
                decoration: InputDecoration(
                  hintText: 'Buscar pantallas y acciones…',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: t.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: t.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: t.outline),
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: t.outline),
            Flexible(
              child: matches.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(BqSpace.xl),
                      child: Text(
                        'Sin resultados',
                        style: TextStyle(color: t.textMuted),
                      ),
                    )
                  : ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(BqSpace.sm),
                      children: [
                        for (var n = 0; n < matches.length; n++)
                          _PaletteRow(
                            destination: widget.destinations[matches[n]],
                            section: _sections[matches[n]],
                            highlighted: n == 0,
                            onTap: () => Navigator.pop(context, matches[n]),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.destination,
    required this.section,
    required this.highlighted,
    required this.onTap,
  });

  final SideDestination destination;
  final String? section;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Material(
      color: highlighted ? t.brandSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BqSpace.md,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(
                destination.icon,
                size: 20,
                color: highlighted ? t.brand : t.textMuted,
              ),
              const SizedBox(width: BqSpace.md),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: highlighted ? t.onBrandSoft : t.text,
                    fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (section != null)
                Text(
                  section!,
                  style: TextStyle(color: t.textMuted, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
