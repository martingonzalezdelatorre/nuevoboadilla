import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../match_setup/data/drift_match_repository.dart';
import '../../match_setup/domain/match_setup.dart';
import '../../teams/domain/team.dart' as d;
import '../domain/formation.dart';
import '../domain/live_match.dart';
import '../domain/live_repository.dart';

/// Implementación Drift del partido en curso.
/// Cada operación va en una transacción y relee el estado dentro de ella.
class DriftLiveRepository implements LiveMatchRepository {
  DriftLiveRepository(this._db);
  final AppDatabase _db;

  // ------------------------------------------------------------ lectura ---

  @override
  Stream<LiveMatch> watch(int matchId) async* {
    yield await _load(matchId);
    final updates = _db.tableUpdates(
      TableUpdateQuery.onAllTables([
        _db.matches,
        _db.matchPlayers,
        _db.matchPeriods,
        _db.periodPauses,
        _db.playerStints,
        _db.matchEvents,
        _db.players,
      ]),
    );
    await for (final _ in updates) {
      yield await _load(matchId);
    }
  }

  @override
  Future<LiveMatch> load(int matchId) => _load(matchId);

  Future<LiveMatch> _load(int matchId) async {
    final row = await (_db.select(
      _db.matches,
    )..where((t) => t.id.equals(matchId))).getSingle();
    final info = DriftMatchRepository.toInfo(row);

    // Partes y pausas.
    final periodRows =
        await (_db.select(_db.matchPeriods)
              ..where((t) => t.matchId.equals(matchId))
              ..orderBy([(t) => OrderingTerm.asc(t.index)]))
            .get();
    final pauseRows = periodRows.isEmpty
        ? <PauseRow>[]
        : await (_db.select(_db.periodPauses)
                ..where((t) => t.periodId.isIn(periodRows.map((p) => p.id)))
                ..orderBy([(t) => OrderingTerm.asc(t.pausedAt)]))
              .get();
    final periods = [
      for (final p in periodRows)
        PeriodState(
          id: p.id,
          index: p.index,
          startedAt: p.startedAt,
          endedAt: p.endedAt,
          pauses: [
            for (final s in pauseRows.where((s) => s.periodId == p.id))
              PauseSpan(s.pausedAt, s.resumedAt),
          ],
        ),
    ];
    final clock = MatchClock(
      config: info.config,
      periods: periods,
      finished: info.status == MatchStatus.finished,
    );

    // Convocados con sus datos de jugador.
    final joined = await (_db.select(_db.matchPlayers).join([
      innerJoin(
        _db.players,
        _db.players.id.equalsExp(_db.matchPlayers.playerId),
      ),
    ])..where(_db.matchPlayers.matchId.equals(matchId))).get();
    final mpIds = [for (final r in joined) r.readTable(_db.matchPlayers).id];

    final stintRows = mpIds.isEmpty
        ? <StintRow>[]
        : await (_db.select(_db.playerStints)
                ..where((t) => t.matchPlayerId.isIn(mpIds))
                ..orderBy([(t) => OrderingTerm.asc(t.id)]))
              .get();

    final players = [
      for (final r in joined)
        () {
          final mp = r.readTable(_db.matchPlayers);
          final p = r.readTable(_db.players);
          return LivePlayer(
            matchPlayerId: mp.id,
            player: d.Player(
              id: p.id,
              teamId: p.teamId,
              firstName: p.firstName,
              lastName: p.lastName,
              defaultNumber: p.defaultNumber,
              position: p.position,
              photo: p.photo,
              active: p.active,
            ),
            matchNumber: mp.matchNumber,
            role: PlayerRole.parse(mp.role),
            sentOff: mp.sentOff,
            yellowCount: mp.yellowCount,
            slot: mp.fieldSlot,
            stints: [
              for (final s in stintRows.where((s) => s.matchPlayerId == mp.id))
                Stint(
                  id: s.id,
                  matchPlayerId: s.matchPlayerId,
                  period: s.period,
                  enter: s.enterSecond,
                  exit: s.exitSecond,
                  closedByPeriod: s.closedByPeriod,
                ),
            ],
          );
        }(),
    ]..sort((a, b) => a.number.compareTo(b.number));

    final eventRows =
        await (_db.select(_db.matchEvents)
              ..where((t) => t.matchId.equals(matchId))
              ..orderBy([
                (t) => OrderingTerm.asc(t.period),
                (t) => OrderingTerm.asc(t.second),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    final events = [
      for (final e in eventRows)
        LiveEvent(
          id: e.id,
          type: EventType.parse(e.type),
          second: e.second,
          period: e.period,
          matchPlayer1Id: e.matchPlayer1Id,
          matchPlayer2Id: e.matchPlayer2Id,
          stintOutId: e.stintOutId,
          stintInId: e.stintInId,
        ),
    ];

    return LiveMatch(
      info: info,
      clock: clock,
      players: players,
      events: events,
    );
  }

  Future<T> _tx<T>(int matchId, Future<T> Function(LiveMatch s) body) =>
      _db.transaction(() async => body(await _load(matchId)));

  // ----------------------------------------------------------- cronómetro ---

  @override
  Future<void> startMatch(int matchId, DateTime now) => _tx(matchId, (s) async {
    if (s.info.status != MatchStatus.scheduled) {
      throw const LiveException(LiveError.invalidPhase);
    }
    // Se revalida la preparación justo antes de empezar.
    final entries = [
      for (final p in s.players)
        CallupEntry(
          player: p.player,
          called: true,
          matchNumber: p.matchNumber,
          role: p.role,
        ),
    ];
    final issues = SetupValidator.validate(s.info.config, entries);
    if (!SetupValidator.isReady(issues)) {
      throw const LiveException(LiveError.setupNotReady);
    }

    await _db
        .into(_db.matchPeriods)
        .insert(
          MatchPeriodsCompanion.insert(
            matchId: matchId,
            index: 0,
            startedAt: now,
          ),
        );
    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      const MatchesCompanion(
        status: Value('inProgress'),
        currentPeriod: Value(0),
      ),
    );
    // Los titulares entran en el minuto 0.
    for (final p in s.players.where((p) => p.role == PlayerRole.starter)) {
      await _db
          .into(_db.playerStints)
          .insert(
            PlayerStintsCompanion.insert(
              matchPlayerId: p.matchPlayerId,
              enterSecond: 0,
            ),
          );
    }
  });

  @override
  Future<void> pause(int matchId, DateTime now) => _tx(matchId, (s) async {
    if (s.clock.phase != ClockPhase.running) {
      throw const LiveException(LiveError.invalidPhase);
    }
    await _db
        .into(_db.periodPauses)
        .insert(
          PeriodPausesCompanion.insert(
            periodId: s.clock.current!.id,
            pausedAt: now,
          ),
        );
  });

  @override
  Future<void> resume(int matchId, DateTime now) => _tx(matchId, (s) async {
    if (s.clock.phase != ClockPhase.paused) {
      throw const LiveException(LiveError.invalidPhase);
    }
    await (_db.update(_db.periodPauses)..where(
          (t) => t.periodId.equals(s.clock.current!.id) & t.resumedAt.isNull(),
        ))
        .write(PeriodPausesCompanion(resumedAt: Value(now)));
  });

  /// Cierra la parte en curso: marca su fin y cierra los tramos abiertos.
  Future<void> _closePeriod(LiveMatch s, DateTime now) async {
    final p = s.clock.current!;
    await (_db.update(_db.matchPeriods)..where((t) => t.id.equals(p.id))).write(
      MatchPeriodsCompanion(endedAt: Value(now)),
    );
    final ended = PeriodState(
      id: p.id,
      index: p.index,
      startedAt: p.startedAt,
      endedAt: now,
      pauses: p.pauses,
    );
    final endSecond = s.clock.periodEndSecond(ended);
    await (_db.update(_db.playerStints)..where(
          (t) =>
              t.matchPlayerId.isIn(s.players.map((p) => p.matchPlayerId)) &
              t.exitSecond.isNull(),
        ))
        .write(
          PlayerStintsCompanion(
            exitSecond: Value(endSecond),
            closedByPeriod: const Value(true),
          ),
        );
  }

  @override
  Future<void> endPeriod(int matchId, DateTime now) => _tx(matchId, (s) async {
    final ph = s.clock.phase;
    if (ph != ClockPhase.running && ph != ClockPhase.paused) {
      throw const LiveException(LiveError.invalidPhase);
    }
    await _closePeriod(s, now);
  });

  @override
  Future<void> startNextPeriod(int matchId, DateTime now) => _tx(matchId, (
    s,
  ) async {
    if (s.clock.phase != ClockPhase.betweenPeriods || !s.clock.hasNextPeriod) {
      throw const LiveException(LiveError.invalidPhase);
    }
    final idx = s.clock.periods.length;
    final offset = s.clock.offsetOf(idx);
    await _db
        .into(_db.matchPeriods)
        .insert(
          MatchPeriodsCompanion.insert(
            matchId: matchId,
            index: idx,
            startedAt: now,
          ),
        );
    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      MatchesCompanion(currentPeriod: Value(idx)),
    );
    // Quienes seguían en el campo al acabar la parte vuelven a entrar.
    // Los que ya tienen un tramo abierto (cambios en el descanso) se dejan.
    for (final p in s.players) {
      if (p.isOnField(s.clock) && !p.stints.last.isOpen) {
        await _db
            .into(_db.playerStints)
            .insert(
              PlayerStintsCompanion.insert(
                matchPlayerId: p.matchPlayerId,
                enterSecond: offset,
                period: Value(idx),
              ),
            );
      }
    }
  });

  @override
  Future<void> finishMatch(int matchId, DateTime now) => _tx(matchId, (
    s,
  ) async {
    final ph = s.clock.phase;
    if (ph == ClockPhase.running || ph == ClockPhase.paused) {
      await _closePeriod(s, now);
    } else if (ph != ClockPhase.betweenPeriods) {
      throw const LiveException(LiveError.invalidPhase);
    } else {
      // Terminar en el descanso: los tramos abiertos (jugadores que
      // entraron en el descanso) se cierran con duración cero.
      for (final p in s.players) {
        if (p.stints.isNotEmpty && p.stints.last.isOpen) {
          final st = p.stints.last;
          await (_db.update(_db.playerStints)..where((t) => t.id.equals(st.id)))
              .write(PlayerStintsCompanion(exitSecond: Value(st.enter)));
        }
      }
    }
    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      MatchesCompanion(status: const Value('finished'), finishedAt: Value(now)),
    );
  });

