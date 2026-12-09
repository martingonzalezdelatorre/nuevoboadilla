import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../club/domain/club_summary.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../teams/domain/team.dart';
import '../../teams/presentation/providers.dart';
import '../domain/season_stats.dart';
import 'export_season.dart';
import 'stats_overview.dart';

/// Estadísticas acumuladas de la temporada (todos los partidos terminados).
final seasonStatsProvider = FutureProvider.autoDispose
    .family<List<PlayerSeasonStats>, int>((ref, teamId) async {
      final matches = await ref.watch(matchesProvider(teamId).future);
      final roster = await ref.watch(playersProvider(teamId).future);
      final repo = ref.read(liveRepositoryProvider);
      final finished = [
        for (final m in matches.where((m) => m.status == MatchStatus.finished))
          await repo.load(m.id!),
      ];
      return SeasonStatsCalculator.compute(roster, finished);
    });

/// Marcadores de los partidos terminados de un equipo.
final teamResultsProvider = FutureProvider.autoDispose
    .family<List<ClubResult>, int>((ref, teamId) async {
      final matches = await ref.watch(matchesProvider(teamId).future);
      final repo = ref.read(liveRepositoryProvider);
      final results = <ClubResult>[];
      for (final m in matches.where((m) => m.status == MatchStatus.finished)) {
        final live = await repo.load(m.id!);
        results.add(ClubResult(m.date, live.ourScore, live.rivalScore));
      }
      return results;
    });

/// Pantalla de estadísticas de la temporada con su barra superior.
class SeasonStatsPage extends ConsumerWidget {
  const SeasonStatsPage({
    super.key,
    required this.teamId,
    this.showBack = true,
    this.selector,
  });
  final int teamId;

  /// Selector de equipo, cuando se entra desde el menú.
  final Widget? selector;

  /// Si es false (pestaña del menú inferior) no hay botón atrás; si es true
  /// vuelve a la plantilla del equipo.
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == teamId)
        .firstOrNull;
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppColors.mist
          : null,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: showBack
            ? BackButton(onPressed: () => context.go('/teams/$teamId'))
            : null,
        title: Text('${team?.name ?? ''} · ${l.statsTitle}'),
      ),
      body: SeasonStatsBody(teamId: teamId, selector: selector),
    );
  }
}

/// Contenido de las estadísticas de la temporada: resumen, líderes y tabla.
/// Con [embedded] no se desplaza por su cuenta (va dentro de otra pantalla).
class SeasonStatsBody extends ConsumerStatefulWidget {
  const SeasonStatsBody({
    super.key,
    required this.teamId,
    this.selector,
    this.embedded = false,
  });
  final int teamId;
  final Widget? selector;
  final bool embedded;

  @override
  ConsumerState<SeasonStatsBody> createState() => _SeasonStatsBodyState();
}

class _SeasonStatsBodyState extends ConsumerState<SeasonStatsBody> {
  int _sortColumn = 0;
  bool _ascending = true;

  num _value(PlayerSeasonStats s, int col) => switch (col) {
    0 => s.player.defaultNumber,
    1 => s.called,
    2 => s.starts,
    3 => s.seconds,
    4 => s.avgMinutes,
    5 => s.goals,
    6 => s.assists,
    7 => s.yellows,
    _ => s.reds,
  };

  bool _busy = false;

