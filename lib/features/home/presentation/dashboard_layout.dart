import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/pitch_lines.dart';
import '../../club/presentation/club_overview.dart';
import '../../match_setup/presentation/matches_layout.dart';

/// Un acceso rápido de la portada.
typedef QuickLink = ({String label, IconData icon, VoidCallback onTap});

/// Portada, igual en la app y en el panel: próximo partido destacado, cifras,
/// accesos rápidos y las listas de partidos.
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
  Widget build(BuildContext context) => PageFrame(
    title: title,
    subtitle: _greeting(DateTime.now()),
    leading: leading,
    actions: [?action],
    children: [
      LayoutBuilder(builder: (context, box) => _content(context, box.maxWidth)),
    ],
  );

  static String _greeting(DateTime now) {
    final hello = now.hour < 6
        ? 'Buenas noches'
        : now.hour < 14
        ? 'Buenos días'
        : now.hour < 21
        ? 'Buenas tardes'
        : 'Buenas noches';
    return '$hello · así va la temporada';
  }

  Widget _content(BuildContext context, double width) {
    const gap = SizedBox(height: 16, width: 16);
    final next = DashboardMatches(
      title: 'Próximos partidos',
      icon: Icons.event_outlined,
      matches: upcoming,
      empty: 'No hay partidos programados.',
      onAll: onAllMatches,
    );
    final last = DashboardMatches(
      title: 'Últimos resultados',
      icon: Icons.flag_outlined,
      showForm: true,
      matches: results,
      empty: 'Todavía no hay partidos terminados.',
      onAll: onAllMatches,
    );
    // En el móvil los accesos son la navegación principal: van arriba. Con
    // el menú lateral a la vista (tablet y escritorio) sobran.
    final phone = width < 700;
    final shortcuts = _QuickLinks(links);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (live != null) ...[live!, gap],
        _NextMatchHero(upcoming.firstOrNull),
        gap,
        if (phone) ...[shortcuts, gap],
        StatRow(stats),
        gap,
        if (width >= 860)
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
        if (extra.isNotEmpty) ...[gap, ...extra],
      ],
    );
  }
}

/// Tarjeta de «día de partido»: los dos equipos frente a frente, la hora en
/// grande, la cuenta atrás y el campo de fondo.
class _NextMatchHero extends StatelessWidget {
  const _NextMatchHero(this.match);
  final MatchItem? match;

  static const _soft = Color(0xFF9FB3C8);

  @override
  Widget build(BuildContext context) {
    final m = match;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.night,
        borderRadius: BorderRadius.circular(AppSpace.radius + 6),
        border: Border.all(color: Colors.white.withAlpha(18)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: PitchLinesPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: LayoutBuilder(
              builder: (context, box) => m == null
                  ? const _NoMatch()
                  : _body(context, m, box.maxWidth),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, MatchItem m, double width) {
    final big = width >= 620;
    final crest = big ? 76.0 : 54.0;
    Widget side(String name, String tag, {bool us = false}) => Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: us ? AppColors.green : Colors.white.withAlpha(50),
                width: 2,
              ),
            ),
            child: TeamAvatar(name, size: crest, onDark: true),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: big ? 20 : 15,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tag,
            style: const TextStyle(
              color: _soft,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );

    final center = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat('EEE d MMM', 'es').format(m.date).toUpperCase(),
          style: const TextStyle(
            color: AppColors.green,
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          DateFormat('HH:mm').format(m.date),
          style: TextStyle(
            color: Colors.white,
            fontSize: big ? 46 : 32,
            height: 1.05,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withAlpha(60)),
            borderRadius: BorderRadius.circular(99),
          ),
          child: const Text(
            'VS',
            style: TextStyle(
              color: _soft,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.6,
            ),
          ),
        ),
      ],
    );

    final left = m.isHome ? m.team : m.opponent;
    final right = m.isHome ? m.opponent : m.team;
    final comp = (m.competition ?? '').isEmpty
        ? null
        : m.competition!.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'PRÓXIMO PARTIDO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
            if (comp != null) ...[
              const Spacer(),
              Flexible(
                child: Text(
                  comp,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _soft,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            side(left, m.isHome ? 'LOCAL' : 'VISITANTE', us: m.isHome),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: big ? 24 : 6),
              child: center,
            ),
            side(right, m.isHome ? 'VISITANTE' : 'LOCAL', us: !m.isHome),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 14,
          spacing: 16,
          children: [
            _Countdown(m.date),
            if (m.onTap != null)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.night,
                  minimumSize: const Size(64, 48),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
                onPressed: m.onTap,
                icon: const Icon(Icons.arrow_forward, size: 18),
                iconAlignment: IconAlignment.end,
                label: const Text('Preparar partido'),
              ),
          ],
        ),
      ],
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'SIN PARTIDOS PROGRAMADOS',
        style: TextStyle(
          color: AppColors.green,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
      SizedBox(height: 10),
      Text(
        'Tu próximo partido aparecerá aquí',
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
          height: 1.15,
        ),
      ),
      SizedBox(height: 8),
      Text(
        'Crea un partido para empezar a registrar tu temporada.',
        style: TextStyle(color: Color(0xFF9FB3C8), fontSize: 15),
      ),
    ],
  );
}

