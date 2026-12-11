import 'package:flutter/material.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_player_card.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';

/// Ancho máximo de las hojas inferiores (en tablet no se estiran).
const double kLiveSheetMaxWidth = 560;

/// Hoja inferior corta de la pantalla del partido.
Future<T?> showLiveSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final t = context.bq;
  BqHaptics.tap();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: t.surface,
    constraints: const BoxConstraints(maxWidth: kLiveSheetMaxWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(BqRadius.lg)),
    ),
    builder: builder,
  );
}

/// Contenido estándar de una hoja: título y cuerpo con scroll si no cabe.
class LiveSheetBody extends StatelessWidget {
  const LiveSheetBody({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.leading,
  });

  final String title;
  final Widget child;
  final Widget? footer;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BqSpace.lg, 0, BqSpace.lg, BqSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: BqSpace.sm),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: BqSpace.md),
          Flexible(child: SingleChildScrollView(child: child)),
          if (footer != null) ...[const SizedBox(height: BqSpace.md), footer!],
        ],
      ),
    );
  }
}

/// Cuadrícula de jugadores con zonas táctiles de 56 dp.
class LivePlayerGrid extends StatelessWidget {
  const LivePlayerGrid({
    super.key,
    required this.players,
    required this.onPick,
    required this.isOnField,
    this.selectedId,
  });

  final List<LivePlayer> players;
  final ValueChanged<LivePlayer> onPick;
  final bool Function(LivePlayer) isOnField;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    if (players.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: BqSpace.lg),
        child: Text(l.liveNoPlayers, style: TextStyle(color: t.textMuted)),
      );
    }
    final sorted = [...players]..sort((a, b) => a.number.compareTo(b.number));
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth >= 420 ? 3 : 2;
        final w = (box.maxWidth - BqSpace.sm * (cols - 1)) / cols;
        return Wrap(
          spacing: BqSpace.sm,
          runSpacing: BqSpace.sm,
          children: [
            for (final p in sorted)
              SizedBox(
                width: w,
                child: _PlayerChip(
                  player: p,
                  onField: isOnField(p),
                  selected: selectedId == p.matchPlayerId,
                  onTap: () => onPick(p),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.player,
    required this.onField,
    required this.selected,
    required this.onTap,
  });

  final LivePlayer player;
  final bool onField;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final last = player.player.lastName;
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
          onTap: () {
            BqHaptics.tap();
            onTap();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.comfy),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BqSpace.sm,
                vertical: BqSpace.xs,
              ),
              child: Row(
                children: [
                  BqJersey(number: player.number, onField: onField, size: 36),
                  const SizedBox(width: BqSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          player.player.firstName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: t.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (last.isNotEmpty)
                          Text(
                            last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: t.textMuted, fontSize: 12),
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

/// Confirmación corta en una hoja inferior (sustituye a los diálogos).
Future<bool> confirmSheet(
  BuildContext context, {
  required String message,
  required String confirmLabel,
  bool danger = true,
}) async {
  final l = AppLocalizations.of(context);
  final ok = await showLiveSheet<bool>(
    context,
    builder: (c) => LiveSheetBody(
      title: message,
      footer: Row(
        children: [
          Expanded(
            child: BqButton(
              label: l.cancel,
              kind: BqButtonKind.outline,
              onPressed: () => Navigator.pop(c, false),
            ),
          ),
          const SizedBox(width: BqSpace.sm),
          Expanded(
            child: BqButton(
              label: confirmLabel,
              kind: danger ? BqButtonKind.danger : BqButtonKind.primary,
              onPressed: () => Navigator.pop(c, true),
            ),
          ),
        ],
      ),
      child: const SizedBox.shrink(),
    ),
  );
  return ok == true;
}

/// Insignia cuadrada como [BqEventBadge] pero con color e icono propios
/// (goles del rival y en propia puerta).
class LiveBadge extends StatelessWidget {
  const LiveBadge(this.icon, this.color, {super.key, this.size = 26});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(
        icon,
        size: size * 0.72,
        color: dark ? Colors.white : context.bq.ink,
      ),
    );
  }
}
