import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/pitch_lines.dart';
import '../domain/club_summary.dart';

/// Un número destacado del club.
class ClubStat {
  const ClubStat(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final int value;
}

/// Resumen visual de «Mi club», igual en la app y en el panel. No se desplaza
/// por sí mismo: va dentro de la lista de quien lo usa.
class ClubOverview extends StatelessWidget {
  const ClubOverview({
    super.key,
    required this.name,
    required this.crest,
    required this.stats,
    required this.categories,
    required this.progress,
    this.action,
  });

  final String name;
  final Widget crest;
  final List<ClubStat> stats;

  /// Equipos por categoría.
  final Map<String, int> categories;
  final List<WeekTally> progress;

  /// Botón junto al nombre (p. ej. editar el club).
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final results = ResultsPanel(progress);
      final donut = _Panel(
        title: 'Equipos por categoría',
        child: _Categories(categories),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(name: name, crest: crest, action: action),
          const SizedBox(height: gap),
          StatRow(stats),
          const SizedBox(height: gap),
          if (box.maxWidth >= 760)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: results),
                const SizedBox(width: gap),
                Expanded(flex: 2, child: donut),
              ],
            )
          else ...[
            results,
            const SizedBox(height: gap),
            donut,
          ],
        ],
      );
    },
  );
}

const _statColors = [
  AppColors.blue,
  AppColors.violet,
  AppColors.amber,
  AppColors.greenStrong,
  AppColors.rose,
  AppColors.teal,
];

/// Números destacados en fila; en estrecho, en varias.
class StatRow extends StatelessWidget {
  const StatRow(this.stats, {super.key});
  final List<ClubStat> stats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final columns = box.maxWidth >= 620
          ? stats.length
          : (stats.length > 4 ? 3 : 2);
      final width = (box.maxWidth - gap * (columns - 1)) / columns - 0.01;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (i, s) in stats.indexed)
            SizedBox(
              width: width,
              child: _StatCard(s, _statColors[i % _statColors.length]),
            ),
        ],
      );
    },
  );
}

/// Evolución de victorias, empates y derrotas.
class ResultsPanel extends StatelessWidget {
  const ResultsPanel(this.progress, {super.key});
  final List<WeekTally> progress;

  @override
  Widget build(BuildContext context) =>
      _Panel(title: 'Resumen de la temporada', child: _Results(progress));
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.crest, this.action});
  final String name;
  final Widget crest;
  final Widget? action;

  @override
  Widget build(BuildContext context) => NightCard(
    padding: const EdgeInsets.all(22),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(235),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.green, width: 2),
              ),
              child: crest,
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CLUB DE FÚTBOL',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ?action,
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.stat, this.color);
  final ClubStat stat;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      radius: 18,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Container(height: 4, color: color),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${stat.value}',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.5,
                              height: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(stat.icon, color: color.withAlpha(150), size: 26),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [SectionHeader(title), const SizedBox(height: 16), child],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 6),
      Flexible(child: Text(label)),
    ],
  );
}

const _winColor = AppColors.green;
const _drawColor = Color(0xFF3B82F6);
const _lossColor = Color(0xFFE5484D);

class _Results extends StatelessWidget {
  const _Results(this.progress);
  final List<WeekTally> progress;

  @override
  Widget build(BuildContext context) {
    if (progress.isEmpty) {
      return const _Empty('Todavía no hay partidos terminados.');
    }
    final last = progress.last;
    final theme = Theme.of(context);
    return Column(
      children: [
        Wrap(
          spacing: 16,
          alignment: WrapAlignment.center,
          children: [
            _Legend(_winColor, 'Victorias ${last.wins}'),
            _Legend(_drawColor, 'Empates ${last.draws}'),
            _Legend(_lossColor, 'Derrotas ${last.losses}'),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 190,
          width: double.infinity,
          child: Semantics(
            label:
                'Evolución: ${last.wins} victorias, ${last.draws} empates y '
                '${last.losses} derrotas',
            child: CustomPaint(
              painter: _LinesPainter(
                progress,
                text: theme.colorScheme.onSurfaceVariant,
                grid: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.data, {required this.text, required this.grid});
  final List<WeekTally> data;
  final Color text;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 28.0, bottom = 22.0, top = 6.0, right = 8.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final highest = [
      for (final w in data) ...[w.wins, w.draws, w.losses],
    ].fold(1, math.max);
    // Cuatro tramos con saltos enteros.
    final step = (highest / 4).ceil();
    final max = step * 4;

    void label(String value, Offset at, {bool center = false}) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(color: text, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        at - Offset(center ? painter.width / 2 : 0, painter.height / 2),
      );
      painter.dispose();
    }

    double x(int i) =>
        left + (data.length == 1 ? width / 2 : width * i / (data.length - 1));
    double y(int v) => top + height * (1 - v / max);

    for (var v = 0; v <= max; v += step) {
      canvas.drawLine(
        Offset(left, y(v)),
        Offset(size.width - right, y(v)),
        Paint()
          ..color = grid
          ..strokeWidth = 1,
      );
      label('$v', Offset(0, y(v)));
    }
    // Como mucho una fecha cada 56 px.
    final every = math.max(1, (data.length / math.max(1, width / 56)).ceil());
    for (var i = 0; i < data.length; i += every) {
      final d = data[i].week;
      label('${d.day}/${d.month}', Offset(x(i), size.height - 8), center: true);
    }

    void series(Color color, int Function(WeekTally) value) {
      final path = Path()..moveTo(x(0), y(value(data[0])));
      for (var i = 1; i < data.length; i++) {
        path.lineTo(x(i), y(value(data[i])));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      for (var i = 0; i < data.length; i++) {
        canvas.drawCircle(
          Offset(x(i), y(value(data[i]))),
          3.5,
          Paint()..color = color,
        );
      }
    }

    series(_lossColor, (w) => w.losses);
    series(_drawColor, (w) => w.draws);
    series(_winColor, (w) => w.wins);
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.data != data || old.text != text || old.grid != grid;
}

const _palette = [
  AppColors.green,
  Color(0xFF3B82F6),
  Color(0xFF1B7F4B),
  Color(0xFFF2A93B),
  Color(0xFF8B5CF6),
  Color(0xFF64748B),
  Color(0xFFE5484D),
  Color(0xFF14B8A6),
];

class _Categories extends StatelessWidget {
  const _Categories(this.categories);
  final Map<String, int> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const _Empty('Todavía no hay equipos.');
    final total = categories.values.fold(0, (a, b) => a + b);
    final names = categories.keys.toList();
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: CustomPaint(
            painter: _DonutPainter(categories.values.toList()),
            child: Center(
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$total',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(total == 1 ? 'Equipo' : 'Equipos'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < names.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: _Legend(
                    _palette[i % _palette.length],
                    '${names[i]}  ${categories[names[i]]}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter(this.values);
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 22.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final total = values.fold(0, (a, b) => a + b);
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = _palette[i % _palette.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.values != values;
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Text(message, textAlign: TextAlign.center),
  );
}
