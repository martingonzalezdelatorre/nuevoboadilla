import 'package:banquillo/app/app.dart';
import 'package:banquillo/app/router.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/match_live/data/drift_live_repository.dart';
import 'package:banquillo/features/match_live/domain/live_repository.dart';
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

/// Monta todas las pantallas en distintos tamaños y comprueba que no hay
/// desbordamientos (RenderFlex overflow) ni otras excepciones de layout.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sizes = {
    'móvil': Size(390, 844),
    'móvil pequeño': Size(360, 640),
    'móvil horizontal': Size(844, 390),
    'tablet vertical': Size(820, 1180),
    'escritorio': Size(1366, 768),
  };

  const names = [
    'Alejandro Fernández-Montoya',
    'Bartolomé de las Heras',
    'Carlos',
    'Diego Sánchez',
    'Eduardo',
    'Francisco Javier Ruiz',
    'Gonzalo',
    'Héctor Martínez-Olmedo',
    'Iván',
    'Jorge Luis',
    'Kevin',
    'Lucas',
    'Mateo',
    'Nicolás',
    'Óscar',
    'Pablo',
  ];

  late AppDatabase db;
  late int teamId;
  late int firstPlayerId;
  late int liveId; // partido en juego
  late int finishedId; // partido terminado
  late int scheduledId; // partido programado
  late int breakId; // en el descanso, con la cuenta atrás en marcha
  late int breakOverId; // en el descanso, con la cuenta atrás terminada

  Future<void> seed() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await DriftClubRepository(db).setClubName('CD Prueba');
    final teams = DriftTeamRepository(db);
    final matches = DriftMatchRepository(db);
    final live = DriftLiveRepository(db);
    teamId = await teams.saveTeam(
      const d.Team(name: 'Infantil A Deportivo Boadilla', category: 'Infantil'),
    );
    for (var i = 0; i < names.length; i++) {
      final parts = names[i].split(' ');
      await teams.savePlayer(
        d.Player(
          teamId: teamId,
          firstName: parts.first,
          lastName: parts.skip(1).join(' '),
          defaultNumber: i + 1,
          position: i % 3 == 0 ? 'Delantero' : null,
        ),
      );
    }

    firstPlayerId = (await teams.watchPlayers(teamId).first).first.id!;

    Future<int> create(String rival, {int starters = 11}) async {
      final setup = await matches.loadSetup(teamId, null);
      final entries = [
        for (var i = 0; i < setup.entries.length; i++)
          setup.entries[i].copyWith(
            called: true,
            role: i < starters ? PlayerRole.starter : PlayerRole.substitute,
          ),
      ];
      return matches.saveSetup(
        setup.match.copyWith(
          opponent: rival,
          competition: 'Liga Regional Infantil · Jornada 12',
          config: const MatchConfig(playersOnField: 11, periodMinutes: 35),
        ),
        entries,
      );
    }

    Future<int> mp(int matchId, int number) async => (await live.load(
      matchId,
    )).players.firstWhere((p) => p.number == number).matchPlayerId;

    final past = DateTime.now().subtract(const Duration(days: 3));

    // Terminado.
    finishedId = await create('Club Deportivo Rival de Nombre Muy Largo');
    await live.startMatch(finishedId, past);
    await live.addGoal(
      finishedId,
      await mp(finishedId, 9),
      await mp(finishedId, 2),
      past.add(const Duration(minutes: 12)),
    );
    await live.substitute(
      finishedId,
      await mp(finishedId, 3),
      await mp(finishedId, 13),
      past.add(const Duration(minutes: 22)),
    );
    await live.addCard(
      finishedId,
      await mp(finishedId, 4),
      CardType.yellow,
      past.add(const Duration(minutes: 28)),
    );
    await live.addCard(
      finishedId,
      await mp(finishedId, 5),
      CardType.red,
      past.add(const Duration(minutes: 30)),
    );
    await live.addOpponentGoal(
      finishedId,
      past.add(const Duration(minutes: 31)),
    );
    await live.endPeriod(finishedId, past.add(const Duration(minutes: 37)));
    await live.startNextPeriod(
      finishedId,
      past.add(const Duration(minutes: 52)),
    );
    await live.finishMatch(finishedId, past.add(const Duration(minutes: 87)));

    // En juego (empezado hace 10 minutos).
    liveId = await create('Rival B');
    final start = DateTime.now().subtract(const Duration(minutes: 10));
    await live.startMatch(liveId, start);
    await live.addGoal(
      liveId,
      await mp(liveId, 7),
      null,
      start.add(const Duration(minutes: 5)),
    );
    await live.addCard(
      liveId,
      await mp(liveId, 4),
      CardType.yellow,
      start.add(const Duration(minutes: 6)),
    );

    // Programado.
    scheduledId = await create('Rival C');

    // En el descanso: a uno le quedan minutos y al otro ya se le acabaron.
    breakId = await create('Rival D');
    final s1 = DateTime.now().subtract(const Duration(minutes: 40));
    await live.startMatch(breakId, s1);
    await live.endPeriod(
      breakId,
      DateTime.now().subtract(const Duration(minutes: 2)),
    );
    breakOverId = await create('Rival E');
    await live.startMatch(breakOverId, s1);
    await live.endPeriod(
      breakOverId,
      DateTime.now().subtract(const Duration(minutes: 20)),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    // pumpAndSettle no vale: el cronómetro repinta cada segundo.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  setUpAll(() => initializeDateFormatting('es'));

  for (final entry in sizes.entries) {
    testWidgets('todas las pantallas sin overflow en ${entry.key}', (
      tester,
    ) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.runAsync(seed);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const BanquilloApp(),
        ),
      );
      await settle(tester);

      final locations = [
        '/',
        '/matches',
        '/match',
        '/teams',
        '/stats',
        '/settings',
        '/settings/club',
        '/teams/$teamId',
        '/teams/$teamId/matches',
        '/teams/$teamId/matches/new',
        '/teams/$teamId/matches/$scheduledId',
        '/teams/$teamId/matches/$liveId/live',
        '/teams/$teamId/matches/$scheduledId/live',
        '/teams/$teamId/matches/$breakId/live',
        '/teams/$teamId/matches/$breakOverId/live',
        '/teams/$teamId/matches/$finishedId/live',
        '/teams/$teamId/matches/$finishedId/summary',
        '/teams/$teamId/stats',
        '/teams/$teamId/players/$firstPlayerId',
      ];
      final problems = <String>[];
      final oldHandler = FlutterError.onError;
      var current = '';
      FlutterError.onError = (details) {
        final deep = details.toDiagnosticsNode().toStringDeep();
        // Ubicación (archivo:línea) del widget que causa el error.
        final m = RegExp(
          r'error-causing widget was:\s*\n\s*(.*)\n\s*(.*)',
        ).firstMatch(deep);
        final first = details.exceptionAsString().split('\n').first;
        final trace = details.stack.toString().split('\n').take(7).join(' / ');
        final where = first.contains('overflowed') ? '' : ' @ $trace';
        problems.add(
          '${entry.key} $current -> $first | ${m?.group(1)} ${m?.group(2)}$where',
        );
      };
      addTearDown(() => FlutterError.onError = oldHandler);
      for (final loc in locations) {
        current = loc;
        appRouter.go(loc);
        await settle(tester);
        tester.takeException();
      }
      FlutterError.onError = oldHandler;
      expect(
        problems.toSet().toList(),
        isEmpty,
        reason: 'Problemas de layout en ${entry.key}',
      );

      // Desmonta todo para cancelar temporizadores antes de cerrar la BBDD.
      appRouter.go('/');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }
}
