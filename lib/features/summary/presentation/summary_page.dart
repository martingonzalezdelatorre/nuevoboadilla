import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart' show MimeType;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/acta_import.dart' show ActaImportPlan;
import '../../match_setup/presentation/acta_import_dialog.dart';
import '../../match_setup/presentation/providers.dart'
    show matchRepositoryProvider;
import '../../teams/presentation/providers.dart' show teamsProvider;
import '../data/export_service.dart';
import 'package:banquillo_core/banquillo_core.dart';
import 'stints_edit_dialog.dart';
import 'summary_text.dart';

/// Resumen del partido: resultado, goleadores, tarjetas, línea de tiempo y
/// tabla de minutos. Se puede exportar a PDF, imagen y CSV.
class SummaryPage extends ConsumerStatefulWidget {
  const SummaryPage({super.key, required this.teamId, required this.matchId});
  final int teamId;
  final int matchId;

  @override
  ConsumerState<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends ConsumerState<SummaryPage> {
  final _captureKey = GlobalKey();
  bool _busy = false;

  /// Acta cargada pero aún no guardada: se muestra y espera Guardar/Cancelar.
  ActaImportPlan? _pending;

  Future<void> _savePending() async {
    final plan = _pending;
    if (plan == null || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(matchRepositoryProvider).applyActa(widget.matchId, plan);
      if (mounted) setState(() => _pending = null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Ejecuta una exportación mostrando el resultado o el error.
  Future<void> _export(
    Future<String?> Function() action,
    AppLocalizations l,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await action();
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(liveMatchProvider(widget.matchId));
    final teamName =
        ref
            .watch(teamsProvider)
            .value
            ?.where((t) => t.id == widget.teamId)
            .firstOrNull
            ?.name ??
        '';

    return state.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (live) {
        final s = MatchSummary.build(live, teamName, DateTime.now());
        final base = summaryFileName(s);

        final buttons = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _export(() async {
                      final bytes = await ExportService.buildPdf(s, l);
                      return ExportService.deliver(
                        bytes,
                        baseName: base,
                        ext: 'pdf',
                        mime: MimeType.pdf,
                        mimeString: 'application/pdf',
                      );
                    }, l),
              icon: const Icon(Icons.picture_as_pdf),
              label: Text(l.exportPdf),
            ),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _export(() async {
                      final bytes = await ExportService.captureImage(
                        _captureKey,
                      );
                      return ExportService.deliver(
                        bytes,
                        baseName: base,
                        ext: 'png',
                        mime: MimeType.png,
                        mimeString: 'image/png',
                      );
                    }, l),
              icon: const Icon(Icons.image),
              label: Text(l.exportImage),
            ),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _export(() async {
                      final csv = ExportService.buildCsv(s, l);
                      // El codec de Excel ya antepone el BOM UTF-8.
                      return ExportService.deliver(
                        Uint8List.fromList(utf8.encode(csv)),
                        baseName: '${base}_minutos',
                        ext: 'csv',
                        mime: MimeType.csv,
                        mimeString: 'text/csv',
                      );
                    }, l),
              icon: const Icon(Icons.table_chart),
              label: Text(l.exportCsv),
            ),
          ],
        );

        return Scaffold(
          appBar: AppBar(
            leading: BackButton(
              onPressed: () => context.go('/teams/${widget.teamId}/matches'),
            ),
            title: Text(l.summary),
            actions: [
              // Incorporar al partido los minutos, goles y tarjetas del acta.
              IconButton(
                tooltip: l.importActa,
                icon: const Icon(Icons.fact_check_outlined),
                onPressed: _pending != null || _busy
                    ? null
                    : () async {
                        final plan = await showActaImport(
                          context,
                          match: live.info,
                        );
                        if (plan != null && mounted) {
                          setState(() => _pending = plan);
                        }
                      },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: _pending != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            color: Theme.of(
                              context,
                            ).colorScheme.tertiaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(l.actaPending),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ActaPlanPreview(plan: _pending!),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buttons,
                          if (s.finished) ...[
                            const SizedBox(height: 8),
                            Text(
                              l.tapToEditMinutes,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: 12),
                          // Todo lo que queda dentro se exporta como imagen.
                          RepaintBoundary(
                            key: _captureKey,
                            child: Container(
                              color: Theme.of(context).colorScheme.surface,
                              padding: const EdgeInsets.all(8),
                              child: _SummaryBody(
                                summary: s,
                                onEditPlayer: s.finished
                                    ? (row) => editPlayerMinutes(
                                        context,
                                        ref,
                                        live: live,
                                        player: live.playerById(
                                          row.matchPlayerId,
                                        )!,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          bottomNavigationBar: _pending == null
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: _busy
                                ? null
                                : () => setState(() => _pending = null),
                            icon: const Icon(Icons.close),
                            label: Text(l.cancel),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _savePending,
                            icon: const Icon(Icons.save),
                            label: Text(l.save),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.summary, this.onEditPlayer});
  final MatchSummary summary;

  /// Si no es null, tocar un jugador de la tabla de minutos permite editarlos.
  final void Function(PlayerMinutes row)? onEditPlayer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = summary;
    final scheme = Theme.of(context).colorScheme;

    Widget section(String title, Widget child) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );

    final scorers = section(
      l.scorers,
      s.scorers.isEmpty
          ? Text(l.noScorers)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final g in s.scorers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      scorerText(l, g),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
              ],
            ),
    );

    final cards = section(
      l.cardsTitle,
      s.cards.isEmpty
          ? Text(l.noCards)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in s.cards)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 18,
                          color: c.red ? Colors.red : Colors.amber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${c.minute}  ${c.number} ${c.name}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cabecera con el resultado.
        Card(
          color: scheme.primaryContainer,
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  '${s.homeName}  ${s.resultText}  ${s.awayName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    summaryDate(s.date),
                    if ((s.competition ?? '').isNotEmpty) s.competition!,
                  ].join(' · '),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        if (isWide(context))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: scorers),
              const SizedBox(width: 12),
              Expanded(child: cards),
            ],
          )
        else ...[
          scorers,
          cards,
        ],
        section(
          l.timelineTitle,
          s.timeline.isEmpty
              ? Text(l.noEvents)
              : Column(
                  children: [
                    for (final e in s.timeline)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(
                                e.minute,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Expanded(child: Text(timelineText(l, e))),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        section(
          l.minutesTable,
          Column(
            children: [
              for (final r in s.rows)
                _MinutesRow(
                  row: r,
                  onTap: onEditPlayer == null || r.matchPlayerId == null
                      ? null
                      : () => onEditPlayer!(r),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MinutesRow extends StatelessWidget {
  const _MinutesRow({required this.row, this.onTap});
  final PlayerMinutes row;

  /// Corregir los minutos del jugador (solo en partidos terminados).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final extras = [
      if (row.goals > 0) '⚽ ${row.goals}',
      if (row.assists > 0) 'A ${row.assists}',
      if (row.yellows > 0) '🟨 ${row.yellows}',
      if (row.red) '🟥',
    ].join('  ');
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 34,
              child: Text(
                '${row.number}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${row.name}${row.starter ? '  *' : ''}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(color: scheme.onSurfaceVariant),
                      children: [
                        if (row.stints.isNotEmpty)
                          TextSpan(text: '${stintsText(l, row)}  →  '),
                        // El total, más destacado que los tramos.
                        TextSpan(
                          text: l.totalMin(row.minutes),
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (extras.isNotEmpty) Text(extras),
          ],
        ),
      ),
    );
  }
}
