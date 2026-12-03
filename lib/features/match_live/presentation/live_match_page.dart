import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../match_setup/domain/match_setup.dart';
import '../domain/live_match.dart';
import '../../teams/presentation/providers.dart' show teamsProvider;
import 'event_actions.dart';
import 'pitch_view.dart';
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

/// Ejecuta una acción del partido; devuelve false (y avisa) si no era válida.
Future<bool> runLive(
  BuildContext context,
  Future<void> Function() action,
) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on LiveException catch (e) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(liveErrorText(l, e.error))));
    return false;
  }
}

/// Pantalla del partido: campo con los titulares según la táctica, banquillo
/// con los suplentes, cronómetro (Iniciar / Descanso) y cambios.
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
        final size = MediaQuery.sizeOf(context);
        final now = ref.watch(tickProvider).value ?? DateTime.now();

        final teamName =
            ref
                .watch(teamsProvider)
                .value
                ?.where((t) => t.id == widget.teamId)
                .firstOrNull
                ?.name ??
            '';

        // Móviles (y pantallas de poca altura): cabecera y botones más
        // compactos para dejar sitio al campo y al banquillo.
        final compact = size.height < 720 || !wide;

        Widget headerWith(_ControlsPart part) => Column(
          children: [
            _ClockHeader(
              live: live,
              now: now,
              teamName: teamName,
              matchId: widget.matchId,
              compact: compact,
            ),
            _Controls(
              live: live,
              now: now,
              matchId: widget.matchId,
              teamId: widget.teamId,
              compact: compact,
              part: part,
            ),
          ],
        );
        final header = headerWith(_ControlsPart.all);

        final pitch = LivePitch(live: live, now: now, matchId: widget.matchId);
        final history = TimelineView(live: live, matchId: widget.matchId);

        final appBar = AppBar(
          leading: BackButton(
            onPressed: () => context.go('/teams/${widget.teamId}/matches'),
          ),
          title: Text(live.info.opponent),
          actions: [
            Builder(
              builder: (c) => IconButton(
                tooltip: l.history,
                onPressed: () => Scaffold.of(c).openEndDrawer(),
                icon: const Icon(Icons.history),
              ),
            ),
            const SizedBox(width: 4),
          ],
        );
        final drawer = Drawer(
          width: math.min(420, size.width * 0.9),
          child: SafeArea(child: history),
        );

        // Móvil en horizontal (poca altura): cronómetro y botones en un
        // panel lateral con scroll; campo en medio y banquillo en columna.
        if (wide && size.height < 520) {
          return Scaffold(
            appBar: appBar,
            endDrawer: drawer,
            body: Row(
              children: [
                SizedBox(
                  width: 340,
                  child: SingleChildScrollView(child: header),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pitch),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 180,
                  child: LiveBench(
                    live: live,
                    now: now,
                    matchId: widget.matchId,
                    direction: Axis.vertical,
                  ),
                ),
              ],
            ),
          );
        }

        // Tableta / escritorio: el campo a la izquierda; a la derecha, el
        // cronómetro con los botones y el banquillo.
        if (wide) {
          return Scaffold(
            appBar: appBar,
            endDrawer: drawer,
            body: Row(
              children: [
                Expanded(flex: 3, child: pitch),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 380,
                  child: Column(
                    children: [
                      Flexible(
                        flex: 0,
                        child: SingleChildScrollView(child: header),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: LiveBench(
                          live: live,
                          now: now,
                          matchId: widget.matchId,
                          direction: Axis.vertical,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Móvil en vertical: cronómetro, botones y campo en una zona con
        // scroll y el banquillo fijo como tira al pie. El campo tiene siempre
        // la misma altura (proporciones de campo), no se encoge para dejar
        // sitio a los botones: lo que no cabe se desliza.
        return Scaffold(
          appBar: appBar,
          endDrawer: drawer,
          body: LayoutBuilder(
            builder: (context, box) {
              // Barra de herramientas (50) + márgenes (18) + campo ~1,35:1.
              final pitchBlock = (box.maxWidth - 20) / 1.35 + 68;
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          headerWith(_ControlsPart.main),
                          _Controls(
                            live: live,
                            now: now,
                            matchId: widget.matchId,
                            teamId: widget.teamId,
                            compact: true,
                            part: _ControlsPart.events,
                          ),
                          SizedBox(height: pitchBlock, child: pitch),
                        ],
                      ),
                    ),
                  ),
                  LiveBench(live: live, now: now, matchId: widget.matchId),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Cronómetro grande, marcador y cuenta atrás del descanso.
class _ClockHeader extends ConsumerWidget {
  const _ClockHeader({
    required this.live,
    required this.now,
    required this.teamName,
    required this.matchId,
    this.compact = false,
  });
  final LiveMatch live;
  final DateTime now;
  final String teamName;
  final int matchId;
  final bool compact;

  /// Cambia la duración del descanso (la indica el árbitro).
  Future<void> _editBreak(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    var value = live.info.config.breakMinutes;
    final minutes = await showDialog<int>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.breakEdit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    iconSize: 28,
                    onPressed: value > 1 ? () => setState(() => value--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 100,
                    child: Text(
                      l.minutesShort(value),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    iconSize: 28,
                    onPressed: value < 30
                        ? () => setState(() => value++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in const [5, 10, 15])
                    ChoiceChip(
                      label: Text('$m'),
                      selected: value == m,
                      onSelected: (_) => setState(() => value = m),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, value),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (minutes == null || !context.mounted) return;
    await runLive(
      context,
      () => ref.read(liveRepositoryProvider).setBreakMinutes(matchId, minutes),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final clock = live.clock;
    final p = clock.current;
    final remaining = clock.breakRemaining(now);
    final totalBreak = live.info.config.breakMinutes * 60;

    // Estado en una pastilla con un punto de color.
    final (String status, Color dot) = switch (clock.phase) {
      ClockPhase.notStarted => (l.notStartedHint, Colors.white54),
      ClockPhase.running => (l.periodLabel(p!.index + 1), _liveGreen),
      ClockPhase.paused => (
        '${l.periodLabel(p!.index + 1)} · ${l.statePaused}',
        _liveAmber,
      ),
      ClockPhase.betweenPeriods => (
        '${l.periodLabel(p!.index + 1)} · ${l.stateBreak}',
        _liveGold,
      ),
      ClockPhase.finished => (l.matchFinishedLabel, Colors.white54),
    };

    final home = live.info.isHome;
    final left = home ? teamName : live.info.opponent;
    final right = home ? live.info.opponent : teamName;
    final leftGoals = home ? live.ourScore : live.rivalScore;
    final rightGoals = home ? live.rivalScore : live.ourScore;
    const nameStyle = TextStyle(
      color: Colors.white,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    final clockWidget = Text(
      clock.clockText(now),
      style: TextStyle(
        color: Colors.white,
        fontSize: compact ? 46 : 66,
        height: 1.1,
        fontWeight: FontWeight.w900,
        letterSpacing: -1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final statusChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    // En móvil, con el partido en marcha, el reloj y el estado comparten
    // línea para dejar más sitio al campo.
    final inline =
        compact &&
        clock.phase != ClockPhase.notStarted &&
        clock.phase != ClockPhase.finished;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 8 : 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2D44), Color(0xFF35567F)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Marcador en tiempo real: el equipo local va a la izquierda.
          Row(
            children: [
              Expanded(
                child: Text(
                  left,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: nameStyle,
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$leftGoals - $rightGoals',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 26 : 34,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: nameStyle,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 0 : 4),
          if (inline)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                clockWidget,
                const SizedBox(width: 14),
                Flexible(child: statusChip),
              ],
            )
          else ...[
            clockWidget,
            statusChip,
          ],
          // Con el reloj parado, el descanso corre aparte en cuenta atrás.
          if (remaining != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Material(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _editBreak(context, ref),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 14, 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              remaining == 0
                                  ? Icons.check_circle
                                  : Icons.coffee,
                              size: compact ? 20 : 24,
                              color: remaining == 0 ? _liveGreen : _liveGold,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  remaining == 0
                                      ? l.breakOver
                                      : l.breakCountdown(
                                          MatchClock.countdownText(remaining),
                                        ),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 22 : 28,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.edit,
                              size: 16,
                              color: Colors.white70,
                            ),
                          ],
                        ),
                      ),
                      LinearProgressIndicator(
                        value: totalBreak == 0
                            ? 1
                            : (1 - remaining / totalBreak).clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        color: remaining == 0 ? _liveGreen : _liveGold,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const _liveGreen = Color(0xFF6FD08C);
const _liveAmber = Color(0xFFFFC857);
const _liveGold = Color(0xFFE3B36B);

/// Qué botones se pintan: todos, solo los del cronómetro o solo goles y
/// tarjetas.
enum _ControlsPart { all, main, events }

/// Botones del cronómetro según la fase del partido:
/// Iniciar → Descanso → (cuenta atrás) → Iniciar → … → Terminar partido.
class _Controls extends ConsumerWidget {
  const _Controls({
    required this.live,
    required this.now,
    required this.matchId,
    required this.teamId,
    this.compact = false,
    this.part = _ControlsPart.all,
  });
  final LiveMatch live;
  final DateTime now;
  final int matchId;
  final int teamId;
  final bool compact;
  final _ControlsPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repo = ref.read(liveRepositoryProvider);
    final clock = live.clock;
    DateTime clockNow() => DateTime.now();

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

    // «Descanso» (hay otra parte por jugar) o «Terminar partido» (la última).
    Widget breakOrEnd({required bool primary}) {
      if (clock.hasNextPeriod) {
        final label = Text(l.liveBreak);
        void onPressed() => confirmThen(
          l.confirmEndPeriod,
          () => repo.endPeriod(matchId, clockNow()),
        );
        return primary
            ? FilledButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.coffee),
                label: label,
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.coffee),
                label: label,
              );
      }
      return FilledButton.icon(
        onPressed: () => confirmThen(
          l.confirmEndMatchLive,
          () => repo.finishMatch(matchId, clockNow()),
        ),
        icon: const Icon(Icons.sports_score),
        label: Text(l.liveEndMatch),
      );
    }

    final buttons = <Widget>[];
    switch (clock.phase) {
      case ClockPhase.notStarted:
        buttons.add(
          FilledButton.icon(
            onPressed: () => runLive(context, () async {
              await repo.startMatch(matchId, clockNow());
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
        buttons.add(breakOrEnd(primary: true));
        buttons.add(
          OutlinedButton.icon(
            onPressed: () =>
                runLive(context, () => repo.pause(matchId, clockNow())),
            icon: const Icon(Icons.pause),
            label: Text(l.livePause),
          ),
        );
      case ClockPhase.paused:
        buttons.add(
          FilledButton.icon(
            onPressed: () =>
                runLive(context, () => repo.resume(matchId, clockNow())),
            icon: const Icon(Icons.play_arrow),
            label: Text(l.liveResume),
          ),
        );
        buttons.add(breakOrEnd(primary: false));
      case ClockPhase.betweenPeriods:
        if (clock.hasNextPeriod) {
          // Mientras corre la cuenta atrás se puede saltar el descanso; al
          // acabar, el botón pasa a «Iniciar».
          final over = (clock.breakRemaining(now) ?? 0) == 0;
          void start() =>
              runLive(context, () => repo.startNextPeriod(matchId, clockNow()));
          buttons.add(
            over
                ? FilledButton.icon(
                    onPressed: start,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l.liveStartMatch),
                  )
                : OutlinedButton.icon(
                    onPressed: start,
                    icon: const Icon(Icons.skip_next),
                    label: Text(l.breakSkip),
                  ),
          );
        }
        buttons.add(
          OutlinedButton.icon(
            onPressed: () => confirmThen(
              l.confirmEndMatchLive,
              () => repo.finishMatch(matchId, clockNow()),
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

    // Lo de arriba son los botones del reloj; lo que sigue (deshacer, terminar
    // antes) es secundario y, en el móvil en vertical, va con goles y tarjetas.
    final mainCount = buttons.length;

    // Deshacer último cambio (solo con el partido en curso).
    final canUndo =
        clock.phase != ClockPhase.notStarted &&
        clock.phase != ClockPhase.finished &&
        live.events.any((e) => e.type == EventType.substitution);
    if (canUndo) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: () => runLive(
            context,
            () => repo.undoLastSubstitution(matchId, clockNow()),
          ),
          icon: const Icon(Icons.undo),
          label: Text(l.undoSub),
        ),
      );
    }
    // Terminar el partido antes de tiempo, en mitad de una parte.
    if ((clock.phase == ClockPhase.running ||
            clock.phase == ClockPhase.paused) &&
        clock.hasNextPeriod) {
      buttons.add(
        TextButton(
          onPressed: () => confirmThen(
            l.confirmEndMatchLive,
            () => repo.finishMatch(matchId, clockNow()),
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

    final secondary = buttons.sublist(mainCount);
    final shownEvents = switch (part) {
      _ControlsPart.main => <Widget>[],
      _ControlsPart.events => [...eventButtons, ...secondary],
      _ControlsPart.all => eventButtons,
    };
    final shownMain = switch (part) {
      _ControlsPart.main => buttons.sublist(0, mainCount),
      _ControlsPart.events => <Widget>[],
      _ControlsPart.all => buttons,
    };
    if (shownMain.isEmpty && shownEvents.isEmpty) {
      return const SizedBox.shrink();
    }
    Widget row(List<Widget> children) => Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: children,
    );
    // Solo los goles y tarjetas (móvil en vertical): una única fila que se
    // desliza, para que ocupe poca altura y nunca quede tapada.
    final Widget content = part == _ControlsPart.events
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                for (final b in shownEvents)
                  Padding(padding: const EdgeInsets.only(right: 8), child: b),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsets.all(compact ? 4 : 8),
            child: Column(
              children: [
                if (shownEvents.isNotEmpty) row(shownEvents),
                if (shownEvents.isNotEmpty && shownMain.isNotEmpty)
                  SizedBox(height: compact ? 4 : 8),
                if (shownMain.isNotEmpty) row(shownMain),
              ],
            ),
          );
    // Botones en forma de píldora; en compacto, algo más bajos y con menos
    // relleno (siguen siendo de 44 dp de alto, por encima del mínimo táctil).
    final style = ButtonStyle(
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      minimumSize: WidgetStatePropertyAll(Size(48, compact ? 44 : 52)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: compact ? 15 : 17, fontWeight: FontWeight.w700),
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
