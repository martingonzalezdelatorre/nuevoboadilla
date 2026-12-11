import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import 'event_actions.dart';
import 'live_match_page.dart' show runLive;
import 'live_sheets.dart';
import 'providers.dart';

enum _More { injury, pause, endPeriod, ownGoal, undoSub, endMatch }

/// Barra de acciones al alcance del pulgar, abajo del todo: gol, gol rival,
/// tarjeta, lesión y «más» (reloj y otras). En [vertical] (móvil apaisado) se
/// coloca como columna a un lado.
class LiveActionBar extends ConsumerWidget {
  const LiveActionBar({
    super.key,
    required this.live,
    required this.matchId,
    required this.teamId,
    this.vertical = false,
  });

  final LiveMatch live;
  final int matchId;
  final int teamId;
  final bool vertical;

  DateTime _now() => DateTime.now();

  Future<void> _endPeriod(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(liveRepositoryProvider);
    if (await confirmSheet(
          context,
          message: l.confirmEndPeriod,
          confirmLabel: l.liveEndPeriod,
        ) &&
        context.mounted) {
      BqHaptics.important();
      await runLive(context, () => repo.endPeriod(matchId, _now()));
    }
  }

  Future<void> _endMatch(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(liveRepositoryProvider);
    if (await confirmSheet(
          context,
          message: l.confirmEndMatchLive,
          confirmLabel: l.liveEndMatch,
        ) &&
        context.mounted) {
      BqHaptics.important();
      await runLive(context, () => repo.finishMatch(matchId, _now()));
    }
  }

