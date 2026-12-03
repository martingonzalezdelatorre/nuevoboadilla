import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_live/domain/live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftLiveRepository live;
  late int matchId;
  final t0 = DateTime(2026, 1, 1, 10);
  DateTime at(int min, [int sec = 0]) =>
      t0.add(Duration(minutes: min, seconds: sec));

  Future<LiveMatch> state() => live.watch(matchId).first;

  /// Jugador por dorsal (1..10). Titulares: 1..7. Suplentes: 8..10.
  Future<LivePlayer> p(int number) async =>
      (await state()).players.firstWhere((x) => x.number == number);
  Future<int> id(int number) async => (await p(number)).matchPlayerId;

  Future<void> sub(int outNumber, int inNumber, DateTime now) async =>
      live.substitute(matchId, await id(outNumber), await id(inNumber), now);

  Future<void> createMatch({bool unlimited = true, int starters = 7}) async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    live = DriftLiveRepository(db);
    final teams = DriftTeamRepository(db);
    final matches = DriftMatchRepository(db);
    final teamId = await teams.saveTeam(const d.Team(name: 'Infantil'));
    for (var i = 1; i <= 10; i++) {
      await teams.savePlayer(
        d.Player(teamId: teamId, firstName: 'J$i', defaultNumber: i),
      );
    }
    final setup = await matches.loadSetup(teamId, null);
    final entries = [
      for (var i = 0; i < setup.entries.length; i++)
        setup.entries[i].copyWith(
          called: true,
          role: i < starters ? PlayerRole.starter : PlayerRole.substitute,
        ),
    ];
    matchId = await matches.saveSetup(
      setup.match.copyWith(
        opponent: 'Rival',
        config: MatchConfig(
          playersOnField: 7,
          numPeriods: 2,
          periodMinutes: 35,
          unlimitedSubs: unlimited,
        ),
      ),
      entries,
    );
  }

  setUp(() async => createMatch());
  tearDown(() => db.close());

  test('empezar: los titulares abren tramo en el minuto 0', () async {
    await live.startMatch(matchId, t0);
    final s = await state();
    expect(s.clock.phase, ClockPhase.running);
    expect(s.onField.map((x) => x.number), [1, 2, 3, 4, 5, 6, 7]);
    expect(s.bench.map((x) => x.number), [8, 9, 10]);
    expect(s.onField.first.stints.single.enter, 0);
    expect(s.info.status, MatchStatus.inProgress);
  });

  test('no se puede empezar con una preparación inválida', () async {
    await db.close();
    await createMatch(starters: 6);
    expect(
      () => live.startMatch(matchId, t0),
      throwsA(
        isA<LiveException>().having(
          (e) => e.error,
          'error',
          LiveError.setupNotReady,
        ),
      ),
    );
  });

  test('cambio con el minuto actual: cierra y abre tramos', () async {
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(22));
    final s = await state();
    expect(s.onField.map((x) => x.number), contains(8));
    expect(s.onField.map((x) => x.number), isNot(contains(3)));
    final out = await p(3);
    final inn = await p(8);
    expect(out.stints.single.exit, 22 * 60);
    expect(inn.stints.single.enter, 22 * 60);
    expect(s.events.single.type, EventType.substitution);
    expect(s.clock.minuteLabel(s.events.single.second, 0), "22'");
  });

  test('reentrada: minutos acumulados de varios tramos', () async {
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(22)); // 3 sale a los 22'
    await sub(8, 3, at(40)); // 3 vuelve a los 40' (8 sale)
    final now = at(58);
    final s = await state();
    final p3 = s.players.firstWhere((x) => x.number == 3);
    expect(p3.stints.length, 2);
    // Entra 0' - Sale 22' | Entra 40' - (sigue dentro) hasta 58' -> 40 min
    expect(
      MinutesCalculator.minutes(p3.playedSeconds(s.clock.secondAt(now))),
      40,
    );
    final p8 = s.players.firstWhere((x) => x.number == 8);
    expect(
      MinutesCalculator.minutes(p8.playedSeconds(s.clock.secondAt(now))),
      18,
    );
  });

  test('con unlimitedSubs=false un jugador que salió no vuelve', () async {
    await db.close();
    await createMatch(unlimited: false);
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(10));
    expect(
      () async => sub(8, 3, at(20)),
      throwsA(
        isA<LiveException>().having(
          (e) => e.error,
          'error',
          LiveError.reentryNotAllowed,
        ),
      ),
    );
  });

  test('un expulsado no puede volver a entrar', () async {
    await live.startMatch(matchId, t0);
    final bench9 = await id(9);
    await (db.update(db.matchPlayers)..where((t) => t.id.equals(bench9))).write(
      const MatchPlayersCompanion(sentOff: Value(true)),
    );
    expect(
      () async => sub(3, 9, at(5)),
      throwsA(
        isA<LiveException>().having(
          (e) => e.error,
          'error',
          LiveError.playerNotAvailable,
        ),
      ),
    );
  });

  test('validaciones: sale uno del banquillo / entra uno del campo', () async {
    await live.startMatch(matchId, t0);
    expect(
      () async => sub(8, 9, at(5)),
      throwsA(isA<LiveException>()),
    ); // 8 no está
    expect(
      () async => sub(3, 4, at(5)),
      throwsA(isA<LiveException>()),
    ); // 4 ya está
  });

  test('no hay cambios si el partido no está en juego', () async {
    expect(() async => sub(3, 8, at(5)), throwsA(isA<LiveException>()));
  });

  test('las pausas no cuentan para el minuto del cambio', () async {
    await live.startMatch(matchId, t0);
    await live.pause(matchId, at(10));
    expect((await state()).clock.phase, ClockPhase.paused);
    await live.resume(matchId, at(15)); // 5 min parado
    await sub(3, 8, at(20)); // 20 min reales = 15 min de juego
    expect((await p(3)).stints.single.exit, 15 * 60);
  });

  test(
    'terminar parte cierra tramos y la siguiente los reabre en su minuto',
    () async {
      await live.startMatch(matchId, t0);
      await sub(3, 8, at(20));
      await live.endPeriod(matchId, at(37)); // la 1.ª parte se alargó 2 min
      var s = await state();
      expect(s.clock.phase, ClockPhase.betweenPeriods);
      // En el descanso los mismos jugadores siguen "en el campo".
      expect(s.onField.map((x) => x.number), [1, 2, 4, 5, 6, 7, 8]);
      expect((await p(1)).stints.single.exit, 37 * 60);
      expect((await p(1)).stints.single.closedByPeriod, isTrue);

      await live.startNextPeriod(matchId, at(52));
      s = await state();
      expect(s.clock.phase, ClockPhase.running);
      expect(s.onField.map((x) => x.number), [1, 2, 4, 5, 6, 7, 8]);
      final p1 = await p(1);
      expect(p1.stints.length, 2);
      expect(p1.stints.last.enter, 35 * 60); // 2.ª parte desde el minuto 35
      expect(p1.stints.last.period, 1);

      await live.finishMatch(matchId, at(52 + 35));
      s = await state();
      expect(s.clock.phase, ClockPhase.finished);
      expect(s.info.status, MatchStatus.finished);
      expect(s.onField, isEmpty);
      // Jugó los 37 min reales de la 1.ª parte + 35 de la 2.ª = 72 min.
      final total = (await p(1)).playedSeconds(0);
      expect(MinutesCalculator.minutes(total), 72);
      // El sustituto: 17 min (20'-37') + 35 min.
      expect(MinutesCalculator.minutes((await p(8)).playedSeconds(0)), 17 + 35);
      // El que salió a los 20' solo suma 20.
      expect(MinutesCalculator.minutes((await p(3)).playedSeconds(0)), 20);
    },
  );

  test(
    'cambio en el descanso: el que sale no vuelve, el que entra empieza la 2.ª',
    () async {
      await live.startMatch(matchId, t0);
      await live.endPeriod(matchId, at(35));
      await sub(2, 9, at(36)); // en el descanso
      var s = await state();
      expect(s.onField.map((x) => x.number), contains(9));
      expect(s.onField.map((x) => x.number), isNot(contains(2)));
      expect(s.events.single.period, 1);
      expect(s.events.single.second, 35 * 60);

      await live.startNextPeriod(matchId, at(50));
      s = await state();
      expect(s.onField.map((x) => x.number), [1, 3, 4, 5, 6, 7, 9]);
      expect((await p(2)).stints.length, 1); // no se reabrió
      expect((await p(9)).stints.single.enter, 35 * 60);
    },
  );

  test('deshacer el último cambio restaura los tramos', () async {
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(22));
    await live.undoLastSubstitution(matchId, at(23));
    final s = await state();
    expect(s.events, isEmpty);
    expect(s.onField.map((x) => x.number), [1, 2, 3, 4, 5, 6, 7]);
    expect((await p(3)).stints.single.exit, isNull);
    expect((await p(8)).stints, isEmpty);
  });

  test('deshacer cambio del descanso', () async {
    await live.startMatch(matchId, t0);
    await live.endPeriod(matchId, at(35));
    await sub(2, 9, at(36));
    await live.undoLastSubstitution(matchId, at(37));
    final s = await state();
    expect(s.events, isEmpty);
    expect(s.onField.map((x) => x.number), [1, 2, 3, 4, 5, 6, 7]);
  });

  test('deshacer sin cambios o ya imposible lanza error', () async {
    await live.startMatch(matchId, t0);
    expect(
      () => live.undoLastSubstitution(matchId, at(1)),
      throwsA(isA<LiveException>()),
    );
    await sub(3, 8, at(20));
    await live.endPeriod(matchId, at(35)); // el tramo del que entró se cerró
    expect(
      () => live.undoLastSubstitution(matchId, at(36)),
      throwsA(isA<LiveException>()),
    );
  });

  test('editar el minuto de un cambio ajusta ambos tramos', () async {
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(22));
    final ev = (await state()).events.single;
    await live.editSubstitutionSecond(matchId, ev.id, 18 * 60, at(30));
    expect((await p(3)).stints.single.exit, 18 * 60);
    expect((await p(8)).stints.single.enter, 18 * 60);
    expect((await state()).events.single.second, 18 * 60);
  });

  test('editar el minuto fuera de rango se rechaza', () async {
    await live.startMatch(matchId, t0);
    await sub(3, 8, at(22));
    await sub(8, 9, at(30));
    final first = (await state()).events.first;
    // No puede ser posterior a la salida del que entró (30').
    expect(
      () => live.editSubstitutionSecond(matchId, first.id, 31 * 60, at(40)),
      throwsA(isA<LiveException>()),
    );
    // No puede ser futuro respecto al reloj.
    final last = (await state()).events.last;
    expect(
      () => live.editSubstitutionSecond(matchId, last.id, 50 * 60, at(40)),
      throwsA(isA<LiveException>()),
    );
    // Antes de que el que sale entrara (entró en el 0 -> 0 es válido).
    await live.editSubstitutionSecond(matchId, first.id, 0, at(40));
    expect((await p(8)).stints.first.enter, 0);
  });

  test('terminar el partido en mitad de una parte la cierra', () async {
    await live.startMatch(matchId, t0);
    await live.finishMatch(matchId, at(30));
    final s = await state();
    expect(s.clock.phase, ClockPhase.finished);
    expect((await p(1)).stints.single.exit, 30 * 60);
  });

  group('corregir los minutos de un jugador', () {
    Matcher invalidStints() => throwsA(
      isA<LiveException>().having(
        (e) => e.error,
        'error',
        LiveError.invalidStints,
      ),
    );

    /// Partido terminado en el 35' con el 3 sustituido por el 8 en el 22'.
    Future<void> finishedMatch() async {
      await live.startMatch(matchId, t0);
      await sub(3, 8, at(22));
      await live.finishMatch(matchId, at(35));
    }

    test('modifica un tramo y cambian los minutos', () async {
      await finishedMatch();
      final p3 = await p(3);
      await live.setPlayerStints(matchId, p3.matchPlayerId, [
        (id: p3.stints.single.id, period: 0, enter: 0, exit: 20 * 60),
      ]);
      final after = await p(3);
      expect(after.stints.single.exit, 20 * 60);
      expect(after.stints.single.id, p3.stints.single.id);
      expect(MinutesCalculator.minutes(after.playedSeconds(0)), 20);
    });

    test('añade un tramo en la 2.ª parte y borra los que faltan', () async {
      await finishedMatch();
      final p3 = await p(3);
      await live.setPlayerStints(matchId, p3.matchPlayerId, [
        (id: p3.stints.single.id, period: 0, enter: 0, exit: 22 * 60),
        (id: null, period: 1, enter: 40 * 60, exit: 50 * 60),
      ]);
      final two = await p(3);
      expect(two.stints.map((s) => s.period), [0, 1]);
      expect(MinutesCalculator.minutes(two.playedSeconds(0)), 32);

      await live.setPlayerStints(matchId, p3.matchPlayerId, [
        (id: two.stints.last.id, period: 1, enter: 40 * 60, exit: 50 * 60),
      ]);
      final one = await p(3);
      expect(one.stints.single.id, two.stints.last.id);
      expect(MinutesCalculator.minutes(one.playedSeconds(0)), 10);
    });

    test('rechaza tramos fuera de su parte, al revés o solapados', () async {
      await finishedMatch();
      final p3 = await p(3);
      final id3 = p3.stints.single.id;
      Future<void> save(List<StintEdit> edits) =>
          live.setPlayerStints(matchId, p3.matchPlayerId, edits);

      // La salida pasa del final de la 1.ª parte (35') más el tiempo añadido.
      await expectLater(
        save([(id: id3, period: 0, enter: 0, exit: 60 * 60)]),
        invalidStints(),
      );
      // Sale antes de entrar.
      await expectLater(
        save([(id: id3, period: 0, enter: 30 * 60, exit: 20 * 60)]),
        invalidStints(),
      );
      // Entra antes de que empiece su parte.
      await expectLater(
        save([(id: id3, period: 1, enter: 20 * 60, exit: 40 * 60)]),
        invalidStints(),
      );
      // Dos tramos que se pisan.
      await expectLater(
        save([
          (id: id3, period: 0, enter: 0, exit: 22 * 60),
          (id: null, period: 0, enter: 20 * 60, exit: 30 * 60),
        ]),
        invalidStints(),
      );
      // Un tramo ajeno.
      await expectLater(
        save([
          (id: (await p(8)).stints.single.id, period: 0, enter: 0, exit: 60),
        ]),
        invalidStints(),
      );
      // Nada de lo anterior ha cambiado los datos.
      expect((await p(3)).stints.single.exit, 22 * 60);
    });

    test('no se puede con el partido en juego', () async {
      await live.startMatch(matchId, t0);
      final p3 = await p(3);
      await expectLater(
        live.setPlayerStints(matchId, p3.matchPlayerId, [
          (id: p3.stints.single.id, period: 0, enter: 0, exit: 600),
        ]),
        throwsA(
          isA<LiveException>().having(
            (e) => e.error,
            'error',
            LiveError.invalidPhase,
          ),
        ),
      );
    });
  });

  test('el estado se recupera de la BBDD (como al recargar la app)', () async {
    await live.startMatch(matchId, t0);
    await live.pause(matchId, at(10));
    await sub(3, 8, at(11)); // en pausa también se puede cambiar
    // Una "app nueva" sobre la misma BBDD reconstruye el mismo estado.
    final reopened = DriftLiveRepository(db);
    final s = await reopened.watch(matchId).first;
    expect(s.clock.phase, ClockPhase.paused);
    expect(s.clock.secondAt(at(120)), 10 * 60);
    expect(s.events.length, 1);
  });
}
