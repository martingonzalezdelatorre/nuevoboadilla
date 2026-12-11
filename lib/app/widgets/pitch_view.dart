import 'package:flutter/material.dart';

import '../../features/teams/domain/position_group.dart';
import '../design/bq_tokens.dart';

/// Jugador colocado en el campo táctico.
class PitchPlayer {
  const PitchPlayer({
    required this.number,
    required this.name,
    this.position,
    this.highlight = false,
    this.selected = false,
    this.caption,
    this.onTap,
  });

  final int number;
  final String name;
  final String? position;

  /// Se resalta (p. ej. tiene tarjeta o está seleccionado).
  final bool highlight;

  /// Elegido (p. ej. para un cambio): se dibuja con un halo lima.
  final bool selected;

  /// Texto pequeño bajo el nombre (p. ej. los minutos jugados).
  final String? caption;
  final VoidCallback? onTap;
}

/// Campo de fútbol visto desde arriba con los jugadores repartidos por líneas
/// según su posición (portero abajo, delanteros arriba). No guarda ninguna
/// formación: solo dibuja a quien se le pasa.
class PitchView extends StatelessWidget {
  const PitchView({super.key, required this.players, this.aspectRatio = 0.78});

  final List<PitchPlayer> players;

  /// Ancho entre alto.
  final double aspectRatio;

  /// Alto de cada línea (0 arriba, 1 abajo).
  static const _rows = {
    PositionGroup.goalkeeper: 0.89,
    PositionGroup.defender: 0.68,
    PositionGroup.midfielder: 0.45,
    PositionGroup.none: 0.45,
    PositionGroup.forward: 0.18,
  };

  /// Ancho máximo de la zona táctil de cada jugador; con muchos en una línea
  /// se estrecha para que los nombres no se pisen.
  static const _slotWidth = 72.0;
  static const _slotMin = 44.0;

  /// Reparte a los jugadores por línea y, dentro de ella, de izquierda a
  /// derecha; devuelve cada uno con su posición (x, y) entre 0 y 1.
  static List<(PitchPlayer, Offset)> layout(List<PitchPlayer> players) {
    final out = <(PitchPlayer, Offset)>[];
    for (final group in [
      PositionGroup.goalkeeper,
      PositionGroup.defender,
      PositionGroup.midfielder,
      PositionGroup.forward,
    ]) {
      // «Sin posición» comparte línea con los centrocampistas.
      final row =
          players.where((p) {
            final g = PositionGroup.of(p.position);
            return g == group ||
                (group == PositionGroup.midfielder && g == PositionGroup.none);
          }).toList()..sort((a, b) {
            final s = PositionGroup.sideOf(
              a.position,
            ).compareTo(PositionGroup.sideOf(b.position));
            return s != 0 ? s : a.number.compareTo(b.number);
          });
      for (var i = 0; i < row.length; i++) {
        out.add((row[i], Offset((i + 1) / (row.length + 1), _rows[group]!)));
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final placed = layout(players);
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BqRadius.mdAll,
        child: LayoutBuilder(
          builder: (context, box) {
            final marker = (box.maxWidth / 9).clamp(34.0, 44.0);
            // Jugadores por línea (misma altura), para repartir el ancho.
            final perRow = <double, int>{};
            for (final (_, at) in placed) {
              perRow[at.dy] = (perRow[at.dy] ?? 0) + 1;
            }
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PitchPainter(t.pitch, t.pitchLine),
                  ),
                ),
                for (final (p, at) in placed)
                  ..._slot(p, at, box, marker, perRow[at.dy]!),
              ],
            );
          },
        ),
      ),
    );
  }

  static List<Widget> _slot(
    PitchPlayer p,
    Offset at,
    BoxConstraints box,
    double marker,
    int inRow,
  ) {
    final slot = (box.maxWidth / (inRow + 1)).clamp(_slotMin, _slotWidth);
    return [
      AnimatedPositioned(
        key: ValueKey('${p.number}-${p.name}'),
        duration: BqMotion.base,
        curve: BqMotion.curve,
        left: at.dx * box.maxWidth - slot / 2,
        top: at.dy * box.maxHeight - marker / 2,
        width: slot,
        child: _Marker(player: p, size: marker, slot: slot),
      ),
    ];
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.player, required this.size, required this.slot});
  final PitchPlayer player;
  final double size;
  final double slot;

  static const _shadow = [Shadow(blurRadius: 3, color: Color(0xCC000000))];

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final selected = player.selected;
    final fill = player.highlight ? t.yellowCard : Colors.white;
    final onFill = player.highlight ? const Color(0xFF16120A) : t.ink;
    final chip = AnimatedContainer(
      duration: BqMotion.fast,
      curve: BqMotion.curve,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(
          color: selected ? t.inkAccent : t.ink.withAlpha(90),
          width: selected ? 4 : 1.5,
        ),
        boxShadow: selected
            ? [BoxShadow(color: t.inkAccent.withAlpha(160), blurRadius: 10)]
            : null,
      ),
      child: Text(
        '${player.number}',
        style: t.number.copyWith(color: onFill, fontSize: size * 0.42),
      ),
    );
    return Semantics(
      label: '${player.number} ${player.name}',
      button: player.onTap != null,
      selected: selected,
      child: InkResponse(
        onTap: player.onTap == null
            ? null
            : () {
                BqHaptics.tap();
                player.onTap!();
              },
        radius: slot / 2,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.6, end: 1),
          duration: BqMotion.base,
          curve: BqMotion.curve,
          builder: (_, v, child) => Transform.scale(
            scale: v,
            child: Opacity(opacity: v, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              chip,
              const SizedBox(height: 3),
              Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  shadows: _shadow,
                ),
              ),
              if (player.caption != null)
                Text(
                  player.caption!,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    shadows: _shadow,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter(this.grass, this.lines);
  final Color grass;
  final Color lines;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = grass);
    // Franjas de césped: una de cada dos, algo más oscura.
    const stripes = 8;
    final shade = Paint()..color = const Color(0x14000000);
    for (var i = 1; i < stripes; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, h / stripes * i, w, h / stripes), shade);
    }
    final line = Paint()
      ..color = lines
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final m = w * 0.04;
    canvas.drawRect(Rect.fromLTRB(m, m, w - m, h - m), line);
    canvas.drawLine(Offset(m, h / 2), Offset(w - m, h / 2), line);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.13, line);
    canvas.drawCircle(Offset(w / 2, h / 2), 2.5, Paint()..color = lines);
    // Áreas.
    final areaW = w * 0.5, areaH = h * 0.14;
    canvas.drawRect(Rect.fromLTWH((w - areaW) / 2, m, areaW, areaH), line);
    canvas.drawRect(
      Rect.fromLTWH((w - areaW) / 2, h - m - areaH, areaW, areaH),
      line,
    );
    final smallW = w * 0.24, smallH = h * 0.06;
    canvas.drawRect(Rect.fromLTWH((w - smallW) / 2, m, smallW, smallH), line);
    canvas.drawRect(
      Rect.fromLTWH((w - smallW) / 2, h - m - smallH, smallW, smallH),
      line,
    );
  }

  @override
  bool shouldRepaint(_PitchPainter old) =>
      old.grass != grass || old.lines != lines;
}