  Future<void> _more(
    BuildContext context,
    WidgetRef ref, {
    bool withInjury = false,
  }) async {
    final l = AppLocalizations.of(context);
    final phase = live.clock.phase;
    final canPause = phase == ClockPhase.running;
    final canEndPeriod =
        phase == ClockPhase.running || phase == ClockPhase.paused;
    final canUndo = live.events.any((e) => e.type == EventType.substitution);
    final repo = ref.read(liveRepositoryProvider);
    final choice = await showLiveSheet<_More>(
      context,
      builder: (c) {
        Widget tile(
          IconData icon,
          String label,
          _More m, {
          bool danger = false,
        }) => _MoreTile(
          icon: icon,
          label: label,
          danger: danger,
          onTap: () => Navigator.pop(c, m),
        );
        return LiveSheetBody(
          title: l.matchSingle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canPause) tile(Icons.pause, l.livePause, _More.pause),
              if (canEndPeriod)
                tile(Icons.flag_outlined, l.liveEndPeriod, _More.endPeriod),
              tile(Icons.sports_soccer, l.ownGoalBtn, _More.ownGoal),
              if (withInjury) tile(Icons.healing, l.injuryBtn, _More.injury),
              if (canUndo) tile(Icons.undo, l.undoSub, _More.undoSub),
              tile(
                Icons.sports_score,
                l.liveEndMatch,
                _More.endMatch,
                danger: true,
              ),
            ],
          ),
        );
      },
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _More.injury:
        await registerInjury(context, ref, live, matchId);
      case _More.pause:
        await runLive(context, () => repo.pause(matchId, _now()));
      case _More.endPeriod:
        await _endPeriod(context, ref);
      case _More.ownGoal:
        await registerOwnGoal(context, ref, live, matchId);
      case _More.undoSub:
        await runLive(
          context,
          () => repo.undoLastSubstitution(matchId, _now()),
        );
      case _More.endMatch:
        await _endMatch(context, ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final repo = ref.read(liveRepositoryProvider);
    final clock = live.clock;

    final List<Widget> children;
    switch (clock.phase) {
      case ClockPhase.notStarted:
        children = [
          BqButton(
            label: l.liveStartMatch,
            icon: Icons.play_arrow,
            kind: BqButtonKind.accent,
            large: true,
            expand: true,
            onPressed: () => runLive(context, () async {
              await repo.startMatch(matchId, _now());
            }),
          ),
          // Si la preparación no está lista, permite volver a editarla.
          BqButton(
            label: l.prepareMatch,
            kind: BqButtonKind.outline,
            expand: true,
            onPressed: () => context.go('/teams/$teamId/matches/$matchId'),
          ),
        ];
      case ClockPhase.finished:
        children = [
          BqButton(
            label: l.viewSummary,
            icon: Icons.summarize,
            kind: BqButtonKind.accent,
            large: true,
            expand: true,
            onPressed: () =>
                context.go('/teams/$teamId/matches/$matchId/summary'),
          ),
        ];
      case ClockPhase.running:
      case ClockPhase.paused:
      case ClockPhase.betweenPeriods:
        // Reanudar / siguiente parte: primer botón de la fila, en lima, para
        // no quitar alto al campo.
        _ActionButton? primary;
        if (clock.phase == ClockPhase.paused) {
          primary = _ActionButton(
            flex: 4,
            label: l.liveResume,
            kind: _ActionKind.accent,
            leading: Icon(Icons.play_arrow, size: 28, color: t.onAccent),
            onTap: () => runLive(context, () => repo.resume(matchId, _now())),
          );
        } else if (clock.phase == ClockPhase.betweenPeriods &&
            clock.hasNextPeriod) {
          primary = _ActionButton(
            flex: 4,
            label: l.liveStartPeriod(clock.periods.length + 1),
            kind: _ActionKind.accent,
            leading: Icon(Icons.play_arrow, size: 28, color: t.onAccent),
            onTap: () =>
                runLive(context, () => repo.startNextPeriod(matchId, _now())),
          );
        }
        final lead = primary != null;
        children = [
          _EventRow(
            vertical: vertical,
            children: [
              ?primary,
              _ActionButton(
                flex: 3,
                label: l.goalBtn,
                kind: lead ? _ActionKind.plain : _ActionKind.accent,
                leading: Icon(
                  BqEvent.goal.icon,
                  size: 28,
                  color: lead ? t.text : t.onAccent,
                ),
                onTap: () => registerGoal(context, ref, live, matchId),
              ),
              _ActionButton(
                flex: 3,
                label: l.opponentGoalBtn,
                leading: Icon(Icons.sports_soccer, size: 26, color: t.danger),
                onTap: () => registerOpponentGoal(context, ref, matchId),
              ),
              _ActionButton(
                flex: 3,
                label: l.cardBtn,
                leading: const BqEventBadge(BqEvent.yellowCard, size: 26),
                onTap: () => registerCard(context, ref, live, matchId),
              ),
              if (!lead)
                _ActionButton(
                  flex: 3,
                  label: l.injuryBtn,
                  leading: const BqEventBadge(BqEvent.injury, size: 26),
                  onTap: () => registerInjury(context, ref, live, matchId),
                ),
              _ActionButton(
                flex: 2,
                label: l.liveMore,
                leading: Icon(Icons.more_horiz, size: 28, color: t.text),
                onTap: () => _more(context, ref, withInjury: lead),
              ),
            ],
          ),
        ];
    }

    final body = Column(
      mainAxisSize: vertical ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: BqSpace.sm),
          children[i],
        ],
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(
          top: vertical ? BorderSide.none : BorderSide(color: t.outline),
          left: vertical ? BorderSide(color: t.outline) : BorderSide.none,
        ),
      ),
      child: SafeArea(
        top: false,
        left: vertical,
        child: Padding(padding: const EdgeInsets.all(BqSpace.sm), child: body),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.children, required this.vertical});

  final List<Widget> children;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(width: BqSpace.sm, height: BqSpace.sm),
        children[i],
      ],
    ];
    if (vertical) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: spaced,
        ),
      );
    }
    return SizedBox(
      height: BqTouch.primary,
      child: Row(children: spaced),
    );
  }
}

enum _ActionKind { accent, plain }

/// Botón de acción: icono sobre texto, 64 dp de alto.
class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.label,
    required this.leading,
    required this.onTap,
    this.flex = 1,
    this.kind = _ActionKind.plain,
  });

  final String label;
  final Widget leading;
  final VoidCallback onTap;
  final int flex;
  final _ActionKind kind;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final accent = widget.kind == _ActionKind.accent;
    return Expanded(
      flex: widget.flex,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: BqMotion.fast,
        curve: BqMotion.curve,
        child: Material(
          color: accent ? t.accent : t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BqRadius.mdAll,
            side: BorderSide(color: accent ? t.accent : t.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              BqHaptics.action();
              widget.onTap();
            },
            onHighlightChanged: (v) => setState(() => _down = v),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BqSpace.xs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    widget.leading,
                    const SizedBox(height: BqSpace.xs),
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent ? t.onAccent : t.text,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final color = danger ? t.danger : t.text;
    return InkWell(
      borderRadius: BqRadius.mdAll,
      onTap: () {
        BqHaptics.tap();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BqTouch.comfy),
        child: Row(
          children: [
            const SizedBox(width: BqSpace.xs),
            Icon(icon, color: color),
            const SizedBox(width: BqSpace.md),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
