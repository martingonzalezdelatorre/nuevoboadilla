import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart' show MimeType;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/bq_button.dart';
import '../../../app/design/bq_tokens.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_live/presentation/providers.dart';
import '../../match_setup/domain/acta_import.dart' show ActaImportPlan;
import '../../match_setup/presentation/acta_import_dialog.dart';
import '../../match_setup/presentation/providers.dart'
    show matchRepositoryProvider;
import '../../teams/presentation/providers.dart' show teamsProvider;
import '../../teams/presentation/teams_visuals.dart'
    show SkeletonBox, SkeletonPulse;
import '../data/export_service.dart';
import '../domain/match_summary.dart';
import 'stints_edit_dialog.dart';
import 'summary_text.dart';
import 'summary_widgets.dart';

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
    final t = context.bq;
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
      loading: () => Scaffold(
        body: PageFrame(
          title: l.summary,
          maxWidth: 1100,
          children: const [_SummarySkeleton()],
        ),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (live) {
        final s = MatchSummary.build(live, teamName, DateTime.now());
        final base = summaryFileName(s);

        Future<void> exportPdf() => _export(() async {
          final bytes = await ExportService.buildPdf(s, l);
          return ExportService.deliver(
            bytes,
            baseName: base,
            ext: 'pdf',
            mime: MimeType.pdf,
            mimeString: 'application/pdf',
          );
        }, l);
        Future<void> exportImage() => _export(() async {
          final bytes = await ExportService.captureImage(_captureKey);
          return ExportService.deliver(
            bytes,
            baseName: base,
            ext: 'png',
            mime: MimeType.png,
            mimeString: 'image/png',
          );
        }, l);
        Future<void> exportCsv() => _export(() async {
          final csv = ExportService.buildCsv(s, l);
          // El codec de Excel ya antepone el BOM UTF-8.
          return ExportService.deliver(
            Uint8List.fromList(utf8.encode(csv)),
            baseName: '${base}_minutos',
            ext: 'csv',
            mime: MimeType.csv,
            mimeString: 'text/csv',
          );
        }, l);

        return Scaffold(
          body: PageFrame(
            title: l.summary,
            subtitle: '${s.homeName} vs ${s.awayName}',
            maxWidth: 1100,
            actions: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(BqTouch.min, BqTouch.min),
                ),
                onPressed: () => context.go('/teams/${widget.teamId}/matches'),
                icon: const Icon(Icons.arrow_back),
                label: Text(l.matches),
              ),
              // Incorporar al partido los minutos, goles y tarjetas del acta.
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(BqTouch.min),
                ),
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
                Container(
                  padding: const EdgeInsets.all(BqSpace.lg),
                  decoration: BoxDecoration(
                    color: t.brandSoft,
                    borderRadius: BqRadius.mdAll,
                    border: Border.all(color: t.brand),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: t.onBrandSoft),
                      const SizedBox(width: BqSpace.md),
                      Expanded(
                        child: Text(
                          l.actaPending,
                          style: TextStyle(
                            color: t.onBrandSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BqSpace.md),
                ActaPlanPreview(plan: _pending!),
              ] else
                // Todo lo que queda dentro se exporta como imagen.
                RepaintBoundary(
                  key: _captureKey,
                  child: Container(
                    color: t.background,
                    padding: const EdgeInsets.all(BqSpace.xs),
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
          ),
          bottomNavigationBar: _pending == null
              ? _ExportBar(
                  busy: _busy,
                  onPdf: exportPdf,
                  onImage: exportImage,
                  onCsv: exportCsv,
                )
              : _BottomBar(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: BqButton(
                          label: l.cancel,
                          icon: Icons.close,
                          kind: BqButtonKind.outline,
                          expand: true,
                          onPressed: _busy
                              ? null
                              : () => setState(() => _pending = null),
                        ),
                      ),
                      const SizedBox(width: BqSpace.md),
                      Expanded(
                        flex: 3,
                        child: BqButton(
                          label: l.save,
                          icon: Icons.save,
                          expand: true,
                          onPressed: _busy ? null : _savePending,
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

/// Barra inferior fija con el borde fino superior, sobre el fondo de página.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child, this.busy = false});
  final Widget child;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 2,
              child: busy ? const LinearProgressIndicator() : null,
            ),
            Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BqSpace.lg,
                    BqSpace.md,
                    BqSpace.lg,
                    BqSpace.md,
                  ),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compartir y exportar: PDF, imagen y CSV, tres botones de 56 dp abajo.
class _ExportBar extends StatelessWidget {
  const _ExportBar({
    required this.busy,
    required this.onPdf,
    required this.onImage,
    required this.onCsv,
  });
  final bool busy;
  final VoidCallback onPdf;
  final VoidCallback onImage;
  final VoidCallback onCsv;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget button(
      String label,
      IconData icon,
      VoidCallback onTap,
      BqButtonKind kind,
    ) => Expanded(
      child: _ExportButton(
        label: label,
        icon: icon,
        kind: kind,
        onPressed: busy ? null : onTap,
      ),
    );
    return _BottomBar(
      busy: busy,
      child: Row(
        children: [
          button(l.exportImage, Icons.image, onImage, BqButtonKind.accent),
          const SizedBox(width: BqSpace.sm),
          button(
            l.exportPdf,
            Icons.picture_as_pdf,
            onPdf,
            BqButtonKind.primary,
          ),
          const SizedBox(width: BqSpace.sm),
          button(
            l.exportCsvShort,
            Icons.table_chart,
            onCsv,
            BqButtonKind.outline,
          ),
        ],
      ),
    );
  }
}

/// Botón de exportación: un [BqButton] cabe mal tres en una fila de móvil
/// (su relleno es de 24 dp), así que este usa el mismo aspecto con 8 dp.
class _ExportButton extends StatelessWidget {
  const _ExportButton({
    required this.label,
    required this.icon,
    required this.kind,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final BqButtonKind kind;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    final (bg, fg, side) = switch (kind) {
      BqButtonKind.accent => (t.accent, t.onAccent, Colors.transparent),
      BqButtonKind.primary => (t.brand, t.onBrand, Colors.transparent),
      _ => (t.surface, t.text, t.outline),
    };
    final enabled = onPressed != null;
    return Material(
      color: enabled ? bg : t.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BqRadius.mdAll,
        side: BorderSide(color: side),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled
            ? () {
                BqHaptics.action();
                onPressed!();
              }
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BqTouch.comfy),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BqSpace.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: enabled ? fg : t.textMuted),
                const SizedBox(width: BqSpace.sm - 2),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: enabled ? fg : t.textMuted,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    const gap = SizedBox(height: BqSpace.md);

    final scorers = SummaryPanel(
      title: l.scorers,
      icon: Icons.sports_soccer,
      child: ScorersList(scorers: s.scorers),
    );
    final cards = SummaryPanel(
      title: l.cardsTitle,
      icon: Icons.style_outlined,
      child: CardsList(cards: s.cards),
    );
    final minutes = SummaryPanel(
      title: l.minutesTable,
      icon: Icons.timer_outlined,
      caption: onEditPlayer == null ? null : l.tapToEditMinutes,
      child: MinutesChart(rows: s.rows, onTapPlayer: onEditPlayer),
    );
    final timeline = SummaryPanel(
      title: l.timelineTitle,
      icon: Icons.timeline,
      child: TimelineList(timeline: s.timeline),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SummaryScoreboard(summary: s),
        gap,
        LayoutBuilder(
          builder: (context, box) {
            // Tablet y escritorio: minutos a la izquierda; goles, tarjetas y
            // cronología a la derecha.
            if (box.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: minutes),
                  const SizedBox(width: BqSpace.md),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [scorers, gap, cards, gap, timeline],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [scorers, gap, cards, gap, minutes, gap, timeline],
            );
          },
        ),
      ],
    );
  }
}

/// Esqueleto mientras carga el partido: marcador y un bloque de barras.
class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonPulse(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(height: 150, radius: BqRadius.lg),
        SizedBox(height: BqSpace.md),
        SkeletonBox(height: 96, radius: BqRadius.md),
        SizedBox(height: BqSpace.md),
        SkeletonBox(height: 220, radius: BqRadius.md),
      ],
    ),
  );
}
