import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../app/design/bq_tokens.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../domain/live_match.dart';
import '../../teams/presentation/providers.dart' show teamsProvider;
import 'live_action_bar.dart';
import 'live_pitch.dart';
import 'live_scoreboard.dart';
import 'live_stats_view.dart';
import 'providers.dart';
import 'timeline_view.dart';

/// Texto traducido de un error de la lógica del partido.
String liveErrorText(AppLocalizations l, LiveError e) => switch (e) {
  LiveError.setupNotReady => l.errSetupNotReady,
  LiveError.invalidPhase => l.errInvalidPhase,
  LiveError.notInProgress => l.errNotInProgress,
  LiveError.playerNotOnField => l.errPlayerNotOnField,
  LiveError.playerNotAvailable => l.errPlayerNotAvailable,
  LiveError.reentryNotAllowed => l.errReentry,
  LiveError.nothingToUndo => l.errNothingToUndo,
  LiveError.undoNotPossible => l.errUndoNotPossible,
  LiveError.invalidMinute => l.errInvalidMinute,
  LiveError.invalidStints => l.errInvalidStints,
};

/// Ejecuta una acción mostrando el error (si lo hay) en un SnackBar.
Future<void> runLive(
  BuildContext context,
  Future<void> Function() action,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on LiveException catch (e) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(liveErrorText(l, e.error))));
  }
}

/// Pantalla del partido en curso: marcador y cronómetro fijos arriba, campo
/// y banquillo, cronología y estadísticas, y las acciones rápidas abajo, al
/// alcance del pulgar.
class LiveMatchPage extends ConsumerStatefulWidget {
  const LiveMatchPage({super.key, required this.teamId, required this.matchId});
  final int teamId;
  final int matchId;

  @override
  ConsumerState<LiveMatchPage> createState() => _LiveMatchPageState();
}

class _LiveMatchPageState extends ConsumerState<LiveMatchPage> {
  bool _awake = false;

  /// Pantalla siempre encendida mientras el partido está en juego.
  Future<void> _syncWakelock(bool inProgress) async {
    if (inProgress == _awake) return;
    _awake = inProgress;
    try {
      inProgress ? await WakelockPlus.enable() : await WakelockPlus.disable();
    } catch (_) {
      // Plataforma sin soporte: no es crítico.
    }
  }

  @override
  void dispose() {
    // Sin await: el error de plataforma (si lo hay) se captura en el Future.
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    final state = ref.watch(liveMatchProvider(widget.matchId));

    return state.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (live) {
        _syncWakelock(live.info.status == MatchStatus.inProgress);
        final wide = isWide(context);
        final now = ref.watch(tickProvider).value ?? DateTime.now();
        final height = MediaQuery.sizeOf(context).height;

        final teamName =
            ref
                .watch(teamsProvider)
                .value
                ?.where((t) => t.id == widget.teamId)
                .firstOrNull
                ?.name ??
            '';

        // Móviles de poca altura: marcador más bajo.
        final compact = height < 720;

        Widget scoreboard() => LiveScoreboard(
          live: live,
          now: now,
          teamName: teamName,
          compact: compact,
          onBack: () => context.go('/teams/${widget.teamId}/matches'),
        );
        Widget bar({bool vertical = false}) => LiveActionBar(
          live: live,
          matchId: widget.matchId,
          teamId: widget.teamId,
          vertical: vertical,
        );
        final tabH = compact ? BqTouch.min - 8 : BqTouch.min;
        final field = LiveField(live: live, now: now, matchId: widget.matchId);
        final history = TimelineView(live: live, matchId: widget.matchId);
        final stats = LiveStatsView(live: live, now: now);

        // Móvil en horizontal (poca altura): el campo ocupa todo el alto, el
        // marcador y los eventos van en el centro y las acciones en una
        // columna al lado.
        if (wide && height < 520) {
          return Scaffold(
            backgroundColor: t.background,
            body: SafeArea(
              child: Row(
                children: [
                  Expanded(child: field),
                  SizedBox(
                    width: 300,
                    child: DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: BqSpace.sm),
                            child: scoreboard(),
                          ),
                          Expanded(
                            child: _EventsTabs(history: history, stats: stats),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 128, child: bar(vertical: true)),
                ],
              ),
            ),
          );
        }

        // Tablet, escritorio y web: campo y banquillo a un lado; cronología
        // y estadísticas siempre visibles al otro.
        if (wide) {
          return Scaffold(
            backgroundColor: t.background,
            bottomNavigationBar: bar(),
            body: SafeArea(
              bottom: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            BqSpace.md,
                            BqSpace.md,
                            BqSpace.md,
                            0,
                          ),
                          child: scoreboard(),
                        ),
                        Expanded(child: field),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        0,
                        BqSpace.md,
                        BqSpace.md,
                        BqSpace.sm,
                      ),
                      child: DefaultTabController(
                        length: 2,
                        child: _EventsTabs(history: history, stats: stats),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Móvil: marcador fijo arriba, pestañas Campo / Cronología /
        // Estadísticas y la barra de acciones abajo.
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: t.background,
            bottomNavigationBar: bar(),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BqSpace.md,
                      BqSpace.sm,
                      BqSpace.md,
                      0,
                    ),
                    child: scoreboard(),
                  ),
                  TabBar(
                    tabs: [
                      Tab(text: l.liveTabField, height: tabH),
                      Tab(text: l.liveTabTimeline, height: tabH),
                      Tab(text: l.statsTitle, height: tabH),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        field,
                        _Panel(child: history),
                        _Panel(child: stats),
                      ],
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

/// Superficie con borde fino que envuelve cronología y estadísticas.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bq;
    return Padding(
      padding: const EdgeInsets.all(BqSpace.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BqRadius.lgAll,
          border: Border.all(color: t.outline),
        ),
        child: ClipRRect(borderRadius: BqRadius.lgAll, child: child),
      ),
    );
  }
}

/// Pestañas Cronología / Estadísticas dentro de una superficie (tablet y
/// móvil apaisado). Necesita un [DefaultTabController] de 2 pestañas.
class _EventsTabs extends StatelessWidget {
  const _EventsTabs({required this.history, required this.stats});
  final Widget history;
  final Widget stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.bq;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BqRadius.lgAll,
        border: Border.all(color: t.outline),
      ),
      child: ClipRRect(
        borderRadius: BqRadius.lgAll,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: l.liveTabTimeline),
                Tab(text: l.statsTitle),
              ],
            ),
            Expanded(child: TabBarView(children: [history, stats])),
          ],
        ),
      ),
    );
  }
}
