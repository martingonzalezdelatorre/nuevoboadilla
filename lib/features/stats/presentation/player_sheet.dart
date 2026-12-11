import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_event.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../teams/domain/season.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/teams_visuals.dart';
import '../domain/season_stats.dart';

/// Un partido del jugador con sus cifras y los minutos de sus goles.
typedef PlayerMatchLine = ({
  MatchInfo match,
  PlayerSeasonStats stats,
  List<String> goalMinutes,
});

/// Cifras de una temporada, sumadas de los partidos de [lines].
class SheetFigures {
  SheetFigures(List<PlayerMatchLine> lines) {
    for (final m in lines) {
      final s = m.stats;
      called += s.called;
      starts += s.starts;
      if (s.seconds > 0) played++;
      seconds += s.seconds;
      goals += s.goals;
      assists += s.assists;
      // Una doble amarilla cuenta 2 amarillas y 1 roja en los datos; en la
      // ficha va aparte, así que se descuenta de las otras dos columnas.
      doubleYellows += s.doubleYellows;
      yellows += s.yellows - 2 * s.doubleYellows;
      reds += s.reds - s.doubleYellows;
    }
  }

  int called = 0;
  int starts = 0;
  int played = 0;
  int seconds = 0;
  int goals = 0;
  int assists = 0;
  int yellows = 0;
  int reds = 0;
  int doubleYellows = 0;

  int get substitutes => called - starts;
  int get minutes => seconds ~/ 60;
  double get avgMinutes => played == 0 ? 0 : seconds / 60 / played;
  double get goalsPerMatch => played == 0 ? 0 : goals / played;
}

/// Ficha del jugador al estilo de la federación: identidad y competición a la
/// izquierda; temporada, partidos, goles y tarjetas en la columna derecha
/// (debajo en pantallas estrechas); y el detalle partido a partido.
class PlayerSheetView extends StatefulWidget {
  const PlayerSheetView({
    super.key,
    required this.player,
    required this.team,
    required this.lines,
    this.today,
  });

  final Player player;
  final Team? team;

  /// Partidos terminados en los que fue convocado, del más reciente al más
  /// antiguo.
  final List<PlayerMatchLine> lines;

  /// Fecha para calcular la edad y la temporada actual (para tests).
  final DateTime? today;

  @override
  State<PlayerSheetView> createState() => _PlayerSheetViewState();
}

class _PlayerSheetViewState extends State<PlayerSheetView> {
  int? _season;

  DateTime get _now => widget.today ?? DateTime.now();

  List<int> get _seasons {
    final set = {
      seasonStartYear(_now),
      for (final m in widget.lines) seasonStartYear(m.match.date),
    };
    return set.toList()..sort((a, b) => b.compareTo(a));
  }

  /// La temporada elegida; por defecto la última con partidos.
  int get _selected {
    if (_season != null && _seasons.contains(_season)) return _season!;
    if (widget.lines.isEmpty) return seasonStartYear(_now);
    return widget.lines
        .map((m) => seasonStartYear(m.match.date))
        .reduce((a, b) => a > b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final lines = [
      for (final m in widget.lines)
        if (seasonStartYear(m.match.date) == _selected) m,
    ];
    final figures = SheetFigures(lines);

    final left = [
      _IdentityCard(player: widget.player, team: widget.team, today: _now),
      const SizedBox(height: BqSpace.lg),
      _CompetitionTable(team: widget.team),
    ];
    final side = _SidePanel(
      figures: figures,
      seasons: _seasons,
      selected: _selected,
      onSeason: (s) => setState(() => _season = s),
    );
    final matches = _MatchesSection(lines: lines);

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...left,
                        const SizedBox(height: BqSpace.xl),
                        matches,
                      ],
                    ),
                  ),
                  const SizedBox(width: BqSpace.lg),
                  SizedBox(width: 300, child: side),
                ],
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...left,
            const SizedBox(height: BqSpace.lg),
            side,
            const SizedBox(height: BqSpace.xl),
            matches,
          ],
        );
      },
    );
  }
}

