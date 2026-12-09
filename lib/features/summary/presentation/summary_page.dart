import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart' show MimeType;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/pitch_lines.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/domain/live_match.dart' show EventType;
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/acta_import.dart' show ActaImportPlan;
import '../../match_setup/presentation/acta_import_dialog.dart';
import '../../match_setup/presentation/providers.dart'
    show matchRepositoryProvider;
import '../../teams/presentation/providers.dart' show teamsProvider;
import '../data/export_service.dart';
import '../domain/match_summary.dart';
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
          body: PageFrame(
            title: l.summary,
            subtitle: '${s.homeName} vs ${s.awayName}',
            maxWidth: 1000,
            actions: [
              TextButton.icon(
                onPressed: () => context.go('/teams/${widget.teamId}/matches'),
                icon: const Icon(Icons.arrow_back),
                label: Text(l.matches),
              ),
              // Incorporar al partido los minutos, goles y tarjetas del acta.
              IconButton.filledTonal(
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
            children: [
              if (_pending != null) ...[
                SurfaceCard(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: Text(l.actaPending),
                ),
                const SizedBox(height: 12),
                ActaPlanPreview(plan: _pending!),
              ] else ...[
                buttons,
                if (s.finished) ...[
                  const SizedBox(height: 8),
                  Text(
                    l.tapToEditMinutes,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                // Todo lo que queda dentro se exporta como imagen.
                RepaintBoundary(
                  key: _captureKey,
                  child: Container(
                    color: Theme.of(context).pageColor,
                    padding: const EdgeInsets.all(4),
                    child: _SummaryBody(
                      summary: s,
                      onEditPlayer: s.finished
                          ? (row) => editPlayerMinutes(
                              context,
                              ref,
                              live: live,
                              player: live.playerById(row.matchPlayerId)!,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ],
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

  /// Icono de cada tipo de incidencia en la cronología.
  static Widget _icon(EventType t) => switch (t) {
    EventType.substitution => const IconChip(
      Icons.swap_horiz,
      color: AppColors.blue,
      size: 32,
    ),
    EventType.goal => const IconChip(
      Icons.sports_soccer,
      color: AppColors.greenStrong,
      size: 32,
    ),
    EventType.opponentGoal => const IconChip(
      Icons.sports_soccer_outlined,
      color: AppColors.rose,
      size: 32,
    ),
    EventType.ownGoal => const IconChip(
      Icons.sports_soccer,
      color: AppColors.amber,
      size: 32,
    ),
    EventType.yellow => const IconChip(
      Icons.square_rounded,
      color: AppColors.amber,
      size: 32,
    ),
    EventType.red => const IconChip(
      Icons.square_rounded,
      color: AppColors.rose,
      size: 32,
    ),
    EventType.injury => const IconChip(
      Icons.healing,
      color: AppColors.violet,
      size: 32,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = summary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    Widget section(String title, IconData icon, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.gap),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title, icon: icon),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );

    final scorers = section(
      l.scorers,
      Icons.sports_soccer,
      s.scorers.isEmpty
          ? Text(l.noScorers, style: TextStyle(color: muted))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final g in s.scorers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      scorerText(l, g),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
    );

    final cards = section(
      l.cardsTitle,
      Icons.style_outlined,
      s.cards.isEmpty
          ? Text(l.noCards, style: TextStyle(color: muted))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in s.cards)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 18,
                          decoration: BoxDecoration(
                            color: c.red ? AppColors.rose : AppColors.amber,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${c.minute}  ${c.number} ${c.name}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultHero(summary: s),
        const SizedBox(height: AppSpace.gap),
        if (isWide(context))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: scorers),
              const SizedBox(width: AppSpace.gap),
              Expanded(child: cards),
            ],
          )
        else ...[
          scorers,
          cards,
        ],
        section(
          l.timelineTitle,
          Icons.timeline,
          s.timeline.isEmpty
              ? Text(l.noEvents, style: TextStyle(color: muted))
              : Column(
                  children: [
                    for (final e in s.timeline)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 58,
                              child: Text(
                                e.minute,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            _icon(e.type),
                            const SizedBox(width: 12),
                            Expanded(child: Text(timelineText(l, e))),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        section(
          l.minutesTable,
          Icons.timer_outlined,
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

/// Cabecera del resumen: equipos, resultado, fecha y competición.
class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.summary});
  final MatchSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final narrow = MediaQuery.sizeOf(context).width < 480;
    Widget side(String name, {bool us = false}) => Expanded(
      child: Column(
        children: [
          CrestRing(
            highlight: us,
            child: TeamAvatar(
              name.isEmpty ? '?' : name,
              size: narrow ? 44 : 56,
              onDark: true,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
    final home = s.homeName == s.opponent ? false : true;
    return NightCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        children: [
          Text(
            'RESULTADO FINAL',
            style: TextStyle(
              color: AppColors.green,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side(s.homeName, us: home),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 12),
                child: Text(
                  s.resultText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: narrow ? 40 : 64,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -3,
                  ),
                ),
              ),
              side(s.awayName, us: !home),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            [
              summaryDate(s.date),
              if ((s.competition ?? '').isNotEmpty) s.competition!,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF9FB3C8), fontSize: 13),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(right: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: row.starter ? AppColors.night : scheme.outline,
              ),
              child: Text(
                '${row.number}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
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
                      fontSize: 15,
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
