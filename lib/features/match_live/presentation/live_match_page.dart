import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/widgets/page_frame.dart';
import '../../../app/widgets/pitch_lines.dart';
import '../../../app/widgets/pitch_view.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../domain/live_match.dart';
import '../../teams/presentation/providers.dart' show teamsProvider;
import 'event_actions.dart';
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

/// Pantalla del partido en curso: marcador, cronómetro, acciones rápidas,
/// campo, banquillo, cronología y estadísticas.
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
    final state = ref.watch(liveMatchProvider(widget.matchId));

    return state.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (live) {
        _syncWakelock(live.info.status == MatchStatus.inProgress);
        final wide = isWide(context);
        final now = ref.watch(tickProvider).value ?? DateTime.now();
        final selected = ref.watch(selectionProvider);
        final height = MediaQuery.sizeOf(context).height;

        final teamName =
            ref
                .watch(teamsProvider)
                .value
                ?.where((t) => t.id == widget.teamId)
                .firstOrNull
                ?.name ??
            '';

        // Móviles de poca altura: cabecera y botones más compactos.
        final compact = height < 720;

        final header = _MatchHeader(
          live: live,
          now: now,
          teamName: teamName,
          compact: compact,
        );
        final controls = _Controls(
          live: live,
          matchId: widget.matchId,
          teamId: widget.teamId,
          compact: compact,
        );
        final hint = selected == null
            ? const SizedBox.shrink()
            : _SelectionHint(live: live, selected: selected);

        final field = _Zone(
          live: live,
          now: now,
          matchId: widget.matchId,
          onField: true,
        );
        final bench = _Zone(
          live: live,
          now: now,
          matchId: widget.matchId,
          onField: false,
        );
        final history = TimelineView(live: live, matchId: widget.matchId);
        final stats = LiveStatsView(live: live, now: now);

        final appBar = AppBar(
          leading: BackButton(
            onPressed: () => context.go('/teams/${widget.teamId}/matches'),
          ),
          title: Text(live.info.opponent),
        );

        // Móvil en horizontal (poca altura): cabecera y botones en un panel
        // lateral con scroll para no robar sitio a los jugadores.
        if (wide && height < 520) {
          return Scaffold(
            backgroundColor: Theme.of(context).pageColor,
            appBar: appBar,
            body: Row(
              children: [
                SizedBox(
                  width: 340,
                  child: SingleChildScrollView(
                    child: Column(children: [header, controls, hint]),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: field),
                const VerticalDivider(width: 1),
                Expanded(child: bench),
              ],
            ),
          );
        }

        // Tablet, escritorio y web: campo y banquillo a la izquierda;
        // cronología y estadísticas siempre visibles a la derecha.
        if (wide) {
          return Scaffold(
            backgroundColor: Theme.of(context).pageColor,
            appBar: appBar,
            body: Column(
              children: [
                header,
                controls,
                hint,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _FieldPanel(
                            live: live,
                            now: now,
                            matchId: widget.matchId,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 4,
                          child: DefaultTabController(
                            length: 2,
                            child: SurfaceCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  const TabBar(
                                    tabs: [
                                      Tab(text: 'Cronología'),
                                      Tab(text: 'Estadísticas'),
                                    ],
                                  ),
                                  Expanded(
                                    child: TabBarView(
                                      children: [history, stats],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Móvil: cabecera arriba y pestañas Campo / Banquillo / Cronología /
        // Estadísticas.
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            backgroundColor: Theme.of(context).pageColor,
            appBar: appBar,
            // Con el menú inferior fijo, en móviles pequeños la cabecera podía
            // dejar sin sitio a los jugadores: se limita para reservar un
            // mínimo a la zona y, si no cabe, la cabecera hace scroll.
            body: LayoutBuilder(
              builder: (context, box) {
                const tabBarHeight = 48.0;
                const minZone = 200.0;
                final maxHeader = (box.maxHeight - tabBarHeight - minZone)
                    .clamp(0.0, double.infinity);
                return Column(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxHeader),
                      child: SingleChildScrollView(
                        child: Column(children: [header, controls, hint]),
                      ),
                    ),
                    TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(text: '${l.zoneField} (${live.onField.length})'),
                        Tab(text: '${l.zoneBench} (${live.bench.length})'),
                        Tab(text: 'Cronología'),
                        Tab(text: 'Estadísticas'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [field, bench, history, stats],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Marcador, escudos y cronómetro sobre un fondo oscuro; en pausa, ámbar.
class _MatchHeader extends StatelessWidget {
  const _MatchHeader({
    required this.live,
    required this.now,
    required this.teamName,
    this.compact = false,
  });
  final LiveMatch live;
  final DateTime now;
  final String teamName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final clock = live.clock;
    final p = clock.current;

    final String sub = switch (clock.phase) {
      ClockPhase.notStarted => l.notStartedHint,
      ClockPhase.running => l.periodLabel(p!.index + 1),
      ClockPhase.paused => '${l.periodLabel(p!.index + 1)} · ${l.statePaused}',
      ClockPhase.betweenPeriods =>
        '${l.periodLabel(p!.index + 1)} · ${l.stateBreak}',
      ClockPhase.finished => l.matchFinishedLabel,
    };

    final home = live.info.isHome;
    final left = home ? teamName : live.info.opponent;
    final right = home ? live.info.opponent : teamName;
    final leftGoals = home ? live.ourScore : live.rivalScore;
    final rightGoals = home ? live.rivalScore : live.ourScore;

    Widget side(String name) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CrestRing(
          highlight: name == teamName,
          child: TeamAvatar(
            name.isEmpty ? '?' : name,
            size: compact ? 32 : 48,
            onDark: true,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    final paused = clock.phase == ClockPhase.paused;
    return Container(
      width: double.infinity,
      color: paused ? const Color(0xFF6B4A0B) : AppColors.night,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: PitchLinesPainter()),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 8 : 14,
              horizontal: 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: side(left)),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$leftGoals - $rightGoals',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 38 : 56,
                        height: 1.0,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: paused ? AppColors.amber : AppColors.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            paused ? Icons.pause : Icons.timer_outlined,
                            size: compact ? 16 : 20,
                            color: AppColors.night,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            clock.clockText(now),
                            style: TextStyle(
                              color: AppColors.night,
                              fontSize: compact ? 22 : 30,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sub,
                      style: const TextStyle(
                        color: Color(0xFF9FB3C8),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                Expanded(child: side(right)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Acciones rápidas (gol, tarjeta, lesión...) y botones del cronómetro según
/// la fase del partido.
class _Controls extends ConsumerWidget {
  const _Controls({
    required this.live,
    required this.matchId,
    required this.teamId,
    this.compact = false,
  });
  final LiveMatch live;
  final int matchId;
  final int teamId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(liveRepositoryProvider);
    final clock = live.clock;
    DateTime now() => DateTime.now();

    Future<void> confirmThen(String msg, Future<void> Function() action) async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(msg),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l.confirm),
            ),
          ],
        ),
      );
      if (ok == true && context.mounted) await runLive(context, action);
    }

    final buttons = <Widget>[];
    switch (clock.phase) {
      case ClockPhase.notStarted:
        buttons.add(
          FilledButton.icon(
            onPressed: () => runLive(context, () async {
              await repo.startMatch(matchId, now());
            }),
            icon: const Icon(Icons.play_arrow),
            label: Text(l.liveStartMatch),
          ),
        );
        // Si la preparación no está lista, permite volver a editarla.
        buttons.add(
          OutlinedButton(
            onPressed: () => context.go('/teams/$teamId/matches/$matchId'),
            child: Text(l.prepareMatch),
          ),
        );
      case ClockPhase.running:
        buttons.add(
          FilledButton.icon(
            onPressed: () => runLive(context, () => repo.pause(matchId, now())),
            icon: const Icon(Icons.pause),
            label: Text(l.livePause),
          ),
        );
        buttons.add(
          OutlinedButton.icon(
            onPressed: () => confirmThen(
              l.confirmEndPeriod,
              () => repo.endPeriod(matchId, now()),
            ),
            icon: const Icon(Icons.flag),
            label: Text(l.liveEndPeriod),
          ),
        );
      case ClockPhase.paused:
        buttons.add(
          FilledButton.icon(
            onPressed: () =>
                runLive(context, () => repo.resume(matchId, now())),
            icon: const Icon(Icons.play_arrow),
            label: Text(l.liveResume),
          ),
        );
        buttons.add(
          OutlinedButton.icon(
            onPressed: () => confirmThen(
              l.confirmEndPeriod,
              () => repo.endPeriod(matchId, now()),
            ),
            icon: const Icon(Icons.flag),
            label: Text(l.liveEndPeriod),
          ),
        );
      case ClockPhase.betweenPeriods:
        if (clock.hasNextPeriod) {
          buttons.add(
            FilledButton.icon(
              onPressed: () =>
                  runLive(context, () => repo.startNextPeriod(matchId, now())),
              icon: const Icon(Icons.play_arrow),
              label: Text(l.liveStartPeriod(clock.periods.length + 1)),
            ),
          );
        }
        buttons.add(
          OutlinedButton.icon(
            onPressed: () => confirmThen(
              l.confirmEndMatchLive,
              () => repo.finishMatch(matchId, now()),
            ),
            icon: const Icon(Icons.sports_score),
            label: Text(l.liveEndMatch),
          ),
        );
      case ClockPhase.finished:
        buttons.add(
          FilledButton.icon(
            onPressed: () =>
                context.go('/teams/$teamId/matches/$matchId/summary'),
            icon: const Icon(Icons.summarize),
            label: Text(l.viewSummary),
          ),
        );
    }

    // Deshacer último cambio (solo con el partido en curso).
    final canUndo =
        clock.phase != ClockPhase.notStarted &&
        clock.phase != ClockPhase.finished &&
        live.events.any((e) => e.type == EventType.substitution);
    if (canUndo) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () =>
              runLive(context, () => repo.undoLastSubstitution(matchId, now())),
          icon: const Icon(Icons.undo),
          label: Text(l.undoSub),
        ),
      );
    }
    // Terminar el partido en mitad de una parte.
    if (clock.phase == ClockPhase.running || clock.phase == ClockPhase.paused) {
      buttons.add(
        TextButton(
          onPressed: () => confirmThen(
            l.confirmEndMatchLive,
            () => repo.finishMatch(matchId, now()),
          ),
          child: Text(l.liveEndMatch),
        ),
      );
    }

    // Goles, tarjetas y lesiones: disponibles mientras el partido está en
    // marcha (corriendo, en pausa o en el descanso).
    final inPlay =
        clock.phase == ClockPhase.running ||
        clock.phase == ClockPhase.paused ||
        clock.phase == ClockPhase.betweenPeriods;
    Widget quick(
      IconData icon,
      String label,
      Color color,
      VoidCallback onTap, {
      bool solid = false,
    }) => FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: solid ? color : color.withAlpha(30),
        foregroundColor: solid ? Colors.white : color,
      ),
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
    );
    final eventButtons = <Widget>[
      if (inPlay) ...[
        quick(
          Icons.sports_soccer,
          l.goalBtn,
          AppColors.greenStrong,
          () => registerGoal(context, ref, live, matchId),
          solid: true,
        ),
        quick(
          Icons.sports_soccer_outlined,
          l.opponentGoalBtn,
          AppColors.rose,
          () => registerOpponentGoal(context, ref, matchId),
        ),
        quick(
          Icons.undo,
          l.ownGoalBtn,
          AppColors.amber,
          () => registerOwnGoal(context, ref, live, matchId),
        ),
        quick(
          Icons.style,
          l.cardBtn,
          AppColors.amber,
          () => registerCard(context, ref, live, matchId),
        ),
        quick(
          Icons.healing,
          l.injuryBtn,
          AppColors.violet,
          () => registerInjury(context, ref, live, matchId),
        ),
      ],
    ];

    if (buttons.isEmpty && eventButtons.isEmpty) return const SizedBox.shrink();
    Widget row(List<Widget> children) => Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: children,
    );
    final content = Padding(
      padding: EdgeInsets.all(compact ? 6 : 10),
      child: Column(
        children: [
          if (eventButtons.isNotEmpty) row(eventButtons),
          if (eventButtons.isNotEmpty && buttons.isNotEmpty)
            SizedBox(height: compact ? 6 : 8),
          if (buttons.isNotEmpty) row(buttons),
        ],
      ),
    );
    if (!compact) return content;

    // Compacto: botones algo más bajos y con menos relleno (siguen siendo
    // de 44 dp de alto, por encima del mínimo táctil recomendado).
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(style: style),
        outlinedButtonTheme: OutlinedButtonThemeData(style: style),
        textButtonTheme: TextButtonThemeData(style: style),
      ),
      child: content,
    );
  }
}

/// Aviso de a quién se ha seleccionado y qué falta por elegir.
class _SelectionHint extends StatelessWidget {
  const _SelectionHint({required this.live, required this.selected});
  final LiveMatch live;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = live.playerById(selected);
    if (p == null) return const SizedBox.shrink();
    final onField = p.isOnField(live.clock);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.green.withAlpha(36),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.green),
      ),
      padding: const EdgeInsets.all(10),
      child: Text(
        '${l.selectedPlayer('${p.number} ${p.player.fullName}')} · '
        '${onField ? l.pickIn : l.pickOut}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Cambio con un toque: el primero queda seleccionado; al tocar uno de la otra
/// zona se hace el cambio con el minuto actual. Vale en cualquier orden.
Future<void> _selectOrSwap(
  BuildContext context,
  WidgetRef ref,
  LiveMatch live,
  int matchId,
  LivePlayer p,
) async {
  final phase = live.clock.phase;
  if (phase == ClockPhase.notStarted || phase == ClockPhase.finished) return;
  if (p.sentOff) return; // un expulsado no interviene en cambios
  final sel = ref.read(selectionProvider);
  final notifier = ref.read(selectionProvider.notifier);
  if (sel == null) return notifier.select(p.matchPlayerId);
  if (sel == p.matchPlayerId) return notifier.select(null);

  final other = live.playerById(sel);
  if (other == null || other.isOnField(live.clock) == p.isOnField(live.clock)) {
    // Misma zona: cambia la selección.
    return notifier.select(p.matchPlayerId);
  }
  final out = other.isOnField(live.clock) ? other : p;
  final inn = other.isOnField(live.clock) ? p : other;
  notifier.select(null);
  await runLive(
    context,
    () => ref
        .read(liveRepositoryProvider)
        .substitute(
          matchId,
          out.matchPlayerId,
          inn.matchPlayerId,
          DateTime.now(),
        ),
  );
}

/// Campo táctico con los jugadores en juego y, debajo, el banquillo. Tocar a
/// uno del campo y a uno del banquillo (o al revés) hace el cambio.
class _FieldPanel extends ConsumerWidget {
  const _FieldPanel({
    required this.live,
    required this.now,
    required this.matchId,
  });
  final LiveMatch live;
  final DateTime now;
  final int matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final selected = ref.watch(selectionProvider);
    final nowSecond = live.clock.secondAt(now);
    String minutes(LivePlayer p) =>
        "${MinutesCalculator.minutes(p.playedSeconds(nowSecond))}'";
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: ListView(
        children: [
          SectionHeader(
            '${l.zoneField} (${live.onField.length})',
            icon: Icons.stadium_outlined,
          ),
          const SizedBox(height: 10),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: PitchView(
                aspectRatio: 0.95,
                players: [
                  for (final p in live.onField)
                    PitchPlayer(
                      number: p.number,
                      name: p.player.firstName,
                      position: p.player.position,
                      highlight: p.yellowCount > 0,
                      selected: selected == p.matchPlayerId,
                      caption: minutes(p),
                      onTap: () =>
                          _selectOrSwap(context, ref, live, matchId, p),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            '${l.zoneBench} (${live.bench.length})',
            icon: Icons.event_seat_outlined,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in live.bench)
                SizedBox(
                  width: 112,
                  height: 112,
                  child: _PlayerTile(
                    player: p,
                    minutes: MinutesCalculator.minutes(
                      p.playedSeconds(nowSecond),
                    ),
                    selected: selected == p.matchPlayerId,
                    onTap: () => _selectOrSwap(context, ref, live, matchId, p),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Zona de jugadores: EN EL CAMPO o BANQUILLO.
class _Zone extends ConsumerWidget {
  const _Zone({
    required this.live,
    required this.now,
    required this.matchId,
    required this.onField,
  });
  final LiveMatch live;
  final DateTime now;
  final int matchId;
  final bool onField;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final players = onField ? live.onField : live.bench;
    final selected = ref.watch(selectionProvider);
    final nowSecond = live.clock.secondAt(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: Text(
            '${onField ? l.zoneField : l.zoneBench} (${players.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          // Alto fijo por tarjeta: así el contenido nunca se desborda aunque
          // la zona sea estrecha (móvil pequeño) y se reparte en 2-3 columnas.
          child: GridView(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              mainAxisExtent: 132,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            padding: const EdgeInsets.all(12),
            children: [
              for (final p in players)
                _PlayerTile(
                  player: p,
                  minutes: MinutesCalculator.minutes(
                    p.playedSeconds(nowSecond),
                  ),
                  selected: selected == p.matchPlayerId,
                  onTap: () => _selectOrSwap(context, ref, live, matchId, p),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    required this.player,
    required this.minutes,
    required this.selected,
    required this.onTap,
  });
  final LivePlayer player;
  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disabled = player.sentOff;
    final radius = BorderRadius.circular(16);
    return Material(
      color: selected
          ? AppColors.green.withAlpha(theme.isDark ? 50 : 36)
          : disabled
          ? scheme.surfaceContainerHighest
          : theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.green : scheme.outlineVariant,
          width: selected ? 3 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              Center(
                // FittedBox: si el texto del sistema es muy grande, se reduce
                // en lugar de desbordar.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: disabled ? scheme.outline : AppColors.night,
                        ),
                        child: Text(
                          '${player.number}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        player.player.firstName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (player.player.lastName.isNotEmpty)
                        Text(
                          player.player.lastName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        disabled ? l.sentOffLabel : l.minutesShort(minutes),
                        style: TextStyle(
                          fontSize: 14,
                          color: disabled
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Tarjetas junto al jugador.
              Positioned(
                right: 0,
                top: 0,
                child: Row(
                  children: [
                    if (player.yellowCount > 0) const _CardIcon(Colors.amber),
                    if (player.sentOff) const _CardIcon(Colors.red),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 20,
    margin: const EdgeInsets.only(left: 3),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}