  // -------------------------------------------------- táctica y posiciones ---

  /// Fija en la BBDD la posición de cada jugador del campo según [arrangement].
  Future<void> _persistSlots(List<LivePlayer?> arrangement) async {
    for (var i = 0; i < arrangement.length; i++) {
      final p = arrangement[i];
      if (p == null) continue;
      await (_db.update(_db.matchPlayers)
            ..where((t) => t.id.equals(p.matchPlayerId)))
          .write(MatchPlayersCompanion(fieldSlot: Value(i)));
    }
  }

  Future<void> _setSlot(int matchPlayerId, int? slot) =>
      (_db.update(_db.matchPlayers)..where((t) => t.id.equals(matchPlayerId)))
          .write(MatchPlayersCompanion(fieldSlot: Value(slot)));

  @override
  Future<void> setFormation(int matchId, String formation) => _tx(matchId, (
    s,
  ) async {
    if (s.info.status == MatchStatus.finished) {
      throw const LiveException(LiveError.invalidPhase);
    }
    final f = Formation.parse(formation, players: s.info.config.playersOnField);
    if (f == null) throw const LiveException(LiveError.invalidPhase);
    // Cada uno conserva su orden (portero, defensas, medios, ataque) en
    // la táctica nueva.
    final occupants = [...s.lineup.nonNulls];
    await (_db.update(_db.matches)..where((t) => t.id.equals(matchId))).write(
      MatchesCompanion(formation: Value(f.name)),
    );
    for (var i = 0; i < occupants.length; i++) {
      await _setSlot(occupants[i].matchPlayerId, i);
    }
  });

