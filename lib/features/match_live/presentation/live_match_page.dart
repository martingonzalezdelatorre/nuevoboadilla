import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../domain/live_match.dart';
import '../../teams/presentation/providers.dart' show teamsProvider;
import 'event_actions.dart';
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

/// Pantalla del partido en curso: cronómetro, campo, banquillo y cambios.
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

        final teamName =
            ref
                .watch(teamsProvider)
                .value
                ?.where((t) => t.id == widget.teamId)
                .firstOrNull
                ?.name ??
            '';

        // Móviles de poca altura: cabecera y botones más compactos.
        final compact = MediaQuery.sizeOf(context).height < 720;

        final header = Column(
          children: [
            _ClockHeader(
              live: live,
              now: now,
              teamName: teamName,
              compact: compact,
            ),
            _Controls(
              live: live,
              matchId: widget.matchId,
              teamId: widget.teamId,
              compact: compact,
            ),
            if (selected != null)
              _SelectionHint(live: live, selected: selected),
          ],
        );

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

        final appBar = AppBar(
          leading: BackButton(
            onPressed: () => context.go('/teams/${widget.teamId}/matches'),
          ),
          title: Text(live.info.opponent),
          actions: [
            if (wide)
              Builder(
                builder: (c) => TextButton.icon(
                  onPressed: () => Scaffold.of(c).openEndDrawer(),
                  icon: const Icon(Icons.history),
                  label: Text(l.history),
                ),
              ),
            const SizedBox(width: 8),
          ],
        );

        // Móvil en horizontal (poca altura): el cronómetro y los botones van
        // en un panel lateral con scroll para no robar sitio a los jugadores.
        if (wide && MediaQuery.sizeOf(context).height < 520) {
          return Scaffold(
            appBar: appBar,
            endDrawer: Drawer(width: 420, child: SafeArea(child: history)),
            body: Row(
              children: [
                SizedBox(
                  width: 320,
                  child: SingleChildScrollView(child: header),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: field),
                const VerticalDivider(width: 1),
                Expanded(child: bench),
              ],
            ),
          );
        }

        if (wide) {
          return Scaffold(
            appBar: appBar,
            endDrawer: Drawer(width: 420, child: SafeArea(child: history)),
            body: Column(
              children: [
                header,
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: field),
                      const VerticalDivider(width: 1),
                      Expanded(child: bench),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Móvil: una columna con pestañas Campo / Banquillo / Historial.
        return DefaultTabController(
          length: 3,
          child: Scaffold(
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
                      child: SingleChildScrollView(child: header),
                    ),
                    TabBar(
                      tabs: [
                        Tab(text: '${l.zoneField} (${live.onField.length})'),
                        Tab(text: '${l.zoneBench} (${live.bench.length})'),
                        Tab(text: l.history),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(children: [field, bench, history]),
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

/// Cronómetro grande y marcador de la parte.
class _ClockHeader extends StatelessWidget {
  const _ClockHeader({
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

    return Container(
      width: double.infinity,
      // Marcador oscuro de alto contraste; en pausa cambia a ámbar.
      color: clock.phase == ClockPhase.paused
          ? const Color(0xFF6B4A0B)
          : AppColors.night,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          children: [
            // Marcador en tiempo real: el equipo local va a la izquierda.
            _Scoreboard(live: live, teamName: teamName, compact: compact),
            Text(
              clock.clockText(now),
              style: TextStyle(
                fontSize: compact ? 44 : 64,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(sub, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({
    required this.live,
    required this.teamName,
    this.compact = false,
  });
  final LiveMatch live;
  final String teamName;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final home = live.info.isHome;
    final left = home ? teamName : live.info.opponent;
    final right = home ? live.info.opponent : teamName;
    final leftGoals = home ? live.ourScore : live.rivalScore;
    final rightGoals = home ? live.rivalScore : live.ourScore;
    const name = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: name,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '$leftGoals - $rightGoals',
              style: TextStyle(
                fontSize: compact ? 26 : 36,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(right, overflow: TextOverflow.ellipsis, style: name),
          ),
        ],
      ),
    );
  }
}

/// Botones del cronómetro según la fase del partido.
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

    // Goles y tarjetas: disponibles mientras el partido está en marcha
    // (corriendo, en pausa o en el descanso).
    final inPlay =
        clock.phase == ClockPhase.running ||
        clock.phase == ClockPhase.paused ||
        clock.phase == ClockPhase.betweenPeriods;
    final eventButtons = <Widget>[
      if (inPlay) ...[
        FilledButton.tonalIcon(
          onPressed: () => registerGoal(context, ref, live, matchId),
          icon: const Icon(Icons.sports_soccer),
          label: Text(l.goalBtn),
        ),
        OutlinedButton(
          onPressed: () => registerOpponentGoal(context, ref, matchId),
          child: Text(l.opponentGoalBtn),
        ),
        OutlinedButton(
          onPressed: () => registerOwnGoal(context, ref, live, matchId),
          child: Text(l.ownGoalBtn),
        ),
        FilledButton.tonalIcon(
          onPressed: () => registerCard(context, ref, live, matchId),
          icon: const Icon(Icons.style),
          label: Text(l.cardBtn),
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
      padding: EdgeInsets.all(compact ? 4 : 8),
      child: Column(
        children: [
          if (eventButtons.isNotEmpty) row(eventButtons),
          if (eventButtons.isNotEmpty && buttons.isNotEmpty)
            SizedBox(height: compact ? 4 : 8),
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
      color: Theme.of(context).colorScheme.primaryContainer,
      padding: const EdgeInsets.all(8),
      child: Text(
        '${l.selectedPlayer('${p.number} ${p.player.fullName}')} · '
        '${onField ? l.pickIn : l.pickOut}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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

  /// Cambio con un toque: el primero queda seleccionado; al tocar uno de la
  /// otra zona se hace el cambio con el minuto actual. Vale en cualquier orden.
  Future<void> _tap(BuildContext context, WidgetRef ref, LivePlayer p) async {
    final phase = live.clock.phase;
    if (phase == ClockPhase.notStarted || phase == ClockPhase.finished) return;
    if (p.sentOff) return; // un expulsado no interviene en cambios
    final sel = ref.read(selectionProvider);
    final notifier = ref.read(selectionProvider.notifier);
    if (sel == null) return notifier.select(p.matchPlayerId);
    if (sel == p.matchPlayerId) return notifier.select(null);

    final other = live.playerById(sel);
    if (other == null ||
        other.isOnField(live.clock) == p.isOnField(live.clock)) {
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
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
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
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            padding: const EdgeInsets.all(8),
            children: [
              for (final p in players)
                _PlayerTile(
                  player: p,
                  minutes: MinutesCalculator.minutes(
                    p.playedSeconds(nowSecond),
                  ),
                  selected: selected == p.matchPlayerId,
                  onTap: () => _tap(context, ref, p),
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
    final scheme = Theme.of(context).colorScheme;
    final disabled = player.sentOff;
    return Card(
      elevation: selected ? 6 : 1,
      color: selected
          ? scheme.primaryContainer
          : (disabled ? scheme.surfaceContainerLowest : null),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? scheme.primary : Colors.transparent,
          width: 4,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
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
                      Text(
                        '${player.number}',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: disabled ? scheme.onSurfaceVariant : null,
                        ),
                      ),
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
              // Tarjetas junto al jugador (los botones llegan en la fase 5).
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
