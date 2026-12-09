import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../club/presentation/club_overview.dart';
import '../../match_setup/presentation/matches_layout.dart';

/// Un acceso rápido de la portada.
typedef QuickLink = ({String label, IconData icon, VoidCallback onTap});

/// Portada, igual en la app y en el panel: actividad, partidos y accesos.
class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    super.key,
    required this.title,
    required this.stats,
    required this.upcoming,
    required this.results,
    required this.links,
    this.leading,
    this.action,
    this.live,
    this.onAllMatches,
    this.extra = const [],
  });

  final String title;
  final Widget? leading;

  /// Botón principal junto al título.
  final Widget? action;

  /// Lo que se está jugando ahora; va lo primero.
  final Widget? live;
  final List<ClubStat> stats;
  final List<MatchItem> upcoming;
  final List<MatchItem> results;
  final List<QuickLink> links;
  final VoidCallback? onAllMatches;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.brightness == Brightness.light
          ? AppColors.mist
          : theme.scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: LayoutBuilder(
                  builder: (context, box) => _content(context, box.maxWidth),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double width) {
    const gap = SizedBox(height: 12, width: 12);
    final theme = Theme.of(context);
    final next = DashboardMatches(
      title: 'Próximos partidos',
      matches: upcoming,
      empty: 'No hay partidos programados.',
      onAll: onAllMatches,
    );
    final last = DashboardMatches(
      title: 'Últimos resultados',
      matches: results,
      empty: 'Todavía no hay partidos terminados.',
      onAll: onAllMatches,
    );
    final shortcuts = _QuickLinks(links);
    // En el móvil los accesos son la navegación principal: van arriba.
    final phone = width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, gap],
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Así va la temporada',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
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
        gap,
        if (live != null) ...[live!, gap],
        if (phone) ...[shortcuts, gap],
        StatRow(stats),
        gap,
        if (width >= 760)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: next),
              gap,
              Expanded(child: last),
            ],
          )
        else ...[
          next,
          gap,
          last,
        ],
        if (!phone) ...[gap, shortcuts],
        ...extra,
      ],
    );
  }
}

/// Tarjeta con una lista corta de partidos.
class DashboardMatches extends StatelessWidget {
  const DashboardMatches({
    super.key,
    required this.title,
    required this.matches,
    this.empty = '',
    this.onAll,
  });

  final String title;
  final List<MatchItem> matches;
  final String empty;
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onAll != null && matches.isNotEmpty)
                TextButton(onPressed: onAll, child: const Text('Ver todos'))
              else
                const SizedBox(height: 40),
            ],
          ),
        ),
        if (matches.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(empty),
          )
        else
          for (var i = 0; i < matches.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            MatchRow(matches[i], showDate: true),
          ],
      ],
    ),
  );
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks(this.links);
  final List<QuickLink> links;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final columns = (box.maxWidth / 100).floor().clamp(2, links.length);
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      // El último acceso ocupa el hueco que quede en su fila.
      final rest = links.length % columns;
      final last = rest == 0 ? width : width + (width + gap) * (columns - rest);
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (i, link) in links.indexed)
            SizedBox(
              // Resta mínima para que el redondeo no salte de fila.
              width: (i == links.length - 1 ? last : width) - 0.01,
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: link.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 14,
                    ),
                    child: Column(
                      children: [
                        Icon(link.icon, size: 28, color: AppColors.greenStrong),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            link.label,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