  @override
  Future<void> setBreakMinutes(int matchId, int minutes) =>
      _tx(matchId, (s) async {
        if (s.info.status == MatchStatus.finished || minutes < 1) {
          throw const LiveException(LiveError.invalidPhase);
        }
        await (_db.update(_db.matches)..where((t) => t.id.equals(matchId)))
            .write(MatchesCompanion(breakMinutes: Value(minutes)));
      });

  @override
  Future<void> swapLineup(int matchId, int aId, int bId) =>
      _tx(matchId, (s) async {
        final a = s.playerById(aId);
        final b = s.playerById(bId);
        if (a == null || b == null || aId == bId) {
          throw const LiveException(LiveError.playerNotAvailable);
        }
        if (s.info.status == MatchStatus.finished) {
          throw const LiveException(LiveError.invalidPhase);
        }
        final arrangement = s.lineup;
        final ia = arrangement.indexWhere((p) => p?.matchPlayerId == aId);
        final ib = arrangement.indexWhere((p) => p?.matchPlayerId == bId);
        if (ia != -1 && ib != -1) {
          // Dos del campo: intercambian sus posiciones.
          await _persistSlots(arrangement);
          await _setSlot(aId, ib);
          await _setSlot(bId, ia);
          return;
        }
        // Uno del campo y otro del banquillo: antes de empezar, intercambian
        // su papel (titular ↔ suplente).
        if (s.clock.phase != ClockPhase.notStarted ||
            s.info.status != MatchStatus.scheduled) {
          throw const LiveException(LiveError.invalidPhase);
        }
        final inField = ia != -1 ? a : b;
        final onBench = ia != -1 ? b : a;
        if (ia == -1 && ib == -1) {
          throw const LiveException(LiveError.invalidPhase);
        }
        final slot = ia != -1 ? ia : ib;
        await _persistSlots(arrangement);
        await (_db.update(
          _db.matchPlayers,
        )..where((t) => t.id.equals(inField.matchPlayerId))).write(
          MatchPlayersCompanion(
            role: Value(PlayerRole.substitute.name),
            fieldSlot: const Value(null),
          ),
        );
        await (_db.update(
          _db.matchPlayers,
        )..where((t) => t.id.equals(onBench.matchPlayerId))).write(
          MatchPlayersCompanion(
            role: Value(PlayerRole.starter.name),
            fieldSlot: Value(slot),
          ),
        );
      });

