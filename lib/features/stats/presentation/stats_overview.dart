import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../club/domain/club_summary.dart';
import '../../club/presentation/club_overview.dart';

/// Piezas de «Estadísticas», comunes a la app y al panel.

/// Balance y evolución de los partidos terminados.
class ResultsOverview extends StatelessWidget {
  const ResultsOverview(this.results, {super.key});
  final List<ClubResult> results;

  @override
  Widget build(BuildContext context) {
    final progress = seasonProgress(results);
    final last = progress.isEmpty ? null : progress.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatRow([
          ClubStat(Icons.calendar_month, 'Jugados', results.length),
          ClubStat(Icons.emoji_events, 'Victorias', last?.wins ?? 0),
          ClubStat(Icons.drag_handle, 'Empates', last?.draws ?? 0),
          ClubStat(Icons.trending_down, 'Derrotas', last?.losses ?? 0),
          ClubStat(
            Icons.sports_soccer,
            'A favor',
            results.fold(0, (sum, r) => sum + r.ourScore),
          ),
          ClubStat(
            Icons.shield_outlined,
            'En contra',
            results.fold(0, (sum, r) => sum + r.rivalScore),
          ),
        ]),
        const SizedBox(height: 12),
        ResultsPanel(progress),
      ],
    );
  }
}

/// Botones para elegir de quién se ven las estadísticas.
class TeamSelector<T> extends StatelessWidget {
  const TeamSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          showCheckmark: false,
          selectedColor: AppColors.greenStrong,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w700,
            color: value == selected ? Colors.white : null,
          ),
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

/// Los tres primeros de un apartado (goles, asistencias, minutos…).
class Leaders extends StatelessWidget {
  const Leaders({super.key, required this.groups});

  /// Título de cada apartado y sus filas (nombre, cifra), de más a menos.
  final List<(String, List<(String, int)>)> groups;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final columns = box.maxWidth >= 620 ? groups.length : 1;
      final width = (box.maxWidth - gap * (columns - 1)) / columns - 0.01;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (title, rows) in groups)
            SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      if (rows.isEmpty) const Text('Sin datos todavía.'),
                      for (final (name, value) in rows.take(3))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '$value',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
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
        ],
      );
    },
  );
}