/// Cuenta atrás en tres casillas, como un marcador.
class _Countdown extends StatelessWidget {
  const _Countdown(this.date);
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final left = date.difference(DateTime.now());
    if (left.isNegative) {
      return const Text(
        'PENDIENTE DE JUGAR',
        style: TextStyle(
          color: Color(0xFF9FB3C8),
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          fontSize: 12,
        ),
      );
    }
    Widget cell(int value, String label) => Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(22)),
      ),
      child: Column(
        children: [
          Text(
            value.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              height: 1.1,
              fontWeight: FontWeight.w900,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9FB3C8),
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        cell(left.inDays, 'DÍAS'),
        const SizedBox(width: 8),
        cell(left.inHours % 24, 'HORAS'),
        const SizedBox(width: 8),
        cell(left.inMinutes % 60, 'MIN'),
      ],
    );
  }
}

/// Tarjeta con una lista corta de partidos, con filas tipo entrada.
class DashboardMatches extends StatelessWidget {
  const DashboardMatches({
    super.key,
    required this.title,
    required this.matches,
    this.empty = '',
    this.onAll,
    this.icon,
    this.showForm = false,
  });

  final String title;
  final List<MatchItem> matches;
  final String empty;
  final VoidCallback? onAll;
  final IconData? icon;

  /// Muestra la racha (V/E/D) de los partidos terminados.
  final bool showForm;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
          child: SizedBox(
            height: 40,
            child: SectionHeader(
              title,
              icon: icon,
              trailing: showForm && matches.isNotEmpty
                  ? _Form(matches)
                  : onAll != null && matches.isNotEmpty
                  ? TextButton(onPressed: onAll, child: const Text('Ver todos'))
                  : null,
            ),
          ),
        ),
        if (matches.isEmpty)
          EmptyState(message: empty, icon: Icons.sports_soccer_outlined)
        else
          for (var i = 0; i < matches.length; i++) ...[
            const Divider(height: 1, indent: 18, endIndent: 18),
            _Ticket(matches[i]),
          ],
        const SizedBox(height: 6),
      ],
    ),
  );
}

/// Racha de los últimos resultados, del más antiguo al más reciente.
class _Form extends StatelessWidget {
  const _Form(this.matches);
  final List<MatchItem> matches;

  @override
  Widget build(BuildContext context) {
    final outcomes = [
      for (final m in matches.reversed.take(5)) ?matchOutcome(m),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final o in outcomes)
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(left: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: o.color,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              o.letter,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}

/// Fila de partido con aspecto de entrada: fecha, enfrentamiento y resultado.
class _Ticket extends StatelessWidget {
  const _Ticket(this.m);
  final MatchItem m;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final outcome = matchOutcome(m);
    final live = m.state == MatchState.live;
    final edge = live
        ? AppColors.rose
        : outcome?.color ?? theme.colorScheme.outline;
    final time = DateFormat('HH:mm').format(m.date);

    Widget trailing;
    if (live) {
      trailing = m.badge ?? const _LiveTag();
    } else if (outcome != null) {
      trailing = Text(
        m.score!.replaceAll('-', '–'),
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          color: outcome.color == AppColors.greenStrong
              ? theme.accent
              : outcome.color,
        ),
      );
    } else {
      trailing = Text(
        time,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: muted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    return InkWell(
      onTap: m.onTap,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 4, color: edge),
            const SizedBox(width: 14),
            SizedBox(
              width: 42,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${m.date.day}',
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    DateFormat('MMM', 'es').format(m.date).toUpperCase(),
                    style: TextStyle(
                      color: muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${m.isHome ? m.team : m.opponent}  –  '
                      '${m.isHome ? m.opponent : m.team}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        m.isHome ? 'Local' : 'Visitante',
                        if ((m.competition ?? '').isNotEmpty) m.competition!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            trailing,
            const SizedBox(width: 18),
          ],
        ),
      ),
    );
  }
}

class _LiveTag extends StatelessWidget {
  const _LiveTag();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.rose,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Text(
      'EN VIVO',
      style: TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      ),
    ),
  );
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks(this.links);
  final List<QuickLink> links;

  static const _colors = [
    AppColors.greenStrong,
    AppColors.blue,
    AppColors.rose,
    AppColors.violet,
    AppColors.amber,
    AppColors.teal,
    Color(0xFF64748B),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      // Tres o cuatro por fila, según cuántos haya.
      final per = (links.length == 5 || links.length == 6 ? 3 : 4).clamp(
        1,
        links.length,
      );
      final width = (box.maxWidth - gap * (per - 1)) / per - 0.01;
      final compact = box.maxWidth < 600;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (i, link) in links.indexed)
            SizedBox(
              width: width,
              child: SurfaceCard(
                padding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: compact ? 12 : 16,
                ),
                radius: 18,
                onTap: link.onTap,
                child: Column(
                  children: [
                    IconChip(
                      link.icon,
                      color: _colors[i % _colors.length],
                      size: compact ? 40 : 46,
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        link.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 12 : 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