  // --------------------------------------------------------------- cambios ---

  @override
  Future<void> substituteMany(
    int matchId,
    List<(int out, int inn)> pairs,
    DateTime now,
  ) => _db.transaction(() async {
    // Todos con el mismo minuto; si uno falla, no se aplica ninguno.
    for (final (out, inn) in pairs) {
      await substitute(matchId, out, inn, now);
    }
  });

  @override
  Future<void> substitute(int matchId, int outId, int inId, DateTime now) =>
      _tx(matchId, (s) async {
        final clock = s.clock;
        late final int second;
        late final int period;
        switch (clock.phase) {
          case ClockPhase.running:
          case ClockPhase.paused:
            period = clock.current!.index;
            second = clock.secondAt(now);
          case ClockPhase.betweenPeriods:
            // Cambio en el descanso: se anota al inicio de la parte siguiente.
            if (!clock.hasNextPeriod) {
              throw const LiveException(LiveError.invalidPhase);
            }
            period = clock.current!.index + 1;
            second = clock.offsetOf(period);
          case ClockPhase.notStarted:
          case ClockPhase.finished:
            throw const LiveException(LiveError.notInProgress);
        }

        final out = s.playerById(outId);
        final inn = s.playerById(inId);
        if (out == null || inn == null) {
          throw const LiveException(LiveError.playerNotAvailable);
        }
        if (!out.isOnField(clock)) {
          throw const LiveException(LiveError.playerNotOnField);
        }
        if (inn.isOnField(clock) || inn.sentOff) {
          throw const LiveException(LiveError.playerNotAvailable);
        }
        if (!s.info.config.unlimitedSubs && inn.stints.isNotEmpty) {
          throw const LiveException(LiveError.reentryNotAllowed);
        }

        final outStint = out.stints.last;
        if (outStint.isOpen) {
          await (_db.update(_db.playerStints)
                ..where((t) => t.id.equals(outStint.id)))
              .write(PlayerStintsCompanion(exitSecond: Value(second)));
        } else {
          // Estaba cerrado por fin de parte: ya no volverá a entrar.
          await (_db.update(_db.playerStints)
                ..where((t) => t.id.equals(outStint.id)))
              .write(const PlayerStintsCompanion(closedByPeriod: Value(false)));
        }
        final inStintId = await _db
            .into(_db.playerStints)
            .insert(
              PlayerStintsCompanion.insert(
                matchPlayerId: inId,
                enterSecond: second,
                period: Value(period),
              ),
            );
        await _db
            .into(_db.matchEvents)
            .insert(
              MatchEventsCompanion.insert(
                matchId: matchId,
                type: EventType.substitution.name,
                second: second,
                period: Value(period),
                matchPlayer1Id: Value(outId),
                matchPlayer2Id: Value(inId),
                stintOutId: Value(outStint.id),
                stintInId: Value(inStintId),
              ),
            );

        // El que entra ocupa la posición del que sale.
        final arrangement = s.lineup;
        final slot = arrangement.indexWhere((p) => p?.matchPlayerId == outId);
        await _persistSlots(arrangement);
        await _setSlot(inId, slot == -1 ? null : slot);
        await _setSlot(outId, null);
      });