/// Título de sección en mayúsculas, subrayado.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: BqSpace.xs),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.brand, width: 2)),
      ),
      child: Text(
        text.toUpperCase(),
        style: t.label.copyWith(
          color: t.text,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

/// Etiqueta pequeña en gris sobre un valor en negrita.
class _Field extends StatelessWidget {
  const _Field(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: t.label.copyWith(color: t.textMuted, fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: t.text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

const _dash = '—';

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.player,
    required this.team,
    required this.today,
  });
  final Player player;
  final Team? team;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final age = player.ageOn(today);
    final code = player.playerCode;
    final fields = [
      _Field(l.fieldTeam, team?.name ?? _dash),
      _Field(l.fieldAge, age == null ? _dash : l.ageYears(age)),
      _Field(
        l.fieldCategory,
        (team?.category.isNotEmpty ?? false) ? team!.category : _dash,
      ),
      _Field(l.playerCode, (code == null || code.isEmpty) ? _dash : code),
    ];
    final details = [
      '#${player.defaultNumber}',
      if (player.position != null) player.position!,
      if (!player.active) l.inactive,
    ].join(' · ');

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.fieldName.toUpperCase(),
          style: t.label.copyWith(color: t.textMuted, fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        Text(
          player.fullName,
          style: TextStyle(
            color: t.text,
            fontSize: 24,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(details, style: TextStyle(color: t.textMuted, fontSize: 13)),
      ],
    );

    Widget grid(int columns, double width) {
      const gap = BqSpace.lg;
      final w = (width - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: BqSpace.md,
        children: [for (final f in fields) SizedBox(width: w, child: f)],
      );
    }

    return BqPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: BqSpace.lg,
              vertical: BqSpace.md,
            ),
            decoration: BoxDecoration(
              color: t.brandSoft,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(BqRadius.md),
              ),
            ),
            child: Text(
              l.playerSheet.toUpperCase(),
              style: t.label.copyWith(
                color: t.onBrandSoft,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(BqSpace.lg),
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 520;
                if (wide) {
                  const photo = 112.0;
                  final rest = box.maxWidth - photo - BqSpace.lg;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Photo(player: player, size: photo),
                      const SizedBox(width: BqSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name,
                            const SizedBox(height: BqSpace.lg),
                            grid(2, rest),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Photo(player: player, size: 80),
                        const SizedBox(width: BqSpace.md),
                        Expanded(child: name),
                      ],
                    ),
                    const SizedBox(height: BqSpace.lg),
                    grid(2, box.maxWidth),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto del jugador o, sin ella, su silueta.
class _Photo extends StatelessWidget {
  const _Photo({required this.player, required this.size});
  final Player player;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.sheetPhoto,
      image: true,
      child: Container(
        width: size,
        height: size * 1.2,
        decoration: BoxDecoration(
          color: t.brandSoft,
          borderRadius: BqRadius.mdAll,
          border: Border.all(color: t.outline),
          image: player.photo == null
              ? null
              : DecorationImage(
                  image: MemoryImage(player.photo!),
                  fit: BoxFit.cover,
                ),
        ),
        child: player.photo == null
            ? Icon(Icons.person, size: size * 0.7, color: t.onBrandSoft)
            : null,
      ),
    );
  }
}

/// Competición, grupo, equipo y puntos. Solo se conoce la categoría y el
/// equipo; lo demás sale en «—» hasta que haya datos.
class _CompetitionTable extends StatelessWidget {
  const _CompetitionTable({required this.team});
  final Team? team;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final headers = [l.compCompetition, l.compGroup, l.compTeam, l.compPoints];
    final values = [
      (team?.category.isNotEmpty ?? false) ? team!.category : _dash,
      _dash,
      team?.name ?? _dash,
      _dash,
    ];
    TableRow row(List<String> cells, {required bool header}) => TableRow(
      decoration: header
          ? BoxDecoration(
              color: t.surfaceRaised,
              border: Border(bottom: BorderSide(color: t.outline)),
            )
          : null,
      children: [
        for (final c in cells)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BqSpace.md,
              vertical: BqSpace.md,
            ),
            child: Text(
              header ? c.toUpperCase() : c,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: header
                  ? t.label.copyWith(color: t.textMuted, fontSize: 10.5)
                  : TextStyle(
                      color: t.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        // En un móvil estrecho las cuatro columnas no caben: cuadrícula 2x2.
        if (box.maxWidth < 520) {
          return BqPanel(
            child: Wrap(
              spacing: BqSpace.lg,
              runSpacing: BqSpace.md,
              children: [
                for (var i = 0; i < headers.length; i++)
                  SizedBox(
                    width: (box.maxWidth - BqSpace.lg * 3) / 2,
                    child: _Field(headers[i], values[i]),
                  ),
              ],
            ),
          );
        }
        return BqPanel(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BqRadius.mdAll,
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(1.2),
                1: FlexColumnWidth(1.1),
                2: FlexColumnWidth(1.3),
                3: FlexColumnWidth(1),
              },
              children: [
                row(headers, header: true),
                row(values, header: false),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.figures,
    required this.seasons,
    required this.selected,
    required this.onSeason,
  });
  final SheetFigures figures;
  final List<int> seasons;
  final int selected;
  final ValueChanged<int> onSeason;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final f = figures;
    const gap = SizedBox(height: BqSpace.xl);
    return BqPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(l.sheetSeason),
          const SizedBox(height: BqSpace.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: BqSpace.md),
            decoration: BoxDecoration(
              color: t.surfaceRaised,
              borderRadius: BqRadius.smAll,
              border: Border.all(color: t.outline),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                value: selected,
                itemHeight: BqTouch.min,
                dropdownColor: t.surface,
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: t.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                items: [
                  for (final s in seasons)
                    DropdownMenuItem(
                      value: s,
                      child: Text(seasonRangeLabel(s)),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) onSeason(v);
                },
              ),
            ),
          ),
          gap,
          _SectionTitle(l.sheetMatches),
          _Row(l.sheetCalled, '${f.called}'),
          _Row(l.sheetStarter, '${f.starts}'),
          _Row(l.sheetSub, '${f.substitutes}'),
          _Row(l.sheetPlayed, '${f.played}'),
          _Row(l.sheetMinutesTotal, '${f.minutes}'),
          _Row(l.sheetMinutesAvg, f.avgMinutes.toStringAsFixed(1), last: true),
          gap,
          _SectionTitle(l.sheetGoals),
          _Row(l.sheetTotalGoals, '${f.goals}'),
          _Row(l.sheetGoalsAvg, f.goalsPerMatch.toStringAsFixed(2)),
          _Row(l.sheetAssists, '${f.assists}', last: true),
          gap,
          _SectionTitle(l.sheetCards),
          const SizedBox(height: BqSpace.md),
          Row(
            children: [
              Expanded(
                child: _Card(
                  l.sheetYellow,
                  f.yellows,
                  const BqEventBadge(BqEvent.yellowCard, size: 28),
                ),
              ),
              Expanded(
                child: _Card(
                  l.sheetRed,
                  f.reds,
                  const BqEventBadge(BqEvent.redCard, size: 28),
                ),
              ),
              Expanded(
                child: _Card(
                  l.sheetDoubleYellow,
                  f.doubleYellows,
                  const _DoubleBadge(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Amarilla que se convierte en roja: dos insignias solapadas.
class _DoubleBadge extends StatelessWidget {
  const _DoubleBadge();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 40,
    height: 28,
    child: Stack(
      children: [
        Positioned(left: 0, child: BqEventBadge(BqEvent.yellowCard, size: 24)),
        Positioned(
          right: 0,
          top: 4,
          child: BqEventBadge(BqEvent.redCard, size: 24),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card(this.label, this.count, this.badge);
  final String label;
  final int count;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Semantics(
      label: '$label: $count',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(height: 28, child: Center(child: badge)),
          const SizedBox(height: BqSpace.xs),
          Text(
            '$count',
            style: TextStyle(
              color: t.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(color: t.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

/// Fila «etiqueta ······ valor» con línea fina debajo.
class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.last = false});
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: t.textMuted, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: t.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchesSection extends StatelessWidget {
  const _MatchesSection({required this.lines});
  final List<PlayerMatchLine> lines;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.matchByMatch),
        const SizedBox(height: BqSpace.md),
        if (lines.isEmpty)
          BqPanel(
            child: FriendlyEmpty(
              icon: Icons.sports_soccer,
              message: l.noPlayerMatches,
            ),
          )
        else
          BqPanel(
            padding: const EdgeInsets.symmetric(vertical: BqSpace.xs),
            child: Column(
              children: [
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.outline),
                  _MatchRow(line: lines[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _MatchRow extends StatelessWidget {
  const _MatchRow({required this.line});
  final PlayerMatchLine line;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final stats = line.stats;
    final match = line.match;
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BqSpace.lg,
          vertical: BqSpace.xs,
        ),
        title: Text(
          match.opponent,
          style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                DateFormat('d MMM yyyy', 'es').format(match.date),
                if (stats.starts > 0) l.playedAsStarter else l.playedAsSub,
                if (stats.assists > 0) '${l.csvAssists}: ${stats.assists}',
                if (stats.yellows - 2 * stats.doubleYellows > 0)
                  '${l.csvYellows}: ${stats.yellows - 2 * stats.doubleYellows}',
                if (stats.doubleYellows > 0)
                  l.sheetDoubleYellow
                else if (stats.reds > 0)
                  l.csvRed,
              ].join(' · '),
              style: TextStyle(color: t.textMuted),
            ),
            // Cuándo ha marcado: un balón por gol y el minuto de cada uno.
            if (stats.goals > 0)
              Text(
                line.goalMinutes.isEmpty
                    ? '⚽ ${stats.goals}'
                    : line.goalMinutes.map((m) => '⚽ $m').join('   '),
                style: TextStyle(fontWeight: FontWeight.w700, color: t.text),
              ),
          ],
        ),
        trailing: Text(
          l.totalMin(stats.minutes),
          style: TextStyle(
            color: t.text,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        onTap: () =>
            context.go('/teams/${match.teamId}/matches/${match.id}/summary'),
      ),
    );
  }
}
