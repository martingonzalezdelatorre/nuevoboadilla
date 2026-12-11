import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/domain/live_match.dart';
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
  // Hoja inferior corta: el teclado queda justo debajo de los campos.
  final result = await showModalBottomSheet<List<StintEdit>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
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

          final t = c.bq;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                BqSpace.lg,
                0,
                BqSpace.lg,
                BqSpace.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.editMinutesOf(player.player.fullName),
                    style: TextStyle(
                      color: t.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: BqSpace.lg),
                  for (final d in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: BqSpace.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MinuteField(
                              controller: d.enter,
                              label: l.stintEnterField,
                              onChanged: () => setState(() => invalid = false),
                            ),
                          ),
                          const SizedBox(width: BqSpace.sm),
                          Expanded(
                            child: _MinuteField(
                              controller: d.exit,
                              label: l.stintExitField,
                              onChanged: () => setState(() => invalid = false),
                            ),
                          ),
                          IconButton(
                            tooltip: l.removeStint,
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(BqTouch.min),
                            ),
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(BqTouch.min, BqTouch.min),
                      ),
                      onPressed: () => setState(() => drafts.add(_Draft())),
                      icon: const Icon(Icons.add),
                      label: Text(l.addStint),
                    ),
                  ),
                  const SizedBox(height: BqSpace.sm),
                  Text(l.totalMin(total ~/ 60), style: t.timer),
                  AnimatedSize(
                    duration: BqMotion.fast,
                    curve: BqMotion.curve,
                    alignment: Alignment.topCenter,
                    child: invalid
                        ? Padding(
                            padding: const EdgeInsets.only(top: BqSpace.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 20,
                                  color: t.danger,
                                ),
                                const SizedBox(width: BqSpace.sm),
                                Expanded(
                                  child: Text(
                                    l.errInvalidStints,
                                    style: TextStyle(
                                      color: t.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  const SizedBox(height: BqSpace.lg),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: BqButton(
                          label: l.cancel,
                          kind: BqButtonKind.outline,
                          expand: true,
                          onPressed: () => Navigator.pop(c),
                        ),
                      ),
                      const SizedBox(width: BqSpace.md),
                      Expanded(
                        flex: 3,
                        child: BqButton(
                          label: l.save,
                          icon: Icons.check,
                          expand: true,
                          onPressed: save,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
    decoration: InputDecoration(
      labelText: label,
      constraints: const BoxConstraints(minHeight: BqTouch.comfy),
    ),
    onChanged: (_) => onChanged(),
  );
}
