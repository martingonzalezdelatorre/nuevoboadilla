import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/live_match.dart';
import '../domain/live_repository.dart';
import 'live_match_page.dart' show runLive;
import 'providers.dart';

/// Diálogo con botones grandes para elegir un jugador.
/// Devuelve el matchPlayerId, 0 si se elige la opción "ninguno" o null si se cancela.
Future<int?> pickPlayer(
  BuildContext context, {
  required String title,
  required List<LivePlayer> players,
  String? noneLabel,
}) {
  final l = AppLocalizations.of(context);
  return showDialog<int>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in players)
                SizedBox(
                  width: 150,
                  height: 64,
                  child: FilledButton.tonal(
                    onPressed: () => Navigator.pop(c, p.matchPlayerId),
                    child: Text(
                      '${p.number}  ${p.player.firstName}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (noneLabel != null)
          OutlinedButton(
            onPressed: () => Navigator.pop(c, 0),
            child: Text(noneLabel),
          ),
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
      ],
    ),
  );
}

/// Gol nuestro: goleador entre los del campo y asistencia opcional.
Future<void> registerGoal(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final scorer = await pickPlayer(
    context,
    title: l.pickScorer,
    players: live.onField,
  );
  if (scorer == null || !context.mounted) return;
  final assist = await pickPlayer(
    context,
    title: l.pickAssist,
    players: live.onField.where((p) => p.matchPlayerId != scorer).toList(),
    noneLabel: l.noAssist,
  );
  if (assist == null || !context.mounted) return;
  await runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .addGoal(matchId, scorer, assist == 0 ? null : assist, DateTime.now()),
  );
}

Future<void> registerOpponentGoal(
  BuildContext context,
  WidgetRef ref,
  int matchId,
) {
  return runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .addOpponentGoal(matchId, DateTime.now()),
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
  );
  if (who == null || who == 0 || !context.mounted) return;
  await runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .addOwnGoal(matchId, who, DateTime.now()),
  );
}

/// Tarjeta: primero el tipo (amarilla o roja) y luego el jugador.
Future<void> registerCard(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
) async {
  final l = AppLocalizations.of(context);
  final type = await showDialog<CardType>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.pickCardType),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CardChoice(
            color: Colors.amber,
            label: l.yellowCard,
            onTap: () => Navigator.pop(c, CardType.yellow),
          ),
          const SizedBox(width: 16),
          _CardChoice(
            color: Colors.red,
            label: l.redCard,
            onTap: () => Navigator.pop(c, CardType.red),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
      ],
    ),
  );
  if (type == null || !context.mounted) return;

  // Pueden verla los del campo y los del banquillo (menos los ya expulsados).
  final candidates = [...live.onField, ...live.bench.where((p) => !p.sentOff)];
  final who = await pickPlayer(
    context,
    title: l.pickCardPlayer,
    players: candidates,
  );
  if (who == null || who == 0 || !context.mounted) return;

  CardOutcome? outcome;
  await runLive(context, () async {
    outcome = await ref
        .read(liveRepositoryProvider)
        .addCard(matchId, who, type, DateTime.now());
  });
  if (outcome == CardOutcome.secondYellowRed && context.mounted) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.secondYellowRed)));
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
  );
  if (who == null || who == 0 || !context.mounted) return;
  await runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .addInjury(matchId, who, DateTime.now()),
  );
}

class _CardChoice extends StatelessWidget {
  const _CardChoice({
    required this.color,
    required this.label,
    required this.onTap,
  });
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 88,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
