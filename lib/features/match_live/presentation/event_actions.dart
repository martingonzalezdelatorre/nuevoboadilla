import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_player_card.dart' show BqJersey;
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import '../domain/live_repository.dart';
import 'live_match_page.dart' show runLive;
import 'live_sheets.dart';
import 'providers.dart';

/// Hoja con botones grandes para elegir un jugador.
/// Devuelve el matchPlayerId, 0 si se elige la opción "ninguno" o null si se
/// cancela.
Future<int?> pickPlayer(
  BuildContext context, {
  required String title,
  required List<LivePlayer> players,
  required LiveMatch live,
  String? noneLabel,
}) {
  return showLiveSheet<int>(
    context,
    builder: (c) => LiveSheetBody(
      title: title,
      footer: noneLabel == null
          ? null
          : BqButton(
              label: noneLabel,
              kind: BqButtonKind.outline,
              expand: true,
              onPressed: () => Navigator.pop(c, 0),
            ),
      child: LivePlayerGrid(
        players: players,
        isOnField: (p) => p.isOnField(live.clock),
        onPick: (p) => Navigator.pop(c, p.matchPlayerId),
      ),
    ),
  );
}

/// Muestra el resultado de un evento y, si se puede borrar, ofrece
/// deshacerlo desde la propia notificación.
Future<void> _doAndConfirm(
  BuildContext context,
  WidgetRef ref,
  int matchId,
  String message,
  Future<void> Function() action, {
  Set<EventType> undoTypes = const {},
}) async {
  final l = AppLocalizations.of(context);
  final repo = ref.read(liveRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  await runLive(context, () async {
    await action();
    ok = true;
  });
  if (!ok) return;
  BqHaptics.important();
  int? eventId;
  if (undoTypes.isNotEmpty) {
    final live = await repo.load(matchId);
    final mine = live.events.where((e) => undoTypes.contains(e.type));
    if (mine.isNotEmpty) {
      eventId = mine.map((e) => e.id).reduce((a, b) => a > b ? a : b);
    }
  }
  if (!context.mounted) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
        action: eventId == null
            ? null
            : SnackBarAction(
                label: l.liveUndo,
                onPressed: () {
                  final id = eventId!;
                  repo
                      .deleteEvent(matchId, id, DateTime.now())
                      .catchError((_) {});
                },
              ),
      ),
    );
}

String _name(LivePlayer? p) =>
    p == null ? '?' : '${p.number} ${p.player.fullName}';

/// Gol nuestro: en una sola hoja, primero el goleador y después la
/// asistencia (con «sin asistencia» a un toque).
Future<void> registerGoal(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final res = await showLiveSheet<(int, int?)>(
    context,
    builder: (c) => _GoalSheet(live: live),
  );
  if (res == null || !context.mounted) return;
  final (scorer, assist) = res;
  await _doAndConfirm(
    context,
    ref,
    matchId,
    assist == null
        ? l.eventGoal(_name(live.playerById(scorer)))
        : l.eventGoalAssist(
            _name(live.playerById(scorer)),
            _name(live.playerById(assist)),
          ),
    () => ref
        .read(liveRepositoryProvider)
        .addGoal(matchId, scorer, assist, DateTime.now()),
    undoTypes: {EventType.goal},
  );
}

class _GoalSheet extends StatefulWidget {
  const _GoalSheet({required this.live});
  final LiveMatch live;

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  LivePlayer? _scorer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final live = widget.live;
    final scorer = _scorer;
    return AnimatedSwitcher(
      duration: BqMotion.base,
      switchInCurve: BqMotion.curve,
      child: scorer == null
          ? LiveSheetBody(
              key: const ValueKey('scorer'),
              title: l.pickScorer,
              leading: const BqEventBadge(BqEvent.goal, size: 32),
              child: LivePlayerGrid(
                players: live.onField,
                isOnField: (_) => true,
                onPick: (p) => setState(() => _scorer = p),
              ),
            )
          : LiveSheetBody(
              key: const ValueKey('assist'),
              title: l.pickAssist,
              leading: BqJersey(number: scorer.number, onField: true, size: 32),
              footer: BqButton(
                label: l.noAssist,
                icon: Icons.check,
                kind: BqButtonKind.primary,
                large: true,
                expand: true,
                onPressed: () =>
                    Navigator.pop(context, (scorer.matchPlayerId, null)),
              ),
              child: LivePlayerGrid(
                players: live.onField
                    .where((p) => p.matchPlayerId != scorer.matchPlayerId)
                    .toList(),
                isOnField: (_) => true,
                onPick: (p) => Navigator.pop(context, (
                  scorer.matchPlayerId,
                  p.matchPlayerId,
                )),
              ),
            ),
    );
  }
}

