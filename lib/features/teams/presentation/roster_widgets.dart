import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_player_card.dart' show BqJersey;
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/team.dart';
import 'player_form_dialog.dart';
import 'providers.dart';
import 'teams_page.dart' show confirmDialog;
import 'teams_visuals.dart';

enum _PlayerAction { edit, toggleActive, delete }

/// Fila de la plantilla: tarjeta del jugador (dorsal, posición, minutos y
/// barra frente al reparto justo) y un menú con las acciones secundarias.
class RosterPlayerTile extends ConsumerWidget {
  const RosterPlayerTile({
    super.key,
    required this.player,
    required this.roster,
    required this.minutes,
    required this.targetMinutes,
    this.duplicateOf,
  });

  final Player player;
  final List<Player> roster;

  /// Minutos acumulados en la temporada.
  final int minutes;

  /// Minutos que le tocarían con un reparto justo.
  final int targetMinutes;

  /// Otro jugador activo con el mismo dorsal (aviso suave).
  final Player? duplicateOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = tokensOf(context);
    final repo = ref.read(teamRepositoryProvider);
    final position = player.position ?? l.noPosition;

    Future<void> onAction(_PlayerAction a) async {
      switch (a) {
        case _PlayerAction.edit:
          await showPlayerForm(
            context,
            teamId: player.teamId,
            player: player,
            roster: roster,
          );
        case _PlayerAction.toggleActive:
          await repo.savePlayer(player.copyWith(active: !player.active));
        case _PlayerAction.delete:
          final ok = await confirmDialog(
            context,
            l.confirmDeletePlayer(player.fullName),
          );
          if (ok) await repo.deletePlayer(player.id!);
      }
    }

    final menu = PopupMenuButton<_PlayerAction>(
      tooltip: l.rosterPlayerActions(player.fullName),
      icon: Icon(Icons.more_vert, color: t.textMuted),
      iconSize: 24,
      constraints: const BoxConstraints(minWidth: 220),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(BqTouch.min),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onSelected: onAction,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _PlayerAction.edit,
          height: BqTouch.min,
          child: _MenuLine(Icons.edit_outlined, l.editPlayer),
        ),
        PopupMenuItem(
          value: _PlayerAction.toggleActive,
          height: BqTouch.min,
          child: _MenuLine(
            player.active
                ? Icons.pause_circle_outline
                : Icons.check_circle_outline,
            player.active ? l.rosterMarkInactive : l.rosterMarkActive,
          ),
        ),
        PopupMenuItem(
          value: _PlayerAction.delete,
          height: BqTouch.min,
          child: _MenuLine(Icons.delete_outline, l.delete, color: t.danger),
        ),
      ],
    );

    final ratio = (targetMinutes <= 0 ? 0.0 : minutes / targetMinutes).clamp(
      0.0,
      1.0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedOpacity(
          duration: BqMotion.base,
          opacity: player.active ? 1 : 0.6,
          child: Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BqRadius.mdAll,
              border: Border.all(color: t.outline),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BqRadius.mdAll,
                onTap: () {
                  BqHaptics.tap();
                  context.go('/teams/${player.teamId}/players/${player.id}');
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: BqTouch.primary),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: BqSpace.md,
                      top: BqSpace.xs,
                      bottom: BqSpace.xs,
                    ),
                    child: Row(
                      children: [
                        BqJersey(
                          number: player.defaultNumber,
                          onField: player.active,
                        ),
                        const SizedBox(width: BqSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                player.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: t.text,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                position.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.label,
                              ),
                              if (!player.active) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.pause_circle_outline,
                                      size: 14,
                                      color: t.textMuted,
                                    ),
                                    const SizedBox(width: BqSpace.xs),
                                    Flexible(
                                      child: Text(
                                        l.inactive,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: t.textMuted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: BqSpace.sm),
                        SizedBox(
                          width: 56,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  l.rosterMinutesMark(minutes),
                                  style: t.number,
                                ),
                              ),
                              const SizedBox(height: BqSpace.sm),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(end: ratio),
                                  duration: BqMotion.base,
                                  curve: BqMotion.curve,
                                  builder: (_, v, _) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 4,
                                    color: t.brand,
                                    backgroundColor: t.surfaceRaised,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        menu,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (duplicateOf != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BqSpace.xs,
              BqSpace.xs,
              BqSpace.xs,
              0,
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 16, color: t.danger),
                const SizedBox(width: BqSpace.xs),
                Expanded(
                  child: Text(
                    l.duplicateNumber(
                      player.defaultNumber,
                      duplicateOf!.fullName,
                    ),
                    style: TextStyle(
                      color: t.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MenuLine extends StatelessWidget {
  const _MenuLine(this.icon, this.label, {this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? tokensOf(context).text;
    return Row(
      children: [
        Icon(icon, size: 22, color: c),
        const SizedBox(width: BqSpace.md),
        Text(
          label,
          style: TextStyle(color: c, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Franja sobre la lista: cuántos minutos corresponden a cada jugador con un
/// reparto justo, que es contra lo que se miden las barras de las tarjetas.
class FairShareStrip extends StatelessWidget {
  const FairShareStrip({super.key, required this.targetMinutes});

  /// 0 si aún no se ha jugado ningún minuto.
  final int targetMinutes;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = tokensOf(context);
    final text = targetMinutes <= 0
        ? l.rosterNoMinutesYet
        : l.rosterFairShare(targetMinutes);
    return Semantics(
      label: '$text ${l.rosterMinutesLegend}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: BqSpace.md,
          vertical: BqSpace.sm,
        ),
        decoration: BoxDecoration(
          color: t.brandSoft,
          borderRadius: BqRadius.smAll,
        ),
        child: Row(
          children: [
            Icon(Icons.balance, size: 20, color: t.onBrandSoft),
            const SizedBox(width: BqSpace.sm),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: t.onBrandSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
