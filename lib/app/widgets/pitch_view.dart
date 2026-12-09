import 'package:flutter/material.dart';

import '../../features/teams/domain/position_group.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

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

  /// Elegido (p. ej. para un cambio): se dibuja con un halo verde.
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
    final placed = layout(players);
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
        child: LayoutBuilder(
          builder: (context, box) {
            final marker = (box.maxWidth / 9).clamp(26.0, 40.0);
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _PitchPainter())),
                for (final (p, at) in placed)
                  Positioned(
                    left: at.dx * box.maxWidth - 36,
                    top: at.dy * box.maxHeight - marker / 2,
                    width: 72,
                    child: _Marker(player: p, size: marker),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.player, required this.size});
  final PitchPlayer player;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${player.number} ${player.name}',
    button: player.onTap != null,
    child: InkResponse(
      onTap: player.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: player.highlight ? AppColors.amber : AppColors.night,
              border: Border.all(
                color: player.selected ? AppColors.green : Colors.white,
                width: player.selected ? 4 : 2,
              ),
            ),
            child: Text(
              '${player.number}',
              style: TextStyle(
                color: player.highlight ? AppColors.night : Colors.white,
                fontSize: size * 0.42,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            player.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              shadows: [Shadow(blurRadius: 3, color: Color(0xAA000000))],
            ),
          ),
          if (player.caption != null)
            Text(
              player.caption!,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                shadows: [Shadow(blurRadius: 3, color: Color(0xAA000000))],
              ),
            ),
        ],
      ),
    ),
  );
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // Franjas de césped.
    const stripes = 8;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, h / stripes * i, w, h / stripes + 1),
        Paint()..color = i.isEven ? AppTheme.pitch : AppTheme.pitchDark,
      );
    }
    final line = Paint()
      ..color = Colors.white.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final m = w * 0.04;
    canvas.drawRect(Rect.fromLTRB(m, m, w - m, h - m), line);
    canvas.drawLine(Offset(m, h / 2), Offset(w - m, h / 2), line);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.13, line);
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
  bool shouldRepaint(_PitchPainter old) => false;
}