/// Gol del rival: un solo toque, con deshacer en la notificación.
Future<void> registerOpponentGoal(
  BuildContext context,
  WidgetRef ref,
  int matchId,
) {
  final l = AppLocalizations.of(context);
  return _doAndConfirm(
    context,
    ref,
    matchId,
    l.eventOpponentGoal,
    () => ref
        .read(liveRepositoryProvider)
        .addOpponentGoal(matchId, DateTime.now()),
    undoTypes: {EventType.opponentGoal},
  );
}

/// Gol en propia puerta de uno de los nuestros (suma al rival).
Future<void> registerOwnGoal(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final who = await pickPlayer(
    context,
    title: l.pickOwnGoal,
    players: live.onField,
    live: live,
  );
  if (who == null || who == 0 || !context.mounted) return;
  await _doAndConfirm(
    context,
    ref,
    matchId,
    l.eventOwnGoal(_name(live.playerById(who))),
    () => ref
        .read(liveRepositoryProvider)
        .addOwnGoal(matchId, who, DateTime.now()),
    undoTypes: {EventType.ownGoal},
  );
}

/// Tarjeta: una sola hoja con el tipo arriba (amarilla por defecto) y los
/// jugadores debajo; amarilla = 2 toques.
Future<void> registerCard(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  // Pueden verla los del campo y los del banquillo (menos los ya expulsados).
  final candidates = [...live.onField, ...live.bench.where((p) => !p.sentOff)];
  final res = await showLiveSheet<(CardType, int)>(
    context,
    builder: (c) => _CardSheet(live: live, candidates: candidates),
  );
  if (res == null || !context.mounted) return;
  final (type, who) = res;
  CardOutcome? outcome;
  final repo = ref.read(liveRepositoryProvider);
  final player = live.playerById(who);
  await _doAndConfirm(
    context,
    ref,
    matchId,
    type == CardType.yellow
        ? l.eventYellow(_name(player))
        : l.eventRed(_name(player)),
    () async {
      outcome = await repo.addCard(matchId, who, type, DateTime.now());
    },
    undoTypes: type == CardType.yellow ? {EventType.yellow} : const {},
  );
  if (outcome == CardOutcome.secondYellowRed && context.mounted) {
    BqHaptics.important();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.secondYellowRed)));
  }
}

class _CardSheet extends StatefulWidget {
  const _CardSheet({required this.live, required this.candidates});
  final LiveMatch live;
  final List<LivePlayer> candidates;

  @override
  State<_CardSheet> createState() => _CardSheetState();
}

class _CardSheetState extends State<_CardSheet> {
  CardType _type = CardType.yellow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final live = widget.live;
    return LiveSheetBody(
      title: l.pickCardPlayer,
      leading: BqEventBadge(
        _type == CardType.yellow ? BqEvent.yellowCard : BqEvent.redCard,
        size: 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _TypeChoice(
                  event: BqEvent.yellowCard,
                  label: l.yellowCard,
                  selected: _type == CardType.yellow,
                  onTap: () => setState(() => _type = CardType.yellow),
                ),
              ),
              const SizedBox(width: BqSpace.sm),
              Expanded(
                child: _TypeChoice(
                  event: BqEvent.redCard,
                  label: l.redCard,
                  selected: _type == CardType.red,
                  onTap: () => setState(() => _type = CardType.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: BqSpace.md),
          LivePlayerGrid(
            players: widget.candidates,
            isOnField: (p) => p.isOnField(live.clock),
            onPick: (p) => Navigator.pop(context, (_type, p.matchPlayerId)),
          ),
        ],
      ),
    );
  }
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice({
    required this.event,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final BqEvent event;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BqEventBadge(event, size: 28),
                const SizedBox(width: BqSpace.sm),
                Text(
                  label,
                  style: TextStyle(
                    color: t.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lesión: se elige al jugador (del campo o del banquillo, no expulsado).
Future<void> registerInjury(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final candidates = [...live.onField, ...live.bench.where((p) => !p.sentOff)];
  final who = await pickPlayer(
    context,
    title: l.pickInjuryPlayer,
    players: candidates,
    live: live,
  );
  if (who == null || who == 0 || !context.mounted) return;
  await _doAndConfirm(
    context,
    ref,
    matchId,
    l.eventInjury(_name(live.playerById(who))),
    () => ref
        .read(liveRepositoryProvider)
        .addInjury(matchId, who, DateTime.now()),
    undoTypes: {EventType.injury},
  );
}
