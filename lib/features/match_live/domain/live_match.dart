import 'dart:math' as math;

import '../../match_setup/domain/match_setup.dart';
import '../../teams/domain/team.dart';
import 'formation.dart';

// ---------------------------------------------------------------------------
// RELOJ DEL PARTIDO
// ---------------------------------------------------------------------------
// El tiempo NUNCA se acumula contando ticks: se calcula siempre a partir de
// marcas de tiempo guardadas (inicio de la parte + pausas). Así es correcto
// aunque la app pase a segundo plano, se bloquee la pantalla o se recargue.
//
// Convención de "segundos de partido" (los que se guardan en BBDD):
//   segundo = índiceParte * minutosParte * 60 + segundosJugadosEnLaParte
// Es decir, la 2.ª parte empieza SIEMPRE en el minuto configurado (p. ej. 35'),
// aunque la 1.ª se alargara. El tiempo añadido de una parte solapa en
// coordenadas con el inicio de la siguiente, pero no se duplica: los minutos
// jugados se calculan como suma de duraciones de tramos (salida - entrada)
// y cada tramo pertenece a una única parte.

/// Pausa dentro de una parte.
class PauseSpan {
  const PauseSpan(this.pausedAt, [this.resumedAt]);
  final DateTime pausedAt;
  final DateTime? resumedAt; // null = pausa abierta
}

/// Una parte con sus marcas de tiempo reales.
class PeriodState {
  const PeriodState({
    this.id = 0,
    required this.index,
    required this.startedAt,
    this.endedAt,
    this.pauses = const [],
  });
  final int id; // id en BBDD (0 si no aplica)
  final int index;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<PauseSpan> pauses;
}

enum ClockPhase { notStarted, running, paused, betweenPeriods, finished }

class MatchClock {
  const MatchClock({
    required this.config,
    required this.periods,
    this.finished = false,
  });

  final MatchConfig config;
  final List<PeriodState> periods;
  final bool finished;

  int get periodSeconds => config.periodMinutes * 60;

  /// Segundo de partido en el que empieza la parte [index].
  int offsetOf(int index) => index * periodSeconds;

  PeriodState? get current => periods.isEmpty ? null : periods.last;

  ClockPhase get phase {
    if (finished) return ClockPhase.finished;
    final p = current;
    if (p == null) return ClockPhase.notStarted;
    if (p.endedAt != null) return ClockPhase.betweenPeriods;
    if (p.pauses.isNotEmpty && p.pauses.last.resumedAt == null) {
      return ClockPhase.paused;
    }
    return ClockPhase.running;
  }

  /// Hay una parte siguiente por jugar.
  bool get hasNextPeriod => periods.length < config.numPeriods;