  Stint? _stintById(LiveMatch s, int? id) {
    for (final p in s.players) {
      for (final st in p.stints) {
        if (st.id == id) return st;
      }
    }
    return null;
  }

  @override
  Future<void> undoLastSubstitution(int matchId, DateTime now) => _tx(matchId, (
    s,
  ) async {
    final subs = s.events
        .where((e) => e.type == EventType.substitution)
        .toList();
    if (subs.isEmpty) throw const LiveException(LiveError.nothingToUndo);
    final ev = subs.reduce((a, b) => a.id > b.id ? a : b);
    final stIn = _stintById(s, ev.stintInId);
    final stOut = _stintById(s, ev.stintOutId);
    if (stIn == null || stOut == null || !stIn.isOpen) {
      throw const LiveException(LiveError.undoNotPossible);
    }
    final phase = s.clock.phase;
    final cur = s.clock.current;
    if (cur == null) throw const LiveException(LiveError.undoNotPossible);

    if (stOut.period == ev.period) {
      // Cambio hecho durante una parte: solo si esa parte sigue en juego.
      final live = phase == ClockPhase.running || phase == ClockPhase.paused;
      if (!live || ev.period != cur.index || stOut.exit != ev.second) {
        throw const LiveException(LiveError.undoNotPossible);
      }
      await (_db.update(_db.playerStints)..where((t) => t.id.equals(stOut.id)))
          .write(const PlayerStintsCompanion(exitSecond: Value(null)));
    } else {
      // Cambio hecho en el descanso: solo mientras dure ese descanso.
      if (phase != ClockPhase.betweenPeriods || ev.period != cur.index + 1) {
        throw const LiveException(LiveError.undoNotPossible);
      }
      await (_db.update(_db.playerStints)..where((t) => t.id.equals(stOut.id)))
          .write(const PlayerStintsCompanion(closedByPeriod: Value(true)));
    }
    await (_db.delete(
      _db.playerStints,
    )..where((t) => t.id.equals(stIn.id))).go();
    await (_db.delete(_db.matchEvents)..where((t) => t.id.equals(ev.id))).go();

    // El que había salido recupera su posición.
    final arrangement = s.lineup;
    final slot = arrangement.indexWhere(
      (p) => p?.matchPlayerId == ev.matchPlayer2Id,
    );
    await _persistSlots(arrangement);
    if (ev.matchPlayer1Id != null) await _setSlot(ev.matchPlayer1Id!, slot);
    if (ev.matchPlayer2Id != null) await _setSlot(ev.matchPlayer2Id!, null);
  });

