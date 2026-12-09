import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/presentation/club_crest.dart';
import '../../club/presentation/providers.dart';

/// Pantalla de inicio: cabecera de campo de fútbol y menú principal.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = [
      ('Mi club', Icons.shield, '/club', AppTheme.slate),
      (l.matches, Icons.calendar_month, '/matches', const Color(0xFF4A78A8)),
      (l.matchSingle, Icons.sports_soccer, '/match', AppTheme.pitchDark),
      (l.teams, Icons.groups, '/teams', const Color(0xFFC08A4A)),
      (l.statsTitle, Icons.leaderboard, '/stats', const Color(0xFF7B6BA8)),
      ('Informes', Icons.description, '/reports', const Color(0xFFB5555A)),
      (l.settings, Icons.settings, '/settings', const Color(0xFF6B7785)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _Header(),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, box) {
                    const gap = 12.0;
                    final columns = box.maxWidth >= 600 ? 3 : 2;
                    final width =
                        (box.maxWidth - gap * (columns - 1)) / columns;
                    // El último botón ocupa el hueco que quede en su fila.
                    final rest = items.length % columns;
                    final lastWidth = rest == 0
                        ? width
                        : width + (width + gap) * (columns - rest);
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var i = 0; i < items.length; i++)
                          SizedBox(
                            // Resta mínima para que el redondeo no salte de fila.
                            width:
                                (i == items.length - 1 ? lastWidth : width) -
                                0.01,
                            // Crece si el usuario usa letra grande.
                            height:
                                109 +
                                MediaQuery.textScalerOf(context).scale(19),
                            child: _MenuButton(
                              label: items[i].$1,
                              icon: items[i].$2,
                              color: items[i].$4,
                              onTap: () => context.go(items[i].$3),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = dark ? Color.lerp(color, Colors.white, 0.45)! : color;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tint.withAlpha(32),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 30, color: tint),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final crest = ref.watch(clubCrestProvider).value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: CustomPaint(
        painter: const _PitchPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.appTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      l.homeSubtitle,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
              // El escudo del club, si lo hay, sustituye al balón.
              if (crest != null)
                ClubCrest(bytes: crest, size: 64)
              else
                const Icon(Icons.sports_soccer, color: Colors.white, size: 56),
            ],
          ),
        ),
      ),
    );
  }
}

/// Césped a franjas con las líneas del campo.
class _PitchPainter extends CustomPainter {
  const _PitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const stripes = 8;
    final w = size.width / stripes;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * w, 0, w + 1, size.height),
        Paint()..color = i.isEven ? AppTheme.pitch : AppTheme.pitchDark,
      );
    }
    final line = Paint()
      ..color = Colors.white.withAlpha(80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Centrados en el balón, para no cruzar el título.
    final center = Offset(size.width - 50, size.height / 2);
    canvas
      ..drawRect((Offset.zero & size).deflate(10), line)
      ..drawLine(
        Offset(center.dx, 10),
        Offset(center.dx, size.height - 10),
        line,
      )
      ..drawCircle(center, size.height * 0.28, line);
  }

  @override
  bool shouldRepaint(_PitchPainter oldDelegate) => false;
}