  /// Segundos que le quedan al descanso en [now] (0 cuando ya ha terminado).
  /// Null si no se está en un descanso con otra parte por jugar. La cuenta
  /// sale de cuándo acabó la parte, así que no depende de que la app siga
  /// abierta.
  int? breakRemaining(DateTime now) {
    final p = current;
    if (phase != ClockPhase.betweenPeriods || !hasNextPeriod || p == null) {
      return null;
    }
    final end = p.endedAt!.add(Duration(minutes: config.breakMinutes));
    final ms = end.difference(now).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  /// "09:41" para una cuenta atrás.
  static String countdownText(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Segundos jugados dentro de la parte [p] en el instante [now]
  /// (descontando las pausas).
  int elapsedInPeriod(PeriodState p, DateTime now) {
    final end = p.endedAt ?? now;
    var pausedMs = 0;
    for (final s in p.pauses) {
      final until = s.resumedAt ?? end;
      if (until.isAfter(s.pausedAt)) {
        pausedMs += until.difference(s.pausedAt).inMilliseconds;
      }
    }
    final ms = end.difference(p.startedAt).inMilliseconds - pausedMs;
    return math.max(0, ms ~/ 1000);
  }

  /// Segundo de partido actual (congelado entre partes).
  int secondAt(DateTime now) {
    final p = current;
    if (p == null) return 0;
    return offsetOf(p.index) + elapsedInPeriod(p, now);
  }

  /// Segundo de partido en el que terminó la parte [p] (debe estar cerrada).
  int periodEndSecond(PeriodState p) =>
      offsetOf(p.index) + elapsedInPeriod(p, p.endedAt!);

  /// Texto del cronómetro: "12:34" o, pasado el tiempo de la parte, "35+2".
  String clockText(DateTime now) {
    final p = current;
    if (p == null) return '00:00';
    return formatClock(secondAt(now), p.index);
  }

  String formatClock(int second, int period) {
    final regularEnd = (period + 1) * periodSeconds;
    if (second <= regularEnd) {
      final m = (second ~/ 60).toString().padLeft(2, '0');
      final s = (second % 60).toString().padLeft(2, '0');
      return '$m:$s';
    }
    final added = ((second - regularEnd) / 60).ceil();
    return '${(period + 1) * config.periodMinutes}+$added';
  }

  /// Minuto para históricos: "22'" o "35+2'" si cae en tiempo añadido.
  String minuteLabel(int second, int period) {
    final regularEnd = (period + 1) * periodSeconds;
    if (second <= regularEnd) return "${second ~/ 60}'";
    final added = ((second - regularEnd) / 60).ceil();
    return "${(period + 1) * config.periodMinutes}+$added'";
  }
}

// ---------------------------------------------------------------------------
// ESTADO EN VIVO
// ---------------------------------------------------------------------------

/// Tramo de un jugador en el campo.
class Stint {
  const Stint({
    required this.id,
    required this.matchPlayerId,
    required this.period,
    required this.enter,
    this.exit,
    this.closedByPeriod = false,
  });
  final int id;
  final int matchPlayerId;
  final int period;
  final int enter;
  final int? exit; // null = abierto
  final bool closedByPeriod;

  bool get isOpen => exit == null;
}

enum EventType {
  substitution,
  goal,
  opponentGoal,
  ownGoal,
  yellow,
  red;

  static EventType parse(String s) =>
      EventType.values.firstWhere((e) => e.name == s);
}

class LiveEvent {
  const LiveEvent({
    required this.id,
    required this.type,
    required this.second,
    required this.period,
    this.matchPlayer1Id,
    this.matchPlayer2Id,
    this.stintOutId,
    this.stintInId,
  });
  final int id;
  final EventType type;
  final int second;
  final int period;

  /// substitution: 1 = sale, 2 = entra. goal: 1 = goleador, 2 = asistente.
  final int? matchPlayer1Id;
  final int? matchPlayer2Id;
  final int? stintOutId;
  final int? stintInId;
}

/// Jugador convocado con sus tramos.
class LivePlayer {
  const LivePlayer({
    required this.matchPlayerId,
    required this.player,
    this.matchNumber,
    required this.role,
    this.sentOff = false,
    this.yellowCount = 0,
    this.slot,
    this.stints = const [],
  });
  final int matchPlayerId;
  final Player player;
  final int? matchNumber;
  final PlayerRole role;
  final bool sentOff;
  final int yellowCount;

  /// Posición fijada en la táctica (índice en [Formation.coordinates]);
  /// null = se coloca automáticamente según su posición habitual.
  final int? slot;
  final List<Stint> stints; // ordenados por id

  int get number => matchNumber ?? player.defaultNumber;

  /// ¿Está ahora mismo en el campo?
  /// - con un tramo abierto, sí;
  /// - en el descanso entre partes, también si su último tramo se cerró por
  ///   fin de parte de la última parte jugada (volverá a salir al campo).
  bool isOnField(MatchClock clock) {
    if (sentOff || stints.isEmpty) return false;
    final last = stints.last;
    if (last.isOpen) return true;
    return clock.phase == ClockPhase.betweenPeriods &&
        last.closedByPeriod &&
        last.period == clock.current!.index;
  }

  /// Segundos totales jugados: suma de todos sus tramos. Los abiertos cuentan
  /// hasta [nowSecond].
  int playedSeconds(int nowSecond) => MinutesCalculator.playedSeconds(
    stints.map((s) => (s.enter, s.exit)),
    nowSecond,
  );
}

class LiveMatch {
  const LiveMatch({
    required this.info,
    required this.clock,
    required this.players,
    required this.events,
  });
  final MatchInfo info;
  final MatchClock clock;
  final List<LivePlayer> players; // ordenados por dorsal
  final List<LiveEvent> events; // ordenados por parte, segundo, id

  List<LivePlayer> get onField =>
      players.where((p) => p.isOnField(clock)).toList();

  /// Táctica en uso (la elegida o, si no encaja, la de por defecto).
  Formation get formation =>
      Formation.resolve(info.formation, info.config.playersOnField);

  /// ¿Está el jugador en el campo de la pantalla? Antes de empezar aún no
  /// hay tramos: los titulares de la convocatoria ya se ven sobre el campo.
  bool onPitch(LivePlayer p) => clock.phase == ClockPhase.notStarted
      ? p.role == PlayerRole.starter
      : p.isOnField(clock);

  /// Jugadores sobre el campo, uno por posición de la táctica (null = hueco).
  List<LivePlayer?> get lineup =>
      arrangeLineup(formation, players.where(onPitch).toList());

  /// Jugadores en el banquillo (incluye expulsados), por dorsal.
  List<LivePlayer> get benchPlayers =>
      players.where((p) => !onPitch(p)).toList();

  /// Banquillo: convocados que no están en el campo (incluye expulsados).
  List<LivePlayer> get bench =>
      players.where((p) => !p.isOnField(clock)).toList();

  /// Goles a favor: los marcados por nuestros jugadores.
  int get ourScore =>
      info.importedOurScore ??
      events.where((e) => e.type == EventType.goal).length;

  /// Goles del rival: los suyos más los que metemos en propia puerta.
  int get rivalScore =>
      info.importedRivalScore ??
      events
          .where(
            (e) =>
                e.type == EventType.opponentGoal || e.type == EventType.ownGoal,
          )
          .length;

  LivePlayer? playerById(int? matchPlayerId) =>
      players.where((p) => p.matchPlayerId == matchPlayerId).firstOrNull;
}

/// Cálculo de minutos jugados (lógica pura, fácil de testear).
class MinutesCalculator {
  /// Suma de duraciones de tramos (entrada, salida). Un tramo abierto
  /// (salida null) cuenta hasta [nowSecond].
  static int playedSeconds(Iterable<(int, int?)> stints, int nowSecond) {
    var total = 0;
    for (final (enter, exit) in stints) {
      total += math.max(0, (exit ?? nowSecond) - enter);
    }
    return total;
  }

  static int minutes(int seconds) => seconds ~/ 60;
}

// ---------------------------------------------------------------------------
// ERRORES
// ---------------------------------------------------------------------------

enum LiveError {
  setupNotReady,
  invalidPhase,
  notInProgress,
  playerNotOnField,
  playerNotAvailable,
  reentryNotAllowed,
  nothingToUndo,
  undoNotPossible,
  invalidMinute,

  /// Tramos de un jugador incorrectos (fuera de su parte, solapados...).
  invalidStints,
}

class LiveException implements Exception {
  const LiveException(this.error);
  final LiveError error;
  @override
  String toString() => 'LiveException($error)';
}