  @override
  Future<void> editSubstitutionSecond(
    int matchId,
    int eventId,
    int newSecond,
    DateTime now,
  ) => _tx(matchId, (s) async {
    final ev = s.events
        .where((e) => e.id == eventId && e.type == EventType.substitution)
        .firstOrNull;
    if (ev == null) throw const LiveException(LiveError.invalidMinute);
    final stIn = _stintById(s, ev.stintInId);
    final stOut = _stintById(s, ev.stintOutId);
    final inn = s.playerById(ev.matchPlayer2Id);
    final out = s.playerById(ev.matchPlayer1Id);
    // Los cambios del descanso no son editables (van fijos al inicio de parte).
    if (stIn == null ||
        stOut == null ||
        inn == null ||
        out == null ||
        stOut.period != ev.period ||
        ev.period >= s.clock.periods.length) {
      throw const LiveException(LiveError.invalidMinute);
    }
    final p = ev.period;
    final period = s.clock.periods[p];

    // Límite inferior: inicio de la parte, entrada del que sale y salida
    // del tramo anterior (misma parte) del que entra.
    var lower = math.max(s.clock.offsetOf(p), stOut.enter);
    for (final st in inn.stints) {
      if (st.id < stIn.id && st.period == p && st.exit != null) {
        lower = math.max(lower, st.exit!);
      }
    }
    // Límite superior: ahora / fin de parte, salida del que entró y
    // próxima entrada del que salió.
    var upper = period.endedAt == null
        ? s.clock.secondAt(now)
        : s.clock.periodEndSecond(period);
    if (stIn.exit != null && stIn.period == p) {
      upper = math.min(upper, stIn.exit!);
    }
    for (final st in out.stints) {
      if (st.id > stOut.id && st.period == p) {
        upper = math.min(upper, st.enter);
      }
    }
    if (newSecond < lower || newSecond > upper) {
      throw const LiveException(LiveError.invalidMinute);
    }

    await (_db.update(_db.matchEvents)..where((t) => t.id.equals(ev.id))).write(
      MatchEventsCompanion(second: Value(newSecond)),
    );
    await (_db.update(_db.playerStints)..where((t) => t.id.equals(stOut.id)))
        .write(PlayerStintsCompanion(exitSecond: Value(newSecond)));
    await (_db.update(_db.playerStints)..where((t) => t.id.equals(stIn.id)))
        .write(PlayerStintsCompanion(enterSecond: Value(newSecond)));
  });

  /// Tiempo añadido máximo que se admite al final de una parte.
  static const _maxAddedSeconds = 20 * 60;

  @override
  Future<void> setPlayerStints(
    int matchId,
    int matchPlayerId,
    List<StintEdit> stints,
  ) => _tx(matchId, (s) async {
    if (s.info.status == MatchStatus.inProgress) {
      throw const LiveException(LiveError.invalidPhase);
    }
    final player = s.playerById(matchPlayerId);
    if (player == null) throw const LiveException(LiveError.invalidStints);
    final ownIds = {for (final st in player.stints) st.id};

    // Cada tramo, dentro de su parte; y sin solaparse entre sí.
    final periodSeconds = s.clock.periodSeconds;
    for (final st in stints) {
      final start = s.clock.offsetOf(st.period);
      if (st.period < 0 ||
          st.period >= s.info.config.numPeriods ||
          (st.id != null && !ownIds.contains(st.id)) ||
          st.enter < start ||
          st.exit < st.enter ||
          st.exit > start + periodSeconds + _maxAddedSeconds) {
        throw const LiveException(LiveError.invalidStints);
      }
    }
    final ordered = [...stints]
      ..sort((a, b) {
        final c = a.enter.compareTo(b.enter);
        return c != 0 ? c : a.exit.compareTo(b.exit);
      });
    for (var i = 1; i < ordered.length; i++) {
      if (ordered[i].enter < ordered[i - 1].exit) {
        throw const LiveException(LiveError.invalidStints);
      }
    }

    final keep = {
      for (final st in stints)
        if (st.id != null) st.id!,
    };
    for (final old in player.stints.where((st) => !keep.contains(st.id))) {
      await (_db.delete(
        _db.playerStints,
      )..where((t) => t.id.equals(old.id))).go();
    }
    for (final st in stints) {
      if (st.id == null) {
        await _db
            .into(_db.playerStints)
            .insert(
              PlayerStintsCompanion.insert(
                matchPlayerId: matchPlayerId,
                enterSecond: st.enter,
                exitSecond: Value(st.exit),
                period: Value(st.period),
              ),
            );
      } else {
        await (_db.update(
          _db.playerStints,
        )..where((t) => t.id.equals(st.id!))).write(
          PlayerStintsCompanion(
            enterSecond: Value(st.enter),
            exitSecond: Value(st.exit),
            period: Value(st.period),
          ),
        );
      }
    }
  });

