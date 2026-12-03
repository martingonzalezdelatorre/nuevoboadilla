import 'package:banquillo/app/app.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/formation.dart';
import 'package:banquillo/features/match_live/domain/live_match.dart';
import 'package:banquillo/features/match_setup/data/drift_match_repository.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Formation', () {
    test('interpreta y valida el nombre', () {
      expect(Formation.parse('4-4-2')!.lines, [4, 4, 2]);
      expect(Formation.parse('4-4-2')!.players, 11);
      expect(Formation.parse('4-4-2', players: 7), isNull);
      expect(Formation.parse('x-1'), isNull);
      expect(Formation.parse(null), isNull);
    });

    test('todas las tácticas ofrecidas suman los jugadores del formato', () {
      for (var n = 3; n <= 11; n++) {
        for (final f in Formation.forPlayers(n)) {
          expect(f.players, n, reason: '${f.name} para $n');
          expect(f.coordinates.length, n);
          expect(f.slotLines.length, n);
        }
        expect(Formation.defaultFor(n).players, n);
      }
    });

    test('resolve cae en la táctica por defecto si no encaja', () {
      expect(Formation.resolve('4-4-2', 7).name, '2-3-1');
      expect(Formation.resolve('3-2-1', 7).name, '3-2-1');
      expect(Formation.resolve(null, 11).name, '4-4-2');
    });

    test('el portero va abajo y el ataque arriba', () {
      final c = Formation.parse('4-4-2')!.coordinates;
      expect(c.first.$1, 0.5);
      expect(c.first.$2 < c[1].$2, isTrue); // portero por detrás de la defensa
      expect(c[1].$2 < c.last.$2, isTrue);
      expect(
        c.every((p) => p.$1 > 0 && p.$1 < 1 && p.$2 > 0 && p.$2 < 1),
        isTrue,
      );
      expect(c[1].$1 < c[4].$1, isTrue); // izquierda → derecha en la línea
    });
  });

  group('arrangeLineup', () {
    LivePlayer pl(int n, {String? pos, int? slot}) => LivePlayer(
      matchPlayerId: n,
      player: d.Player(
        id: n,
        teamId: 1,
        firstName: 'J$n',
        defaultNumber: n,
        position: pos,
      ),
      role: PlayerRole.starter,
      slot: slot,
    );

    test('portero a la portería y delanteros a la última línea', () {
      final f = Formation.parse('2-3-1')!; // 7 jugadores
      final field = [
        pl(1),
        pl(2),
        pl(3),
        pl(4),
        pl(5),
        pl(6, pos: 'Delantero'),
        pl(7, pos: 'Portero'),
      ];
      final out = arrangeLineup(f, field);
      expect(out[0]!.number, 7);
      expect(out.last!.number, 6);
      expect(out.nonNulls.length, 7);
    });

    test('respeta las posiciones fijadas', () {
      final f = Formation.parse('2-3-1')!;
      final out = arrangeLineup(f, [
        pl(1, slot: 3),
        pl(2, slot: 0),
        pl(3),
        pl(4),
        pl(5),
        pl(6),
        pl(7),
      ]);
      expect(out[3]!.number, 1);
      expect(out[0]!.number, 2);
      expect(out.nonNulls.length, 7);
    });
  });

  group('táctica, posiciones y descanso (BBDD)', () {
    late AppDatabase db;
    late DriftLiveRepository live;
    late int matchId;
    final t0 = DateTime(2026, 1, 1, 10);
    DateTime at(int min, [int sec = 0]) =>
        t0.add(Duration(minutes: min, seconds: sec));

    Future<LiveMatch> state() => live.load(matchId);
    Future<int> id(int number) async => (await state()).players
        .firstWhere((p) => p.number == number)
        .matchPlayerId;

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
      matchId = await matches.saveSetup(
        setup.match.copyWith(
          opponent: 'Rival',
          formation: '2-3-1',
          config: const MatchConfig(playersOnField: 7, breakMinutes: 10),
        ),
        [
          for (var i = 0; i < setup.entries.length; i++)
            setup.entries[i].copyWith(
              called: true,
              role: i < 7 ? PlayerRole.starter : PlayerRole.substitute,
            ),
        ],
      );
    });
    tearDown(() => db.close());

    test('la táctica y el descanso se guardan con el partido', () async {
      final s = await state();
      expect(s.info.formation, '2-3-1');
      expect(s.info.config.breakMinutes, 10);
      expect(s.formation.name, '2-3-1');
    });

    test('antes de empezar los titulares ya están sobre el campo', () async {
      final s = await state();
      expect(s.clock.phase, ClockPhase.notStarted);
      expect(s.lineup.nonNulls.map((p) => p.number).toSet(), {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      });
      expect(s.benchPlayers.map((p) => p.number), [8, 9, 10]);
    });

    test('cambiar de táctica conserva a los jugadores', () async {
      final before = (await state()).lineup.map((p) => p!.number).toList();
      await live.setFormation(matchId, '3-2-1');
      final s = await state();
      expect(s.info.formation, '3-2-1');
      expect(s.lineup.map((p) => p!.number).toList(), before);
      // Una táctica de otro formato se rechaza.
      expect(
        () => live.setFormation(matchId, '4-4-2'),
        throwsA(isA<LiveException>()),
      );
    });

    test('el suplente ocupa la posición del que sale (y se deshace)', () async {
      await live.startMatch(matchId, t0);
      final slot3 = (await state()).lineup.indexWhere((p) => p?.number == 3);
      await live.substitute(matchId, await id(3), await id(8), at(20));
      var s = await state();
      expect(s.lineup[slot3]!.number, 8);
      expect(s.benchPlayers.map((p) => p.number), contains(3));
      await live.undoLastSubstitution(matchId, at(21));
      s = await state();
      expect(s.lineup[slot3]!.number, 3);
    });

    test('dos del campo intercambian posiciones', () async {
      await live.startMatch(matchId, t0);
      final before = (await state()).lineup.map((p) => p!.number).toList();
      await live.swapLineup(matchId, await id(2), await id(5));
      final after = (await state()).lineup.map((p) => p!.number).toList();
      final i2 = before.indexOf(2);
      final i5 = before.indexOf(5);
      expect(after[i2], 5);
      expect(after[i5], 2);
    });

    test('antes de empezar, titular y suplente se intercambian', () async {
      final slot3 = (await state()).lineup.indexWhere((p) => p?.number == 3);
      await live.swapLineup(matchId, await id(3), await id(9));
      final s = await state();
      expect(s.lineup[slot3]!.number, 9);
      expect(s.benchPlayers.map((p) => p.number), contains(3));
      await live.startMatch(matchId, t0);
      final started = await state();
      expect(started.onField.map((p) => p.number), contains(9));
      expect(started.onField.map((p) => p.number), isNot(contains(3)));
    });

    test(
      'en juego, campo ↔ banquillo solo va por un cambio, no por swap',
      () async {
        await live.startMatch(matchId, t0);
        expect(
          () async => live.swapLineup(matchId, await id(3), await id(8)),
          throwsA(
            isA<LiveException>().having(
              (e) => e.error,
              'error',
              LiveError.invalidPhase,
            ),
          ),
        );
      },
    );

    test(
      'varios cambios a la vez: mismo minuto y entra/sale cada uno',
      () async {
        await live.startMatch(matchId, t0);
        final i3 = await id(3),
            i4 = await id(4),
            i8 = await id(8),
            i9 = await id(9);
        await live.substituteMany(matchId, [(i3, i8), (i4, i9)], at(10));
        final s = await state();
        expect(s.onField.map((p) => p.number), containsAll([8, 9]));
        expect(s.onField.map((p) => p.number), isNot(contains(3)));
        expect(s.onField.map((p) => p.number), isNot(contains(4)));
        final sec = s.clock.secondAt(at(10));
        // Los que salen se quedan con los minutos jugados.
        expect(
          MinutesCalculator.minutes(s.playerById(i3)!.playedSeconds(sec)),
          10,
        );
        expect(s.playerById(i8)!.playedSeconds(sec), 0);
      },
    );

    test('si un cambio no es válido no se aplica ninguno', () async {
      await live.startMatch(matchId, t0);
      final i3 = await id(3),
          i8 = await id(8),
          i2 = await id(2),
          i5 = await id(5);
      await expectLater(
        live.substituteMany(matchId, [(i3, i8), (i2, i5)], at(10)),
        throwsA(isA<LiveException>()),
      );
      final s = await state();
      expect(s.onField.map((p) => p.number), contains(3));
      expect(s.onField.map((p) => p.number), isNot(contains(8)));
    });

    test(
      'quien vuelve al campo suma los minutos nuevos a los que tenía',
      () async {
        await live.startMatch(matchId, t0);
        final i3 = await id(3), i8 = await id(8);
        await live.substituteMany(matchId, [(i3, i8)], at(10)); // 3 sale: 10'
        await live.substituteMany(matchId, [
          (await id(8), await id(3)),
        ], at(20)); // 3 vuelve
        final s = await state();
        final sec = s.clock.secondAt(at(25));
        expect(s.playerById(i3)!.playedSeconds(sec), 15 * 60); // 10' + 5'
        expect(s.playerById(i8)!.playedSeconds(sec), 10 * 60);
      },
    );

    test('cuenta atrás del descanso', () async {
      await live.startMatch(matchId, t0);
      final ended = at(35);
      expect((await state()).clock.breakRemaining(ended), isNull); // jugando
      await live.endPeriod(matchId, ended);
      final clock = (await state()).clock;
      expect(clock.phase, ClockPhase.betweenPeriods);
      expect(clock.breakRemaining(ended), 600);
      expect(clock.breakRemaining(ended.add(const Duration(minutes: 3))), 420);
      expect(clock.breakRemaining(ended.add(const Duration(minutes: 10))), 0);
      expect(clock.breakRemaining(ended.add(const Duration(minutes: 25))), 0);
      expect(MatchClock.countdownText(420), '07:00');

      // El árbitro da otro tiempo: 5 minutos.
      await live.setBreakMinutes(matchId, 5);
      final c2 = (await state()).clock;
      expect(c2.breakRemaining(ended.add(const Duration(minutes: 2))), 180);
    });

    test('la última parte no tiene descanso', () async {
      await live.startMatch(matchId, t0);
      await live.endPeriod(matchId, at(35));
      await live.startNextPeriod(matchId, at(45));
      await live.endPeriod(matchId, at(80));
      final clock = (await state()).clock;
      expect(clock.hasNextPeriod, isFalse);
      expect(clock.breakRemaining(at(81)), isNull);
    });
  });

  group('pantalla del campo', () {
    late AppDatabase db;
    late int teamId;
    late int matchId;

    Future<void> seed() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await DriftClubRepository(db).setClubName('CD Prueba');
      final teams = DriftTeamRepository(db);
      final matches = DriftMatchRepository(db);
      teamId = await teams.saveTeam(const d.Team(name: 'Infantil'));
      for (var i = 1; i <= 10; i++) {
        await teams.savePlayer(
          d.Player(
            teamId: teamId,
            firstName: 'Jug$i',
            lastName: 'Apellido',
            defaultNumber: i,
            position: i == 1 ? 'Portero' : null,
          ),
        );
      }
      final setup = await matches.loadSetup(teamId, null);
      matchId = await matches.saveSetup(
        setup.match.copyWith(
          opponent: 'Rival',
          config: const MatchConfig(playersOnField: 7, breakMinutes: 10),
        ),
        [
          for (var i = 0; i < setup.entries.length; i++)
            setup.entries[i].copyWith(
              called: true,
              role: i < 7 ? PlayerRole.starter : PlayerRole.substitute,
            ),
        ],
      );
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    setUpAll(() => initializeDateFormatting('es'));

    for (final size in const [
      Size(390, 844),
      Size(360, 640),
      Size(844, 390),
      Size(1366, 768),
    ]) {
      testWidgets('Iniciar → Descanso → cuenta atrás → Iniciar ($size)', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.runAsync(seed);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: const BanquilloApp(),
          ),
        );
        appRouter.go('/teams/$teamId/matches/$matchId/live');
        await settle(tester);

        // Antes de empezar: titulares en el campo, suplentes en el banquillo.
        expect(find.text('Iniciar'), findsOneWidget);
        expect(find.text('BANQUILLO'), findsOneWidget);
        expect(find.textContaining('Táctica 2-3-1'), findsOneWidget);
        expect(find.text('Descanso'), findsNothing);

        await tester.ensureVisible(find.text('Iniciar'));
        await tester.tap(find.text('Iniciar'));
        await settle(tester);
        expect(find.text('Iniciar'), findsNothing);
        expect(find.text('Descanso'), findsOneWidget);

        // Descanso (con confirmación): el reloj se para y arranca la cuenta
        // atrás de 10 minutos.
        await tester.ensureVisible(find.text('Descanso'));
        await tester.tap(find.text('Descanso'));
        await settle(tester);
        await tester.tap(find.text('Confirmar'));
        await settle(tester);
        expect(
          find.textContaining(RegExp(r'Descanso (10:00|09:5\d)')),
          findsOneWidget,
        );
        expect(find.text('Terminar descanso'), findsOneWidget);
        expect(find.text('Iniciar'), findsNothing);

        // Se puede cambiar la duración del descanso (5 minutos).
        await tester.ensureVisible(
          find.textContaining(RegExp(r'Descanso (10:00|09:5\d)')),
        );
        await tester.tap(
          find.textContaining(RegExp(r'Descanso (10:00|09:5\d)')),
        );
        await settle(tester);
        await tester.tap(find.widgetWithText(ChoiceChip, '5'));
        await tester.pump();
        await tester.tap(find.text('Guardar'));
        await settle(tester);
        expect(
          find.textContaining(RegExp(r'Descanso (05:00|04:5\d)')),
          findsOneWidget,
        );

        // Saltar el descanso inicia la 2.ª parte.
        await tester.ensureVisible(find.text('Terminar descanso'));
        await tester.tap(find.text('Terminar descanso'));
        await settle(tester);
        expect(find.text('Descanso'), findsNothing);
        expect(find.text('2ª parte'), findsOneWidget);

        appRouter.go('/');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      });
    }

    for (final inPlay in [false, true]) {
      testWidgets(
        'campo + banquillo: '
        '${inPlay ? "en juego el cambio queda preparado hasta Realizar cambios" : "antes de empezar se intercambian al instante"}',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.runAsync(seed);
          final live = DriftLiveRepository(db);
          if (inPlay) {
            await tester.runAsync(
              () => live.startMatch(matchId, DateTime.now()),
            );
          }
          await tester.pumpWidget(
            ProviderScope(
              overrides: [databaseProvider.overrideWithValue(db)],
              child: const BanquilloApp(),
            ),
          );
          appRouter.go('/teams/$teamId/matches/$matchId/live');
          await settle(tester);

          Future<Set<int>> onPitch() async {
            final s = await tester.runAsync(() => live.load(matchId));
            return {
              for (final p in s!.players)
                if (s.onPitch(p)) p.number,
            };
          }

          final apply = find.textContaining('Realizar cambios');

          // 1.º un jugador del campo (queda marcado)…
          await tester.tap(find.text('4'));
          await settle(tester);
          expect(find.textContaining('Toca un suplente'), findsOneWidget);
          // …y 2.º uno del banquillo: el 4 sale y el 9 entra.
          await tester.tap(find.text('9'));
          await settle(tester);
          expect(find.textContaining('Toca un suplente'), findsNothing);

          var field = await onPitch();
          if (!inPlay) {
            expect(field, contains(9));
            expect(field, isNot(contains(4)));
            expect(apply, findsNothing);
          } else {
            // Todavía no se ha hecho: solo está preparado.
            expect(field, contains(4));
            expect(field, isNot(contains(9)));
            expect(apply, findsOneWidget);
            expect(find.text('Realizar cambios (1)'), findsOneWidget);

            // Tocar a uno de los dos del cambio preparado lo anula.
            await tester.tap(find.text('4'));
            await settle(tester);
            expect(apply, findsNothing);

            // Se vuelve a preparar y ahora sí se realiza.
            await tester.tap(find.text('4'));
            await settle(tester);
            await tester.tap(find.text('9'));
            await settle(tester);
            await tester.ensureVisible(apply);
            await tester.tap(apply);
            await settle(tester);
            field = await onPitch();
            expect(field, contains(9));
            expect(field, isNot(contains(4)));
            expect(apply, findsNothing);

            // Y al revés: el 4 (ahora en el banquillo) vuelve por el 9.
            await tester.tap(find.text('4'));
            await settle(tester);
            expect(find.textContaining('Toca a quien sale'), findsOneWidget);
            await tester.tap(find.text('9'));
            await settle(tester);
            await tester.ensureVisible(apply);
            await tester.tap(apply);
            await settle(tester);
            field = await onPitch();
            expect(field, contains(4));
            expect(field, isNot(contains(9)));
          }

          appRouter.go('/');
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 1));
          await tester.runAsync(db.close);
        },
      );
    }
  });
}
