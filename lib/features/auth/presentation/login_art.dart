import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Dibujos del login: escudo de Banquillo y estadio. Van pintados, sin
/// imágenes, para que se vean nítidos en cualquier tamaño.

/// Balón centrado en [center] con radio [r].
void _paintBall(Canvas canvas, Offset center, double r) {
  final rect = Rect.fromCircle(center: center, radius: r);
  canvas.drawCircle(
    center,
    r,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.45),
        radius: 1.1,
        colors: [Colors.white, Color(0xFFB9C4D1)],
      ).createShader(rect),
  );

  Path pentagon(Offset c, double radius, double rotation) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final a = rotation + i * 2 * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  final dark = Paint()..color = AppColors.night;
  final seam = Paint()
    ..color = AppColors.night.withAlpha(150)
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.035;

  canvas
    ..save()
    ..clipPath(Path()..addOval(rect))
    ..drawPath(pentagon(center, r * 0.34, -math.pi / 2), dark);
  for (var i = 0; i < 5; i++) {
    final a = -math.pi / 2 + i * 2 * math.pi / 5;
    final dir = Offset(math.cos(a), math.sin(a));
    canvas
      ..drawLine(center + dir * r * 0.34, center + dir * r * 0.72, seam)
      ..drawPath(
        pentagon(center + dir * r * 0.98, r * 0.28, a + math.pi),
        dark,
      );
  }
  canvas.restore();
}

/// Escudo de Banquillo.
class BanquilloLogo extends StatelessWidget {
  const BanquilloLogo({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * 0.86, size),
    painter: const _ShieldPainter(),
  );
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shield = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.14)
      ..lineTo(w, h * 0.52)
      ..quadraticBezierTo(w * 0.96, h * 0.82, w * 0.5, h)
      ..quadraticBezierTo(w * 0.04, h * 0.82, 0, h * 0.52)
      ..lineTo(0, h * 0.14)
      ..close();
    canvas
      ..save()
      ..clipPath(shield)
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0B3D2A));
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * (0.08 + i * 0.34), 0, w * 0.17, h),
        Paint()..color = AppColors.green,
      );
    }
    canvas
      ..restore()
      ..drawPath(
        shield,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.06,
      );
    _paintBall(canvas, Offset(w * 0.5, h * 0.47), w * 0.28);
  }

  @override
  bool shouldRepaint(_ShieldPainter oldDelegate) => false;
}

/// Estadio de noche con césped y un balón en primer plano.
class StadiumArt extends StatelessWidget {
  const StadiumArt({super.key});

  @override
  Widget build(BuildContext context) => const ClipRect(
    child: CustomPaint(painter: _StadiumPainter(), child: SizedBox.expand()),
  );
}

class _StadiumPainter extends CustomPainter {
  const _StadiumPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.58;

    // Cielo.
    final sky = Rect.fromLTWH(0, 0, w, horizon);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1420), Color(0xFF24508A)],
        ).createShader(sky),
    );

    // Gradas: arco oscuro con el público como puntos.
    final stands = Path()
      ..moveTo(0, h * 0.34)
      ..quadraticBezierTo(w * 0.5, h * 0.46, w, h * 0.30)
      ..lineTo(w, horizon)
      ..lineTo(0, horizon)
      ..close();
    canvas
      ..drawPath(stands, Paint()..color = const Color(0xFF14243A))
      ..save()
      ..clipPath(stands);
    final random = math.Random(7); // semilla fija: no cambia al redibujar
    final crowd = Paint();
    for (var i = 0; i < 700; i++) {
      crowd.color = Colors.white.withAlpha(20 + random.nextInt(60));
      canvas.drawCircle(
        Offset(
          random.nextDouble() * w,
          h * 0.3 + random.nextDouble() * h * 0.3,
        ),
        1.3,
        crowd,
      );
    }
    canvas.restore();

    // Focos.
    for (final focus in [
      Offset(w * 0.16, h * 0.17),
      Offset(w * 0.8, h * 0.12),
    ]) {
      final glow = Rect.fromCircle(center: focus, radius: h * 0.22);
      canvas.drawCircle(
        focus,
        h * 0.22,
        Paint()
          ..shader = RadialGradient(
            colors: [Colors.white.withAlpha(120), Colors.white.withAlpha(0)],
          ).createShader(glow),
      );
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 5; col++) {
          canvas.drawCircle(
            focus + Offset((col - 2) * 9.0, (row - 1) * 9.0),
            3,
            Paint()..color = Colors.white,
          );
        }
      }
    }

    // Césped a franjas en perspectiva.
    final grass = Rect.fromLTWH(0, horizon, w, h - horizon);
    canvas
      ..save()
      ..clipRect(grass)
      ..drawRect(grass, Paint()..color = const Color(0xFF2E7D32));
    const stripes = 9;
    for (var i = 0; i < stripes; i += 2) {
      Offset top(int n) => Offset(w * 0.2 + w * 0.6 * n / stripes, horizon);
      Offset bottom(int n) => Offset(-w * 0.4 + w * 1.8 * n / stripes, h);
      canvas.drawPath(
        Path()
          ..addPolygon([top(i), top(i + 1), bottom(i + 1), bottom(i)], true),
        Paint()..color = const Color(0xFF3A9440),
      );
    }
    canvas
      ..drawRect(
        grass,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withAlpha(0), Colors.black.withAlpha(140)],
          ).createShader(grass),
      )
      ..restore();

    // Balón.
    final r = math.min(w * 0.22, h * 0.17);
    final center = Offset(w * 0.4, h * 0.8);
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, r * 0.95),
        width: r * 2,
        height: r * 0.4,
      ),
      Paint()..color = Colors.black.withAlpha(90),
    );
    _paintBall(canvas, center, r);
  }

  @override
  bool shouldRepaint(_StadiumPainter oldDelegate) => false;
}
