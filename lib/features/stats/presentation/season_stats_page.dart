import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart' show MimeType;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../match_setup/presentation/providers.dart';
import '../../summary/data/export_service.dart';
import '../../teams/presentation/providers.dart';
import '../data/stats_export_service.dart';
import '../domain/season_stats.dart';

enum _ExportFormat { pdf, csv, json }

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

class SeasonStatsPage extends ConsumerStatefulWidget {
  const SeasonStatsPage({
    super.key,
    required this.teamId,
    this.showBack = true,
  });
  final int teamId;

  /// Si es false (pestaña del menú inferior) no hay botón atrás; si es true
  /// vuelve a la plantilla del equipo.
  final bool showBack;

  @override
  ConsumerState<SeasonStatsPage> createState() => _SeasonStatsPageState();
}

class _SeasonStatsPageState extends ConsumerState<SeasonStatsPage> {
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
    _ExportFormat format,
    List<PlayerSeasonStats> stats,
    AppLocalizations l, {
    required String teamName,
    required int totalMatches,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final base = 'estadisticas_${_slug(teamName)}_${_today()}';
      final Uint8List bytes;
      final String ext;
      final MimeType mime;
      final String mimeString;
      switch (format) {
        case _ExportFormat.pdf:
          bytes = await StatsExportService.buildPdf(
            stats,
            l,
            teamName: teamName,
            totalMatches: totalMatches,
          );
          (ext, mime, mimeString) = ('pdf', MimeType.pdf, 'application/pdf');
        case _ExportFormat.csv:
          // El codec de Excel ya antepone el BOM UTF-8.
          bytes = Uint8List.fromList(
            utf8.encode(StatsExportService.buildCsv(stats, l)),
          );
          (ext, mime, mimeString) = ('csv', MimeType.csv, 'text/csv');
        case _ExportFormat.json:
          bytes = Uint8List.fromList(
            utf8.encode(
              StatsExportService.buildJson(stats, totalMatches: totalMatches),
            ),
          );
          (ext, mime, mimeString) = ('json', MimeType.json, 'application/json');
      }
      final path = await ExportService.deliver(
        bytes,
        baseName: base,
        ext: ext,
        mime: mime,
        mimeString: mimeString,
      );
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              path == null || path.isEmpty ? l.savedGeneric : l.savedTo(path),
            ),
          ),
        );
    } catch (e) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l.exportError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _slug(String s) {
    final slug = s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return slug.isEmpty ? 'equipo' : slug;
  }

  static String _today() => DateFormat('yyyyMMdd').format(DateTime.now());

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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: widget.showBack
            ? BackButton(onPressed: () => context.go('/teams/${widget.teamId}'))
            : null,
        title: Text('${team?.name ?? ''} · ${l.statsTitle}'),
        actions: [
          if (stats.hasValue && finishedCount > 0)
            PopupMenuButton<_ExportFormat>(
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
                stats.requireValue,
                l,
                teamName: team?.name ?? '',
                totalMatches: finishedCount,
              ),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _ExportFormat.pdf,
                  child: ListTile(
                    leading: const Icon(Icons.picture_as_pdf),
                    title: Text(l.exportPdf),
                  ),
                ),
                PopupMenuItem(
                  value: _ExportFormat.csv,
                  child: ListTile(
                    leading: const Icon(Icons.table_chart),
                    title: Text(l.exportCsvShort),
                  ),
                ),
                PopupMenuItem(
                  value: _ExportFormat.json,
                  child: ListTile(
                    leading: const Icon(Icons.data_object),
                    title: Text(l.exportJson),
                  ),
                ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (finishedCount == 0) {
            return Center(child: Text(l.noFinishedMatches));
          }
          final rows = [...list]
            ..sort((a, b) {
              final c = _value(
                a,
                _sortColumn,
              ).compareTo(_value(b, _sortColumn));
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
                      rows: [
                        for (final s in rows) DataRow(cells: statCells(s)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            table = SingleChildScrollView(
              scrollDirection: Axis.horizontal,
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
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.finishedMatchesCount(finishedCount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                table,
                const SizedBox(height: 12),
                Text(
                  l.statsLegend,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
