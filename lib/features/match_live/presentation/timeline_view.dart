import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import 'live_match_page.dart' show runLive;
import 'live_sheets.dart';
import 'providers.dart';

enum _RowAction { edit, delete }

/// Línea de tiempo del partido: lo último arriba. Cada evento lleva su
/// insignia (color + icono); tocar uno abre editar minuto / borrar.
class TimelineView extends ConsumerWidget {
  const TimelineView({super.key, required this.live, required this.matchId});
  final LiveMatch live;
  final int matchId;

  String _name(LivePlayer? p) =>
      p == null ? '?' : '${p.number} ${p.player.fullName}';

  Widget _badge(BuildContext context, EventType type) {
    final t = context.bq;
    return switch (type) {
      EventType.substitution => const BqEventBadge(BqEvent.substitution),
      EventType.goal => const BqEventBadge(BqEvent.goal),
      EventType.yellow => const BqEventBadge(BqEvent.yellowCard),
      EventType.red => const BqEventBadge(BqEvent.redCard),
      EventType.injury => const BqEventBadge(BqEvent.injury),
      // Los goles que suman al rival llevan el color de peligro.
      EventType.opponentGoal => LiveBadge(Icons.sports_soccer, t.danger),
      EventType.ownGoal => LiveBadge(Icons.sports_soccer, t.injured),
    };
  }

  String _text(AppLocalizations l, LiveEvent e) {
    final p1 = live.playerById(e.matchPlayer1Id);
    final p2 = live.playerById(e.matchPlayer2Id);
    return switch (e.type) {
      EventType.substitution => l.eventSub(_name(p1), _name(p2)),
      EventType.goal =>
        p2 == null
            ? l.eventGoal(_name(p1))
            : l.eventGoalAssist(_name(p1), _name(p2)),
      EventType.opponentGoal => l.eventOpponentGoal,
      EventType.ownGoal => l.eventOwnGoal(_name(p1)),
      EventType.yellow => l.eventYellow(_name(p1)),
      EventType.red => l.eventRed(_name(p1)),
      EventType.injury => l.eventInjury(_name(p1)),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final events = live.events.reversed.toList();
    if (events.isEmpty) {
      return Center(
        child: Text(l.noEvents, style: TextStyle(color: t.textMuted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: BqSpace.md,
        vertical: BqSpace.sm,
      ),
      itemCount: events.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: t.outline),
      itemBuilder: (context, i) {
        final e = events[i];
        // Editables: todo menos la roja. Borrables: goles y amarillas.
        final editable = e.type != EventType.red;
        final deletable =
            e.type == EventType.goal ||
            e.type == EventType.opponentGoal ||
            e.type == EventType.ownGoal ||
            e.type == EventType.injury ||
            e.type == EventType.yellow;
        return InkWell(
          onTap: editable
              ? () => _actions(context, ref, e, deletable: deletable)
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: BqTouch.comfy),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    live.clock.minuteLabel(e.second, e.period),
                    style: t.number.copyWith(fontSize: 16),
                  ),
                ),
                _badge(context, e.type),
                const SizedBox(width: BqSpace.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: BqSpace.sm),
                    child: Text(
                      _text(l, e),
                      style: TextStyle(
                        color: t.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                if (editable)
                  Icon(Icons.more_horiz, color: t.textMuted, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _actions(
    BuildContext context,
    WidgetRef ref,
    LiveEvent e, {
    required bool deletable,
  }) async {
    final l = AppLocalizations.of(context);
    final choice = await showLiveSheet<_RowAction>(
      context,
      builder: (c) => LiveSheetBody(
        title: _text(l, e),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BqButton(
              label: l.editMinute,
              icon: Icons.edit_outlined,
              kind: BqButtonKind.outline,
              expand: true,
              onPressed: () => Navigator.pop(c, _RowAction.edit),
            ),
            if (deletable) ...[
              const SizedBox(height: BqSpace.sm),
              BqButton(
                label: l.delete,
                icon: Icons.delete_outline,
                kind: BqButtonKind.outline,
                expand: true,
                onPressed: () => Navigator.pop(c, _RowAction.delete),
              ),
            ],
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _RowAction.edit:
        await _editMinute(context, ref, e);
      case _RowAction.delete:
        await _delete(context, ref, e);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, LiveEvent e) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmSheet(
      context,
      message: l.confirmDeleteEvent,
      confirmLabel: l.delete,
    );
    if (!ok || !context.mounted) return;
    await runLive(
      context,
      () => ref
          .read(liveRepositoryProvider)
          .deleteEvent(matchId, e.id, DateTime.now()),
    );
  }

  Future<void> _editMinute(
    BuildContext context,
    WidgetRef ref,
    LiveEvent e,
  ) async {
    final minute = await showLiveSheet<int>(
      context,
      builder: (c) => _MinuteSheet(initial: e.second ~/ 60),
    );
    if (minute == null || !context.mounted) return;
    final repo = ref.read(liveRepositoryProvider);
    await runLive(
      context,
      () => e.type == EventType.substitution
          ? repo.editSubstitutionSecond(
              matchId,
              e.id,
              minute * 60,
              DateTime.now(),
            )
          : repo.editEventSecond(matchId, e.id, minute * 60, DateTime.now()),
    );
  }
}

class _MinuteSheet extends StatefulWidget {
  const _MinuteSheet({required this.initial});
  final int initial;

  @override
  State<_MinuteSheet> createState() => _MinuteSheetState();
}

class _MinuteSheetState extends State<_MinuteSheet> {
  late final TextEditingController _ctrl = TextEditingController(
    text: '${widget.initial}',
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final m = int.tryParse(_ctrl.text);
    if (m != null) Navigator.pop(context, m);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimatedPadding(
      duration: BqMotion.fast,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: LiveSheetBody(
        title: l.editMinute,
        footer: BqButton(
          label: l.save,
          kind: BqButtonKind.primary,
          large: true,
          expand: true,
          onPressed: _save,
        ),
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(labelText: l.minute),
        ),
      ),
    );
  }
}
