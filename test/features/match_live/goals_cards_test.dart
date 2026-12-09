import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_live/domain/live_repository.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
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
  Future<LivePlayer> p(int n) async =>
      (await state()).players.firstWhere((x) => x.number == n);
  Future<int> id(int n) async => (await p(n)).matchPlayerId;

  Matcher liveError(LiveError e) =>
      throwsA(isA<LiveException>().having((x) => x.error, 'error', e));

  // Dorsales 1..10; titulares 1..7 (7 en el campo), suplentes 8..10.
  setUp(() async {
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
          role: i < 7 ? PlayerRole.starter : PlayerRole.substitute,
        ),
    ];
    matchId = await matches.saveSetup(
      setup.match.copyWith(
        opponent: 'Rival',
        config: const MatchConfig(playersOnField: 7, periodMinutes: 35),
      ),
      entries,
    );
    await live.startMatch(matchId, t0);
  });
  tearDown(() => db.close());

  group('goles', () {
    test('gol con asistencia y marcador', () async {
      await live.addGoal(matchId, await id(9 - 2), await id(2), at(12));
      final s = await state();
      expect(s.ourScore, 1);
      expect(s.rivalScore, 0);
      final e = s.events.single;
      expect(e.type, EventType.goal);
      expect(e.second, 12 * 60);
      expect(s.playerById(e.matchPlayer1Id)!.number, 7);
      expect(s.playerById(e.matchPlayer2Id)!.number, 2);
    });

    test('gol sin asistencia', () async {
      await live.addGoal(matchId, await id(7), null, at(3));
      expect((await state()).events.single.matchPlayer2Id, isNull);
    });

    test('el goleador debe estar en el campo', () async {
      expect(
        () => live.addGoal(matchId, 0 + 99999, null, at(3)),
        liveError(LiveError.playerNotOnField),
      );
      expect(
        () async => live.addGoal(matchId, await id(9), null, at(3)),
        liveError(LiveError.playerNotOnField),
      ); // suplente
    });

    test('el asistente debe estar en el campo y no ser el goleador', () async {
      expect(
        () async => live.addGoal(matchId, await id(7), await id(7), at(3)),
        liveError(LiveError.playerNotOnField),
      );
      expect(
        () async => live.addGoal(matchId, await id(7), await id(9), at(3)),
        liveError(LiveError.playerNotOnField),
      );
    });

    test('gol del rival y gol en propia puerta suman al rival', () async {
      await live.addOpponentGoal(matchId, at(5));
      await live.addOwnGoal(matchId, await id(3), at(9));
      final s = await state();
      expect(s.ourScore, 0);
      expect(s.rivalScore, 2);
      expect(s.events.map((e) => e.type), [
        EventType.opponentGoal,
        EventType.ownGoal,
      ]);
    });

    test('tras un cambio, marca el que ha entrado y no el que salió', () async {
      await live.substitute(matchId, await id(3), await id(8), at(10));
      await live.addGoal(matchId, await id(8), null, at(15));
      expect(
        () async => live.addGoal(matchId, await id(3), null, at(16)),
        liveError(LiveError.playerNotOnField),
      );
    });

    test('no se anotan goles antes de empezar ni tras terminar', () async {
      await live.finishMatch(matchId, at(30));
      expect(
        () => live.addOpponentGoal(matchId, at(31)),
        liveError(LiveError.notInProgress),
      );
    });

    test('editar el minuto de un gol: dentro y fuera de rango', () async {
      await live.substitute(matchId, await id(3), await id(8), at(10));
      await live.addGoal(matchId, await id(8), null, at(15));
      final ev = (await state()).events.last;
      // 8 entró a los 10': antes de entrar no puede marcar.
      expect(
        () => live.editEventSecond(matchId, ev.id, 9 * 60, at(20)),
        liveError(LiveError.invalidMinute),
      );
      await live.editEventSecond(matchId, ev.id, 12 * 60, at(20));
      expect((await state()).events.last.second, 12 * 60);
      // No puede ser futuro.
      expect(
        () => live.editEventSecond(matchId, ev.id, 40 * 60, at(20)),
        liveError(LiveError.invalidMinute),
      );
    });

    test('borrar un gol baja el marcador', () async {
      await live.addGoal(matchId, await id(7), null, at(3));
      final ev = (await state()).events.single;
      await live.deleteEvent(matchId, ev.id, at(4));
      expect((await state()).ourScore, 0);
    });

    test('los goles se pueden anotar en pausa', () async {
      await live.pause(matchId, at(5));
      await live.addOpponentGoal(matchId, at(8));
      expect((await state()).events.single.second, 5 * 60); // reloj congelado
    });
  });

  group('tarjetas', () {
    test('amarilla: queda registrada y el jugador sigue en el campo', () async {
      final out = await live.addCard(
        matchId,
        await id(4),
        CardType.yellow,
        at(20),
      );
      expect(out, CardOutcome.yellow);
      final s = await state();
      expect(s.players.firstWhere((x) => x.number == 4).yellowCount, 1);
      expect(s.onField.map((x) => x.number), contains(4));
      expect(s.events.single.type, EventType.yellow);
    });

    test('segunda amarilla = roja automática y expulsión', () async {
      await live.addCard(matchId, await id(4), CardType.yellow, at(20));
      final out = await live.addCard(
        matchId,
        await id(4),
        CardType.yellow,
        at(30),
      );
      expect(out, CardOutcome.secondYellowRed);
      final s = await state();
      final p4 = s.players.firstWhere((x) => x.number == 4);
      expect(p4.sentOff, isTrue);
      expect(p4.yellowCount, 2);
      expect(s.events.map((e) => e.type), [
        EventType.yellow,
        EventType.yellow,
        EventType.red,
      ]);
      // Cierra su tramo en el minuto de la roja y el equipo queda con uno menos.
      expect(p4.stints.single.exit, 30 * 60);
      expect(s.onField.length, 6);
      expect(s.onField.map((x) => x.number), isNot(contains(4)));
    });

    test('roja directa saca al jugador y cierra el tramo', () async {
      final out = await live.addCard(
        matchId,
        await id(2),
        CardType.red,
        at(15),
      );
      expect(out, CardOutcome.red);
      final s = await state();
      expect(s.onField.length, 6);
      expect((await p(2)).stints.single.exit, 15 * 60);
      expect(MinutesCalculator.minutes((await p(2)).playedSeconds(99999)), 15);
    });

    test(
      'un expulsado no puede volver a entrar (aunque se permita reentrada)',
      () async {
        await live.addCard(matchId, await id(2), CardType.red, at(15));
        expect(
          () async =>
              live.substitute(matchId, await id(3), await id(2), at(20)),
          liveError(LiveError.playerNotAvailable),
        );
      },
    );

    test('un expulsado no recibe más tarjetas', () async {
      await live.addCard(matchId, await id(2), CardType.red, at(15));
      expect(
        () async => live.addCard(matchId, await id(2), CardType.yellow, at(16)),
        liveError(LiveError.playerNotAvailable),
      );
    });

    test(
      'tras la roja se puede cambiar a otro jugador, quedando con 6',
      () async {
        await live.addCard(matchId, await id(2), CardType.red, at(15));
        await live.substitute(matchId, await id(3), await id(8), at(20));
        expect((await state()).onField.length, 6);
      },
    );

    test('roja a un suplente: expulsado sin tramo que cerrar', () async {
      await live.addCard(matchId, await id(9), CardType.red, at(15));
      final s = await state();
      expect(s.players.firstWhere((x) => x.number == 9).sentOff, isTrue);
      expect(s.onField.length, 7);
      expect(
        () async => live.substitute(matchId, await id(3), await id(9), at(20)),
        liveError(LiveError.playerNotAvailable),
      );
    });

    test('un expulsado no vuelve en la 2.ª parte', () async {
      await live.addCard(matchId, await id(2), CardType.red, at(15));
      await live.endPeriod(matchId, at(35));
      await live.startNextPeriod(matchId, at(50));
      final s = await state();
      expect(s.onField.length, 6);
      expect((await p(2)).stints.length, 1);
    });

    test('roja en el descanso: no vuelve a salir al campo', () async {
      await live.endPeriod(matchId, at(35));
      await live.addCard(matchId, await id(2), CardType.red, at(36));
      var s = await state();
      expect(s.onField.length, 6); // en el descanso ya no cuenta
      final ev = s.events.single;
      expect(ev.period, 0);
      expect(ev.second, 35 * 60);
      await live.startNextPeriod(matchId, at(50));
      s = await state();
      expect(s.onField.length, 6);
    });

    test(
      'quitar una amarilla; no se puede quitar roja ni 2.ª amarilla',
      () async {
        await live.addCard(matchId, await id(4), CardType.yellow, at(20));
        final yellow = (await state()).events.single;
        await live.deleteEvent(matchId, yellow.id, at(21));
        expect((await p(4)).yellowCount, 0);
        expect((await state()).events, isEmpty);

        await live.addCard(matchId, await id(5), CardType.red, at(22));
        final red = (await state()).events.single;
        expect(
          () => live.deleteEvent(matchId, red.id, at(23)),
          liveError(LiveError.undoNotPossible),
        );
      },
    );

    test(
      'un gol de un jugador expulsado no se puede mover a después de la roja',
      () async {
        await live.addGoal(matchId, await id(2), null, at(10));
        await live.addCard(matchId, await id(2), CardType.red, at(15));
        final goal = (await state()).events.first;
        expect(
          () => live.editEventSecond(matchId, goal.id, 20 * 60, at(30)),
          liveError(LiveError.invalidMinute),
        );
        await live.editEventSecond(matchId, goal.id, 14 * 60, at(30));
      },
    );
  });

  group('lesiones', () {
    test('se anota sin sacar al jugador del campo', () async {
      await live.addInjury(matchId, await id(3), at(18));
      final s = await state();
      final e = s.events.single;
      expect(e.type, EventType.injury);
      expect(e.second, 18 * 60);
      expect(s.playerById(e.matchPlayer1Id)!.number, 3);
      expect(s.onField.map((x) => x.number), contains(3));
      // No cambia el marcador.
      expect(s.ourScore, 0);
      expect(s.rivalScore, 0);
    });

    test('también un suplente puede estar lesionado', () async {
      await live.addInjury(matchId, await id(9), at(5));
      expect((await state()).events.single.type, EventType.injury);
    });

    test('un expulsado no puede lesionarse', () async {
      final four = await id(4);
      await live.addCard(matchId, four, CardType.red, at(10));
      expect(
        () => live.addInjury(matchId, four, at(11)),
        liveError(LiveError.playerNotAvailable),
      );
    });

    test('se puede cambiar el minuto y borrar', () async {
      await live.addInjury(matchId, await id(3), at(18));
      final e = (await state()).events.single;
      await live.editEventSecond(matchId, e.id, 20 * 60, at(30));
      expect((await state()).events.single.second, 20 * 60);
      await live.deleteEvent(matchId, e.id, at(31));
      expect((await state()).events, isEmpty);
    });
  });
}