  // ------------------------------------------------------ goles y tarjetas ---

  /// Parte y segundo de un evento "ahora". En el descanso se anota al final
  /// de la última parte jugada (el reloj está congelado ahí).
  (int, int) _eventTime(LiveMatch s, DateTime now) {
    switch (s.clock.phase) {
      case ClockPhase.running:
      case ClockPhase.paused:
      case ClockPhase.betweenPeriods:
        return (s.clock.current!.index, s.clock.secondAt(now));
      case ClockPhase.notStarted:
      case ClockPhase.finished:
        throw const LiveException(LiveError.notInProgress);
    }
  }

  Future<void> _insertEvent(
    int matchId,
    EventType type,
    int period,
    int second, {
    int? p1,
    int? p2,
  }) async {
    await _db
        .into(_db.matchEvents)
        .insert(
          MatchEventsCompanion.insert(
            matchId: matchId,
            type: type.name,
            second: second,
            period: Value(period),
            matchPlayer1Id: Value(p1),
            matchPlayer2Id: Value(p2),
          ),
        );
  }

  @override
  Future<void> addGoal(
    int matchId,
    int scorerId,
    int? assistId,
    DateTime now,
  ) => _tx(matchId, (s) async {
    final (period, second) = _eventTime(s, now);
    final scorer = s.playerById(scorerId);
    if (scorer == null || !scorer.isOnField(s.clock)) {
      throw const LiveException(LiveError.playerNotOnField);
    }
    if (assistId != null) {
      final a = s.playerById(assistId);
      if (a == null || a.matchPlayerId == scorerId || !a.isOnField(s.clock)) {
        throw const LiveException(LiveError.playerNotOnField);
      }
    }
    await _insertEvent(
      matchId,
      EventType.goal,
      period,
      second,
      p1: scorerId,
      p2: assistId,
    );
  });

  @override
  Future<void> addOpponentGoal(int matchId, DateTime now) =>
      _tx(matchId, (s) async {
        final (period, second) = _eventTime(s, now);
        await _insertEvent(matchId, EventType.opponentGoal, period, second);
      });

  @override
  Future<void> addOwnGoal(int matchId, int playerId, DateTime now) =>
      _tx(matchId, (s) async {
        final (period, second) = _eventTime(s, now);
        final p = s.playerById(playerId);
        if (p == null || !p.isOnField(s.clock)) {
          throw const LiveException(LiveError.playerNotOnField);
        }
        await _insertEvent(
          matchId,
          EventType.ownGoal,
          period,
          second,
          p1: playerId,
        );
      });

  /// Expulsa al jugador: marca la expulsión y, si estaba en el campo, cierra
  /// su tramo (no volverá a entrar ni se reabrirá en la parte siguiente).
  Future<void> _sendOff(LiveMatch s, LivePlayer p, int second) async {
    await (_db.update(_db.matchPlayers)
          ..where((t) => t.id.equals(p.matchPlayerId)))
        .write(const MatchPlayersCompanion(sentOff: Value(true)));
    if (p.isOnField(s.clock)) {
      final last = p.stints.last;
      await (_db.update(
        _db.playerStints,
      )..where((t) => t.id.equals(last.id))).write(
        last.isOpen
            ? PlayerStintsCompanion(exitSecond: Value(second))
            // Descanso: cerrado por fin de parte, ya no se reabrirá.
            : const PlayerStintsCompanion(closedByPeriod: Value(false)),
      );
    }
  }

