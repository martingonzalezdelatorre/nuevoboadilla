import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import 'live_match_page.dart' show runLive;
import 'providers.dart';

/// Línea de tiempo del partido: cambios, goles y tarjetas en orden.
class TimelineView extends ConsumerWidget {
  const TimelineView({super.key, required this.live, required this.matchId});
  final LiveMatch live;
  final int matchId;

  String _name(LivePlayer? p) =>
      p == null ? '?' : '${p.number} ${p.player.fullName}';

  Widget _icon(EventType t) => switch (t) {
    EventType.substitution => const Icon(Icons.swap_horiz),
    EventType.goal => const Icon(Icons.sports_soccer),
    EventType.opponentGoal => const Icon(Icons.sports_soccer_outlined),
    EventType.ownGoal => const Icon(Icons.sports_soccer, color: Colors.orange),
    EventType.yellow => Container(width: 14, height: 20, color: Colors.amber),
    EventType.red => Container(width: 14, height: 20, color: Colors.red),
    EventType.injury => const Icon(Icons.healing, color: Colors.red),
  };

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
    final events = live.events;
    if (events.isEmpty) {
      return Center(child: Text(l.noEvents));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: events.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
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
        return ListTile(
          leading: SizedBox(
            width: 92,
            child: Row(
              children: [
                SizedBox(width: 28, child: Center(child: _icon(e.type))),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    live.clock.minuteLabel(e.second, e.period),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          title: Text(_text(l, e)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editable)
                IconButton(
                  tooltip: l.editMinute,
                  icon: const Icon(Icons.edit),
                  onPressed: () => _editMinute(context, ref, e),
                ),
              if (deletable)
                IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, ref, e),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, LiveEvent e) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.confirmDeleteEvent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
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
    final l = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: '${e.second ~/ 60}');
    final minute = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.editMinute),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l.minute),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final m = int.tryParse(ctrl.text);
              if (m != null) Navigator.pop(c, m);
            },
            child: Text(l.save),
          ),
        ],
      ),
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
