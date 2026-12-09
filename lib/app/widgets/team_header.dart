import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'page_frame.dart';
import 'pitch_lines.dart';

/// Cabecera de un equipo: club, nombre, categoría, temporada y unas cifras.
/// La usan el plantel de la app y el del panel.
class TeamHeaderCard extends StatelessWidget {
  const TeamHeaderCard({
    super.key,
    required this.name,
    this.club,
    this.category = '',
    this.season,
    this.figures = const [],
  });

  final String name;
  final String? club;
  final String category;

  /// Por ejemplo «2025/26».
  final String? season;

  /// Pares (valor, etiqueta) que se ven a la derecha.
  final List<(String, String)> figures;

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(30),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    Widget figure((String, String) f) => Container(
      constraints: const BoxConstraints(minWidth: 92),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            f.$1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1.05,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          Text(
            f.$2.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF9FB3C8),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
    return NightCard(
      padding: const EdgeInsets.all(22),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 16,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CrestRing(
                highlight: true,
                child: TeamAvatar(
                  name.isEmpty ? '?' : name,
                  size: 64,
                  onDark: true,
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (club != null && club!.isNotEmpty)
                      Text(
                        club!.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.green,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                        ),
                      ),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (category.isNotEmpty)
                          chip(Icons.category_outlined, category),
                        if (season != null)
                          chip(
                            Icons.calendar_today_outlined,
                            'Temporada $season',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (figures.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [for (final f in figures) figure(f)],
            ),
        ],
      ),
    );
  }
}