  @override
  Future<CardOutcome> addCard(
    int matchId,
    int playerId,
    CardType type,
    DateTime now,
  ) => _tx(matchId, (s) async {
    final (period, second) = _eventTime(s, now);
    final p = s.playerById(playerId);
    // Un expulsado no puede recibir más tarjetas.
    if (p == null || p.sentOff) {
      throw const LiveException(LiveError.playerNotAvailable);
    }
    if (type == CardType.red) {
      await _sendOff(s, p, second);
      await _insertEvent(matchId, EventType.red, period, second, p1: playerId);
      return CardOutcome.red;
    }
    final yellows = p.yellowCount + 1;
    await (_db.update(_db.matchPlayers)..where((t) => t.id.equals(playerId)))
        .write(MatchPlayersCompanion(yellowCount: Value(yellows)));
    await _insertEvent(matchId, EventType.yellow, period, second, p1: playerId);
    if (yellows >= 2) {
      // Segunda amarilla: roja automática en el mismo minuto.
      await _sendOff(s, p, second);
      await _insertEvent(matchId, EventType.red, period, second, p1: playerId);
      return CardOutcome.secondYellowRed;
    }
    return CardOutcome.yellow;
  });

  @override
  Future<void> editEventSecond(
    int matchId,
    int eventId,
    int newSecond,
    DateTime now,
  ) => _tx(matchId, (s) async {
    const editable = {
      EventType.goal,
      EventType.opponentGoal,
      EventType.ownGoal,
      EventType.yellow,
    };
    final ev = s.events
        .where((e) => e.id == eventId && editable.contains(e.type))
        .firstOrNull;
    if (ev == null || ev.period >= s.clock.periods.length) {
      throw const LiveException(LiveError.invalidMinute);
    }
    final period = s.clock.periods[ev.period];
    final lower = s.clock.offsetOf(ev.period);
    final upper = period.endedAt == null
        ? s.clock.secondAt(now)
        : s.clock.periodEndSecond(period);
    if (newSecond < lower || newSecond > upper) {
      throw const LiveException(LiveError.invalidMinute);
    }
    // Goleador (y asistente) deben estar en el campo en ese minuto.
    bool covered(LivePlayer? pl) =>
        pl != null &&
        pl.stints.any(
          (st) =>
              st.period == ev.period &&
              st.enter <= newSecond &&
              newSecond <= (st.exit ?? upper),
        );
    if (ev.type == EventType.goal) {
      final assist = ev.matchPlayer2Id == null
          ? true
          : covered(s.playerById(ev.matchPlayer2Id));
      if (!covered(s.playerById(ev.matchPlayer1Id)) || !assist) {
        throw const LiveException(LiveError.invalidMinute);
      }
    } else if (ev.type == EventType.ownGoal &&
        !covered(s.playerById(ev.matchPlayer1Id))) {
      throw const LiveException(LiveError.invalidMinute);
    }
    await (_db.update(_db.matchEvents)..where((t) => t.id.equals(ev.id))).write(
      MatchEventsCompanion(second: Value(newSecond)),
    );
  });

  @override
  Future<void> deleteEvent(int matchId, int eventId, DateTime now) =>
      _tx(matchId, (s) async {
        final ev = s.events.where((e) => e.id == eventId).firstOrNull;
        if (ev == null) throw const LiveException(LiveError.undoNotPossible);
        switch (ev.type) {
          case EventType.goal:
          case EventType.opponentGoal:
          case EventType.ownGoal:
            break;
          case EventType.yellow:
            final p = s.playerById(ev.matchPlayer1Id);
            // Si ya fue expulsado (2.ª amarilla o roja) no se puede quitar.
            if (p == null || p.sentOff || p.yellowCount < 1) {
              throw const LiveException(LiveError.undoNotPossible);
            }
            await (_db.update(
              _db.matchPlayers,
            )..where((t) => t.id.equals(p.matchPlayerId))).write(
              MatchPlayersCompanion(yellowCount: Value(p.yellowCount - 1)),
            );
          case EventType.red:
          case EventType.substitution:
            throw const LiveException(LiveError.undoNotPossible);
        }
        await (_db.delete(
          _db.matchEvents,
        )..where((t) => t.id.equals(ev.id))).go();
      });
}
