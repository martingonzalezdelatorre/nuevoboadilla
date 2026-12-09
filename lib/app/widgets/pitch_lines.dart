import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Campo de fútbol de fondo: franjas de césped casi invisibles, línea y
/// círculo central y las dos áreas. Es el motivo de las tarjetas destacadas.
class PitchLinesPainter extends CustomPainter {
  const PitchLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripe = Paint()..color = AppColors.green.withAlpha(9);
    const n = 8;
    for (var i = 0; i < n; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(size.width / n * i, 0, size.width / n, size.height),
        stripe,
      );
    }
    final line = Paint()
      ..color = Colors.white.withAlpha(22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final c = Offset(size.width / 2, size.height / 2);
    canvas
      ..drawLine(Offset(c.dx, 0), Offset(c.dx, size.height), line)
      ..drawCircle(c, size.height * 0.34, line)
      ..drawCircle(c, 3, Paint()..color = Colors.white.withAlpha(40));
    final box = size.height * 0.5;
    final boxW = size.width * 0.12;
    canvas
      ..drawRect(Rect.fromLTWH(0, c.dy - box / 2, boxW, box), line)
      ..drawRect(
        Rect.fromLTWH(size.width - boxW, c.dy - box / 2, boxW, box),
        line,
      );
  }

  @override
  bool shouldRepaint(PitchLinesPainter old) => false;
}

/// Tarjeta azul noche con el campo de fondo, para cabeceras destacadas
/// (equipo, partido, resumen). El contenido va en blanco.
class NightCard extends StatelessWidget {
  const NightCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.night,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppSpace.radius + 6),
      border: Border.all(color: Colors.white.withAlpha(18)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 30,
          offset: Offset(0, 14),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: PitchLinesPainter())),
        Padding(padding: padding, child: child),
      ],
    ),
  );
}

/// Anillo verde (o tenue) alrededor de un escudo, como en las alineaciones.
class CrestRing extends StatelessWidget {
  const CrestRing({super.key, required this.child, this.highlight = false});
  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: highlight ? AppColors.green : Colors.white.withAlpha(50),
        width: 2,
      ),
    ),
    child: child,
  );
}
