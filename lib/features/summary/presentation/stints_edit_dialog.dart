import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import 'package:banquillo_core/banquillo_core.dart';
import '../../match_live/domain/live_repository.dart';
import '../../match_live/presentation/live_match_page.dart' show runLive;
import '../../match_live/presentation/providers.dart';

/// Un tramo en edición: los minutos tal como se ven y, si ya existía, sus
/// segundos originales (para no tocarlos si el campo no se cambia).
class _Draft {
  _Draft({this.stint, this.hidden = false})
    : enter = TextEditingController(
        text: stint == null ? '' : '${stint.enter ~/ 60}',
      ),
      exit = TextEditingController(
        text: stint == null ? '' : '${(stint.exit ?? stint.enter) ~/ 60}',
      );
  final Stint? stint;

  /// Tramos de duración cero: no se muestran, se conservan tal cual.
  final bool hidden;
  final TextEditingController enter;
  final TextEditingController exit;

  void dispose() {
    enter.dispose();
    exit.dispose();
  }

  /// Segundos de [text]: los originales si no se ha cambiado el minuto.
  int? _seconds(String text, int? original) {
    final m = int.tryParse(text.trim());
    if (m == null) return null;
    if (original != null && m == original ~/ 60) return original;
    return m * 60;
  }

  int? get enterSeconds => _seconds(enter.text, stint?.enter);
  int? get exitSeconds => _seconds(exit.text, stint?.exit ?? stint?.enter);
}

/// Deja corregir a mano los minutos (tramos de entrada y salida) de un jugador
/// en un partido ya jugado.
Future<void> editPlayerMinutes(
  BuildContext context,
  WidgetRef ref, {
  required LiveMatch live,
  required LivePlayer player,
}) async {
  final l = AppLocalizations.of(context);
  final periodSeconds = live.clock.periodSeconds;
  final numPeriods = live.info.config.numPeriods;

  final drafts = [
    for (final st in player.stints)
      // Misma regla que el resumen: los tramos de duración cero no cuentan.
      _Draft(
        stint: st,
        hidden:
            st.exit != null && st.exit! <= st.enter && player.stints.length > 1,
      ),
  ];

  final removed = <_Draft>[];
  final result = await showDialog<List<StintEdit>>(
    context: context,
    builder: (c) {
      var invalid = false;
      return StatefulBuilder(
        builder: (c, setState) {
          final shown = drafts.where((d) => !d.hidden).toList();

          // Suma en minutos de lo que hay escrito.
          var total = 0;
          for (final d in shown) {
            final e = d.enterSeconds, x = d.exitSeconds;
            if (e != null && x != null) total += math.max(0, x - e);
          }

          void save() {
            final edits = <StintEdit>[];
            for (final d in drafts) {
              final e = d.enterSeconds, x = d.exitSeconds;
              if (d.hidden) {
                edits.add((
                  id: d.stint!.id,
                  period: d.stint!.period,
                  enter: d.stint!.enter,
                  exit: d.stint!.exit ?? d.stint!.enter,
                ));
                continue;
              }
              if (e == null || x == null || x <= e) {
                setState(() => invalid = true);
                return;
              }
              edits.add((
                id: d.stint?.id,
                // Un tramo nuevo pertenece a la parte donde entra.
                period:
                    d.stint?.period ??
                    math.min(numPeriods - 1, e ~/ periodSeconds),
                enter: e,
                exit: x,
              ));
            }
            Navigator.pop(c, edits);
          }

          return AlertDialog(
            title: Text(l.editMinutesOf(player.player.fullName)),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final d in shown)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MinuteField(
                                controller: d.enter,
                                label: l.stintEnterField,
                                onChanged: () =>
                                    setState(() => invalid = false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MinuteField(
                                controller: d.exit,
                                label: l.stintExitField,
                                onChanged: () =>
                                    setState(() => invalid = false),
                              ),
                            ),
                            IconButton(
                              tooltip: l.removeStint,
                              icon: const Icon(Icons.delete_outline),
                              // Sigue montado este fotograma: se libera al cerrar.
                              onPressed: () => setState(() {
                                drafts.remove(d);
                                removed.add(d);
                              }),
                            ),
                          ],
                        ),
                      ),
                    TextButton.icon(
                      onPressed: () => setState(() => drafts.add(_Draft())),
                      icon: const Icon(Icons.add),
                      label: Text(l.addStint),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.totalMin(total ~/ 60),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (invalid)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l.errInvalidStints,
                          style: TextStyle(
                            color: Theme.of(c).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(l.cancel),
              ),
              FilledButton(onPressed: save, child: Text(l.save)),
            ],
          );
        },
      );
    },
  );

  // El diálogo se cierra con sus campos aún en uso por la animación de salida:
  // se liberan en el siguiente fotograma.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    for (final d in [...drafts, ...removed]) {
      d.dispose();
    }
  });

  if (result == null || !context.mounted) return;
  await runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .setPlayerStints(live.info.id!, player.matchPlayerId, result),
  );
}

class _MinuteField extends StatelessWidget {
  const _MinuteField({
    required this.controller,
    required this.label,
    required this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(labelText: label, isDense: true),
    onChanged: (_) => onChanged(),
  );
}
