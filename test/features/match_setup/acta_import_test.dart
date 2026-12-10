import 'dart:io';

import 'package:banquillo/features/match_live/domain/live_match.dart'
    show EventType;
import 'package:banquillo/features/match_setup/domain/acta_import.dart';
import 'package:banquillo/features/match_setup/domain/match_setup.dart';
import 'package:banquillo/features/teams/domain/team.dart';
import 'package:flutter_test/flutter_test.dart';

/// Actas de la RFFM (datos reales, reducidos al JSON del partido): un juvenil,
/// con cambios anotados, y un infantil, sin ellos.
void main() {
  final juvenil = File(
    'test/fixtures/rffm_acta_juvenil.html',
  ).readAsStringSync();
  final infantil = File(
    'test/fixtures/rffm_acta_infantil.html',
  ).readAsStringSync();
  final juvenilText = File(
    'test/fixtures/rffm_acta_juvenil.txt',
  ).readAsStringSync().replaceAll('\r\n', '\n');

  // Plantilla con algunos jugadores del juvenil (nombre y apellidos al revés
  // que en el acta, y uno con otro dorsal).
  var nextId = 1;
  Player player(String first, String last, int number) => Player(
    id: nextId++,
    teamId: 1,
    firstName: first,
    lastName: last,
    defaultNumber: number,
  );

  const config = MatchConfig();
  const juvenilRules = ActaRules(
    periodMinutes: 45,
    numPeriods: 2,
    registeredSubs: true,
  );

  PlannedPlayer byNumber(ActaImportPlan plan, int number) =>
      plan.players.firstWhere((p) => p.number == number);

  group('acta de la web de la federación', () {
    test('lee cabecera, equipos, marcador y jugadores', () {
      final a = parseFederationActa(juvenil)!;
      expect(a.competition, 'PRIMERA JUVENIL');
      expect(a.round, 12);
      expect(a.date, DateTime(2026, 11, 29));
      expect(a.time, (hour: 13, minute: 40));
      expect(a.home.team, "C.D. NUEVO BOADILLA 'H'");
      expect(a.away.team, 'C.D. NEWMAN');
      expect((a.home.score, a.away.score), (3, 9));
      expect(a.home.players, hasLength(14));
      expect(a.home.players.where((p) => p.starter), hasLength(11));
      expect(a.home.subs, hasLength(3));
      expect(a.away.subs, hasLength(6));
      expect(a.home.goals.map((g) => g.minute), [31, 85, 88]);
      expect(a.away.cards.single.minute, 78);
      expect(a.cardsApproximate, isFalse);
    });

    test('una página ajena no es un acta', () {
      expect(readActa('<html><body>hola</body></html>'), isNull);
      expect(
        parseFederationActa(
          '<script id="__NEXT_DATA__" type="application/json">{"a":1}</script>',
        ),
        isNull,
      );
    });
  });

  group('reglas por categoría', () {
    test('juvenil y cadete usan los cambios; infantil y menores, no', () {
      ActaRules rules(String? comp, {String? cat, bool subs = false}) =>
          ActaRules.forActa(
            competition: comp,
            teamCategory: cat,
            hasSubs: subs,
            fallback: config,
          );
      expect(rules('PRIMERA JUVENIL').registeredSubs, isTrue);
      expect(rules('PRIMERA JUVENIL').periodMinutes, 45);
      expect(rules('PRIMERA CADETE').registeredSubs, isTrue);
      expect(rules('PRIMERA CADETE').periodMinutes, 40);
      expect(rules('SEGUNDA INFANTIL ').registeredSubs, isFalse);
      expect(rules('SEGUNDA INFANTIL ').periodMinutes, 35); // el del partido
      expect(rules('ALEVÍN 1º AÑO').registeredSubs, isFalse);
      // Desconocida: se mira la categoría del equipo y, si no, si hay cambios.
      expect(rules('TROFEO', cat: 'Cadete').registeredSubs, isTrue);
      expect(rules('TROFEO', subs: true).registeredSubs, isTrue);
      expect(rules('TROFEO').registeredSubs, isFalse);
    });
  });

  group('juvenil: minutos con los cambios del acta', () {
    final acta = parseFederationActa(juvenil)!;
    final plan = buildActaPlan(
      acta: acta,
      ourIsHome: true,
      teamId: 1,
      roster: [
        player('Pablo', 'Monreal Roberto', 25),
        player('Matias', 'Morales Cáceres', 2),
        player('Nicolas', 'Gonzalez Ferrero', 12),
        // Mismo nombre con los apellidos en otro orden, y otro dorsal.
        player('Oscar', 'Soto Rojas Garcia', 99),
      ],
      rules: juvenilRules,
    );

    test('titulares juegan el partido; los cambios reparten los minutos', () {
      expect(byNumber(plan, 25).minutes, 90); // portero
      expect(byNumber(plan, 2).minutes, 45); // sale en el descanso
      expect(byNumber(plan, 19).minutes, 45);
      expect(byNumber(plan, 14).minutes, 52); // sale en el 52'
      expect(byNumber(plan, 15).minutes, 45); // entra en el descanso
      expect(byNumber(plan, 11).minutes, 45);
      expect(byNumber(plan, 9).minutes, 38); // entra en el 52'
      expect(plan.config.periodMinutes, 45);
      expect(plan.config.playersOnField, 11);
    });

    test('un tramo que cruza el descanso se parte en dos partes', () {
      final st = byNumber(plan, 25).stints;
      expect(st, hasLength(2));
      expect((st[0].enter, st[0].exit, st[0].period), (0, 2700, 0));
      expect(st[0].closedByPeriod, isTrue);
      expect((st[1].enter, st[1].exit, st[1].period), (2700, 5400, 1));
      // El que sale en el descanso solo tiene tramo en la 1.ª parte.
      expect(byNumber(plan, 2).stints.single.exit, 2700);
      // El que entra en el descanso, solo en la 2.ª.
      expect(byNumber(plan, 15).stints.single.period, 1);
    });

    test('goles, resultado y cambios (también de los suplentes)', () {
      expect((plan.ourScore, plan.rivalScore), (3, 9));
      final goals = plan.events.where((e) => e.type == EventType.goal);
      expect(goals, hasLength(3));
      expect(
        plan.players[goals.first.player1!].player.fullName,
        'Nicolas Gonzalez Ferrero',
      );
      expect(goals.first.second, 31 * 60);
      expect(
        plan.events.where((e) => e.type == EventType.opponentGoal),
        hasLength(9),
      );
      final subs = plan.events.where((e) => e.type == EventType.substitution);
      expect(subs, hasLength(3));
      // Cada cambio enlaza el tramo que se cierra y el que se abre.
      for (final s in subs) {
        expect(s.stintOut!.exit, s.second);
        expect(s.stintIn!.enter, s.second);
      }
      // Las tarjetas del rival no cuentan.
      expect(
        plan.events.where(
          (e) => e.type == EventType.yellow || e.type == EventType.red,
        ),
        isEmpty,
      );
      expect(plan.unmatchedEvents, 0);
    });

    test('empareja con la plantilla por nombre y da de alta al resto', () {
      expect(byNumber(plan, 25).isNew, isFalse);
      expect(byNumber(plan, 2).isNew, isFalse);
      // Mismo jugador con los apellidos en otro orden, aunque cambie el dorsal.
      final oscar = byNumber(plan, 9);
      expect(oscar.isNew, isFalse);
      expect(oscar.existing!.defaultNumber, 99);
      expect(plan.newPlayers, 14 - 4);
      final nuevo = byNumber(plan, 4);
      expect(nuevo.isNew, isTrue);
      expect(nuevo.player.firstName, 'Martin');
      expect(nuevo.player.lastName, 'Muñoz Consuegra');
      expect(nuevo.player.defaultNumber, 4);
    });

    test('jugando de visitante se leen los datos del otro lado', () {
      final away = buildActaPlan(
        acta: acta,
        ourIsHome: false,
        teamId: 1,
        roster: const [],
        rules: juvenilRules,
      );
      expect((away.ourScore, away.rivalScore), (9, 3));
      expect(away.players, hasLength(17));
      // Su amarilla (78') sí cuenta ahora, y Urbano no sale: queda con 90'.
      final yellow = away.events.singleWhere((e) => e.type == EventType.yellow);
      expect(yellow.second, 78 * 60);
      expect(away.players[yellow.player1!].number, 26);
      expect(away.players[yellow.player1!].yellowCount, 1);
      expect(byNumber(away, 26).minutes, 90);
      // 7 goles de Ortiz (19'), etc.: 9 goles, cada uno con su goleador.
      expect(away.events.where((e) => e.type == EventType.goal), hasLength(9));
      // Un titular que sale y otro que entra: 27 sale en el descanso.
      expect(byNumber(away, 27).minutes, 45);
      expect(byNumber(away, 7).minutes, 45);
    });
  });

  group('infantil: sin minutos en el acta', () {
    final acta = parseFederationActa(infantil)!;
    final rules = ActaRules.forActa(
      competition: acta.competition,
      hasSubs: acta.home.subs.isNotEmpty,
      fallback: config,
    );
    final plan = buildActaPlan(
      acta: acta,
      ourIsHome: true,
      teamId: 1,
      roster: const [],
      rules: rules,
    );

    test('titulares, todo el partido; suplentes, 25 minutos', () {
      expect(rules.registeredSubs, isFalse);
      expect(plan.config.periodMinutes, 35);
      expect(plan.players, hasLength(16));
      for (final p in plan.players) {
        expect(
          p.minutes,
          p.role == PlayerRole.starter ? 70 : 25,
          reason: p.player.fullName,
        );
      }
      expect(
        plan.events.where((e) => e.type == EventType.substitution),
        isEmpty,
      );
    });

    test('goles propios y resultado', () {
      expect((plan.ourScore, plan.rivalScore), (2, 0));
      final goals = plan.events.where((e) => e.type == EventType.goal);
      expect(goals, hasLength(2));
      expect(
        plan.players[goals.first.player1!].player.fullName,
        'Adham Nashashibi Karoui',
      );
    });
  });

  group('tarjetas', () {
    ActaImportPlan plan(
      List<ActaCard> cards, {
      bool registered = true,
      List<ActaSub> subs = const [],
    }) {
      final players = [
        for (var i = 1; i <= 12; i++)
          ActaPlayer(
            code: '$i',
            number: i,
            name: 'APELLIDO$i, NOMBRE$i',
            starter: i <= 11,
          ),
      ];
      return buildActaPlan(
        acta: Acta(
          home: ActaSide(
            team: 'Nosotros',
            score: 0,
            players: players,
            cards: cards,
            subs: subs,
          ),
          away: const ActaSide(team: 'Rival', score: 0),
        ),
        ourIsHome: true,
        teamId: 1,
        roster: const [],
        rules: ActaRules(
          periodMinutes: 45,
          numPeriods: 2,
          registeredSubs: registered,
        ),
      );
    }

    test('la roja deja al jugador sin jugar desde ese minuto', () {
      final p = plan([
        const ActaCard(
          code: '3',
          name: 'APELLIDO3, NOMBRE3',
          minute: 60,
          red: true,
        ),
      ]);
      final three = byNumber(p, 3);
      expect(three.sentOff, isTrue);
      expect(three.minutes, 60);
      expect(p.events.where((e) => e.type == EventType.red), hasLength(1));
    });

    test('segunda amarilla: dos amarillas y una roja', () {
      final p = plan([
        const ActaCard(code: '4', name: 'APELLIDO4, NOMBRE4', minute: 20),
        const ActaCard(
          code: '4',
          name: 'APELLIDO4, NOMBRE4',
          minute: 70,
          secondYellow: true,
        ),
      ]);
      final four = byNumber(p, 4);
      expect(four.yellowCount, 2);
      expect(four.sentOff, isTrue);
      expect(four.minutes, 70);
      expect(p.events.where((e) => e.type == EventType.yellow), hasLength(2));
      expect(p.events.where((e) => e.type == EventType.red), hasLength(1));
    });

    test('sin cambios en el acta, la roja también corta al suplente', () {
      final p = plan([
        const ActaCard(
          code: '12',
          name: 'APELLIDO12, NOMBRE12',
          minute: 55,
          red: true,
        ),
      ], registered: false);
      // Suplente: entra en la 2.ª parte (45') y la roja es al 55'.
      expect(byNumber(p, 12).minutes, 10);
    });

    test('una tarjeta sin minuto no recorta los minutos', () {
      final p = plan([
        const ActaCard(code: '5', name: 'APELLIDO5, NOMBRE5', red: true),
      ]);
      expect(byNumber(p, 5).minutes, 90);
      expect(byNumber(p, 5).sentOff, isTrue);
    });
  });

  group('quién es el equipo propio', () {
    final acta = parseFederationActa(juvenil)!;

    test('por el rival que ya traía el calendario', () {
      expect(
        detectOurSideIsHome(
          acta,
          opponent: 'C.D. Newman',
          matchIsHome: false, // el calendario se contradice: manda el rival
        ),
        isTrue,
      );
      expect(
        detectOurSideIsHome(
          acta,
          opponent: "C.D. Nuevo Boadilla 'H'",
          matchIsHome: true,
        ),
        isFalse,
      );
    });

    test('sin rival reconocible, por el club y por local/visitante', () {
      expect(
        detectOurSideIsHome(
          acta,
          opponent: 'Otro',
          matchIsHome: false,
          club: 'Nuevo Boadilla',
        ),
        isTrue,
      );
      expect(
        detectOurSideIsHome(acta, opponent: 'Otro', matchIsHome: false),
        isFalse,
      );
    });
  });

  group('acta en texto (página copiada o foto)', () {
    test('lee la página copiada', () {
      final a = parseActaText(juvenilText)!;
      expect(a.competition, 'PRIMERA JUVENIL');
      expect(a.round, 12);
      expect(a.date, DateTime(2026, 11, 29));
      expect(a.home.team, "C.D. NUEVO BOADILLA 'H'");
      expect(a.away.team, 'C.D. NEWMAN');
      expect((a.home.score, a.away.score), (3, 9));
      expect(a.home.players, hasLength(14));
      expect(a.away.players, hasLength(17));
      expect(a.home.players.where((p) => p.starter), hasLength(11));
      expect(
        a.home.players.firstWhere((p) => p.number == 25).name,
        'MONREAL ROBERTO, PABLO',
      );
      expect(
        a.away.players.firstWhere((p) => p.number == 31).name,
        'CATALA FERNANDEZ DEL POZO, FRANCISCO',
      );
      expect(a.home.subs, hasLength(3));
      expect(a.away.subs, hasLength(6));
      expect(a.home.goals.map((g) => g.minute), [31, 85, 88]);
      expect(a.away.goals, hasLength(9));
      expect(a.cardsApproximate, isTrue);
      // El minuto que no es un gol es una tarjeta (aquí, la del 78').
      expect(a.home.cards, isEmpty);
      expect(a.away.cards.map((c) => c.minute), [78]);
    });

    test('da los mismos minutos que la página', () {
      final fromText = buildActaPlan(
        acta: parseActaText(juvenilText)!,
        ourIsHome: true,
        teamId: 1,
        roster: const [],
        rules: juvenilRules,
      );
      final fromPage = buildActaPlan(
        acta: parseFederationActa(juvenil)!,
        ourIsHome: true,
        teamId: 1,
        roster: const [],
        rules: juvenilRules,
      );
      expect(
        {for (final p in fromText.players) p.number: p.minutes},
        {for (final p in fromPage.players) p.number: p.minutes},
      );
      expect(fromText.events.length, fromPage.events.length);
      expect(fromText.unmatchedEvents, 0);
    });

    test('aguanta líneas que el OCR junta en una', () {
      final joined = juvenilText
          .replaceAll(
            "\nGONZALEZ FERRERO, NICOLAS\n\n (31')",
            "\nGONZALEZ FERRERO, NICOLAS (31')",
          )
          .replaceAll(
            '\n25\nMONREAL ROBERTO, PABLO',
            '\n25 MONREAL ROBERTO, PABLO',
          );
      final a = parseActaText(joined)!;
      expect(
        a.home.players.firstWhere((p) => p.number == 25).name,
        'MONREAL ROBERTO, PABLO',
      );
      expect(a.home.goals.map((g) => g.minute), [31, 85, 88]);
    });

    test('un texto cualquiera no es un acta', () {
      expect(parseActaText('hola\nmundo'), isNull);
      expect(readActa('JORNADA 1 (24-10-2026)\nA\n-\nB'), isNull);
    });

    test('readActa lee la página y el texto', () {
      expect(readActa(juvenil)!.cardsApproximate, isFalse);
      expect(readActa(juvenilText)!.cardsApproximate, isTrue);
    });
  });
}