  /// Exporta la tabla completa (sin depender del orden elegido en pantalla).
  Future<void> _export(
    SeasonExportFormat format,
    List<PlayerSeasonStats> stats, {
    required String teamName,
    required int totalMatches,
  }) async {
    setState(() => _busy = true);
    await exportSeasonStats(
      context,
      format,
      stats,
      teamName: teamName,
      totalMatches: totalMatches,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stats = ref.watch(seasonStatsProvider(widget.teamId));
    final matches = ref.watch(matchesProvider(widget.teamId)).value ?? const [];
    final finishedCount = matches
        .where((m) => m.status == MatchStatus.finished)
        .length;
    final team = ref
        .watch(teamsProvider)
        .value
        ?.where((t) => t.id == widget.teamId)
        .firstOrNull;

    return stats.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (list) {
        if (finishedCount == 0) {
          if (widget.embedded) {
            return SurfaceCard(
              child: EmptyState(
                message: l.noFinishedMatches,
                icon: Icons.bar_chart,
              ),
            );
          }
          return Column(
            children: [
              if (widget.selector != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: widget.selector,
                ),
              Expanded(child: Center(child: Text(l.noFinishedMatches))),
            ],
          );
        }
        final rows = [...list]
          ..sort((a, b) {
            final c = _value(a, _sortColumn).compareTo(_value(b, _sortColumn));
            return _ascending ? c : -c;
          });

        DataColumn col(String label, int i, {String? tip}) => DataColumn(
          label: Tooltip(
            message: tip ?? label,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          numeric: i > 0,
          // [i] es el índice global: en móvil la tabla va partida en dos y
          // cada mitad numera sus columnas desde 0.
          onSort: (_, asc) => setState(() {
            _sortColumn = i;
            _ascending = asc;
          }),
        );

        final headers = [
          l.colPlayer,
          l.colCalled,
          l.colStarts,
          l.colMinutes,
          l.colAvg,
          l.colGoals,
          l.colAssists,
          l.colYellow,
          l.colRed,
        ];
        List<DataColumn> cols(int from) => [
          for (var i = from; i < headers.length; i++) col(headers[i], i),
        ];
        DataCell nameCell(PlayerSeasonStats s) => DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              '${s.player.defaultNumber}  ${s.player.fullName}',
              style: const TextStyle(fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
        List<DataCell> statCells(PlayerSeasonStats s) => [
          DataCell(Text('${s.called}')),
          DataCell(Text('${s.starts}')),
          DataCell(Text('${s.minutes}')),
          DataCell(Text(s.avgMinutes.toStringAsFixed(1))),
          DataCell(Text('${s.goals}')),
          DataCell(Text('${s.assists}')),
          DataCell(Text('${s.yellows}')),
          DataCell(Text('${s.reds}')),
        ];

        // En un teléfono la columna del jugador queda fija y solo se
        // desplazan los datos; en tablet y navegador cabe todo junto.
        final phone = MediaQuery.sizeOf(context).width < 600;
        final Widget table;
        if (phone) {
          table = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: DataTable(
                  sortColumnIndex: _sortColumn == 0 ? 0 : null,
                  sortAscending: _ascending,
                  horizontalMargin: 12,
                  dataRowMinHeight: 48,
                  dataRowMaxHeight: 48,
                  columns: [col(headers[0], 0)],
                  rows: [
                    for (final s in rows) DataRow(cells: [nameCell(s)]),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _sortColumn > 0 ? _sortColumn - 1 : null,
                    sortAscending: _ascending,
                    horizontalMargin: 12,
                    columnSpacing: 22,
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 48,
                    columns: cols(1),
                    rows: [for (final s in rows) DataRow(cells: statCells(s))],
                  ),
                ),
              ),
            ],
          );
        } else {
          // La tabla llena el ancho; si no cabe, se desplaza.
          table = LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: box.maxWidth),
                child: DataTable(
                  sortColumnIndex: _sortColumn,
                  sortAscending: _ascending,
                  columnSpacing: 22,
                  dataRowMinHeight: 48,
                  columns: cols(0),
                  rows: [
                    for (final s in rows)
                      DataRow(cells: [nameCell(s), ...statCells(s)]),
                  ],
                ),
              ),
            ),
          );
        }

        // Quienes más destacan en cada apartado.
        List<(String, int)> top(int Function(PlayerSeasonStats) value) => [
          for (final s in [...list]..sort((a, b) => value(b) - value(a)))
            if (value(s) > 0) (s.player.fullName, value(s)),
        ];
        final results = ref.watch(teamResultsProvider(widget.teamId)).value;

        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.selector != null) ...[
              widget.selector!,
              const SizedBox(height: 12),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: _exportMenu(l, list, team, finishedCount),
            ),
            if (results != null) ...[
              ResultsOverview(results),
              const SizedBox(height: 12),
            ],
            Leaders(
              groups: [
                ('Goleadores', top((s) => s.goals)),
                ('Asistentes', top((s) => s.assists)),
                ('Más minutos', top((s) => s.minutes)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l.finishedMatchesCount(finishedCount),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: table,
            ),
            const SizedBox(height: 12),
            Text(l.statsLegend, style: Theme.of(context).textTheme.bodySmall),
          ],
        );
        return widget.embedded
            ? content
            : SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: content,
              );
      },
    );
  }

  Widget _exportMenu(
    AppLocalizations l,
    List<PlayerSeasonStats> list,
    Team? team,
    int finishedCount,
  ) => PopupMenuButton<SeasonExportFormat>(
    tooltip: l.statsExport,
    icon: _busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.ios_share),
    enabled: !_busy,
    onSelected: (f) => _export(
      f,
      list,
      teamName: team?.name ?? '',
      totalMatches: finishedCount,
    ),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: SeasonExportFormat.pdf,
        child: ListTile(
          leading: const Icon(Icons.picture_as_pdf),
          title: Text(l.exportPdf),
        ),
      ),
      PopupMenuItem(
        value: SeasonExportFormat.csv,
        child: ListTile(
          leading: const Icon(Icons.table_chart),
          title: Text(l.exportCsvShort),
        ),
      ),
      PopupMenuItem(
        value: SeasonExportFormat.json,
        child: ListTile(
          leading: const Icon(Icons.data_object),
          title: Text(l.exportJson),
        ),
      ),
    ],
  );
}
