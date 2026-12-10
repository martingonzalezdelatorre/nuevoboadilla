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
    leading: leading,
    actions: [?action],
    children: [
      LayoutBuilder(builder: (context, box) => _content(context, box.maxWidth)),
    ],
  );

  Widget _content(BuildContext context, double width) {
    const gap = SizedBox(height: 16, width: 16);
    // En el móvil los accesos son la navegación principal: van arriba, en una
    // sola fila deslizable. Con el menú lateral a la vista sobran.
    final phone = width < 700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (live != null) ...[live!, gap],
        _NextMatchHero(upcoming.firstOrNull),
        if (phone) ...[gap, _QuickLinks(links)],
        gap,
        _StatStrip(stats),
        gap,
        _MatchTabs(
          // Sin próximos, se abre en los resultados.
          upcoming: upcoming,
          results: results,
          onAll: onAllMatches,
        ),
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

/// Cuenta atrás en una línea: «En 3 d 4 h 20 min».
class _Countdown extends StatelessWidget {
  const _Countdown(this.date);
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final left = date.difference(DateTime.now());
    final text = left.isNegative
        ? 'PENDIENTE DE JUGAR'
        : left.inDays > 0
        ? 'En ${left.inDays} d ${left.inHours % 24} h'
        : left.inHours > 0
        ? 'En ${left.inHours} h ${left.inMinutes % 60} min'
        : 'En ${left.inMinutes} min';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.schedule, size: 16, color: Color(0xFF9FB3C8)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF9FB3C8),
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}

/// Las cuatro cifras del club en una sola tarjeta, sin adornos.
class _StatStrip extends StatelessWidget {
  const _StatStrip(this.stats);
  final List<ClubStat> stats;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          for (final (i, s) in stats.indexed) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 30,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${s.value}',
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.label,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Próximos partidos y últimos resultados en una sola tarjeta con dos
/// pestañas; solo se ven tres filas cada vez.
class _MatchTabs extends StatefulWidget {
  const _MatchTabs({required this.upcoming, required this.results, this.onAll});
  final List<MatchItem> upcoming;
  final List<MatchItem> results;
  final VoidCallback? onAll;

  @override
  State<_MatchTabs> createState() => _MatchTabsState();
}

class _MatchTabsState extends State<_MatchTabs> {
  late int _tab = widget.upcoming.isEmpty && widget.results.isNotEmpty ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final results = _tab == 1;
    final all = results ? widget.results : widget.upcoming;
    final shown = all.take(3).toList();
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 0, label: Text('Próximos')),
                ButtonSegment(value: 1, label: Text('Resultados')),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.first),
            ),
          ),
          if (shown.isEmpty)
            EmptyState(
              message: results
                  ? 'Todavía no hay partidos terminados.'
                  : 'No hay partidos programados.',
              icon: Icons.sports_soccer_outlined,
            )
          else
            for (final m in shown) ...[
              const Divider(height: 1, indent: 18, endIndent: 18),
              _Ticket(m),
            ],
          if (results && widget.results.isNotEmpty || widget.onAll != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 10, 8),
              child: Row(
                children: [
                  if (results && widget.results.isNotEmpty)
                    _Form(widget.results),
                  const Spacer(),
                  if (widget.onAll != null && all.isNotEmpty)
                    TextButton(
                      onPressed: widget.onAll,
                      child: const Text('Ver todos'),
                    ),
                ],
              ),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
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

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: links.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) => ActionChip(
        avatar: Icon(links[i].icon, size: 18),
        label: Text(links[i].label),
        onPressed: links[i].onTap,
      ),
    ),
  );
}
