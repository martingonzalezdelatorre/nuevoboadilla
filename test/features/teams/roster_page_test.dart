import 'package:banquillo/app/app.dart';
import 'package:banquillo/features/sync/presentation/providers.dart'
    show loginAvailableProvider;
import 'package:banquillo/app/router.dart';
import 'package:banquillo/app/widgets/page_frame.dart';
import 'package:banquillo/app/widgets/pitch_view.dart';
import 'package:banquillo/core/database/app_database.dart';
import 'package:banquillo/features/club/data/drift_club_repository.dart';
import 'package:banquillo/features/teams/data/drift_team_repository.dart';
import 'package:banquillo/features/teams/domain/position_group.dart';
import 'package:banquillo/features/teams/domain/season.dart';
import 'package:banquillo/features/teams/domain/team.dart' as d;
import 'package:banquillo/features/teams/presentation/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  test('la temporada empieza en julio', () {
    expect(seasonLabel(DateTime(2025, 10, 12)), '2025/26');
    expect(seasonLabel(DateTime(2026, 3, 1)), '2025/26');
    expect(seasonLabel(DateTime(2026, 7, 1)), '2026/27');
    expect(seasonLabel(DateTime(2027, 6, 30)), '2026/27');
  });

  test('las posiciones se agrupan por línea del campo', () {
    PositionGroup g(String? p) => PositionGroup.of(p);
    expect(g('Portero'), PositionGroup.goalkeeper);
    expect(g('Lateral derecho'), PositionGroup.defender);
    expect(g('Defensa central'), PositionGroup.defender);
    expect(g('Mediocentro defensivo'), PositionGroup.midfielder);
    expect(g('Mediapunta'), PositionGroup.midfielder);
    expect(g('Extremo izquierdo'), PositionGroup.forward);
    expect(g('Segundo delantero'), PositionGroup.forward);
    expect(g(null), PositionGroup.none);
  });

  test(
    'el campo reparte a los jugadores por líneas y de izquierda a derecha',
    () {
      final placed = PitchView.layout(const [
        PitchPlayer(number: 1, name: 'A', position: 'Portero'),
        PitchPlayer(number: 3, name: 'B', position: 'Lateral derecho'),
        PitchPlayer(number: 2, name: 'C', position: 'Lateral izquierdo'),
        PitchPlayer(number: 9, name: 'D', position: 'Delantero centro'),
      ]);
      Offset at(String n) => placed.firstWhere((e) => e.$1.name == n).$2;
      // Portero abajo, delantero arriba.
      expect(at('A').dy, greaterThan(at('C').dy));
      expect(at('C').dy, greaterThan(at('D').dy));
      // El lateral izquierdo queda a la izquierda del derecho.
      expect(at('C').dx, lessThan(at('B').dx));
    },
  );

  const sizes = {
    'móvil': Size(360, 800),
    'tablet': Size(834, 1210),
    'escritorio': Size(1366, 900),
  };
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('$name: plantel con cabecera, pestañas y filtros', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> tapText(String text) async {
        final target = find.descendant(
          of: find.byType(PageTabs),
          matching: find.text(text),
        );
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
      }

      Future<void> tapChip(String label) async {
        final chip = find.widgetWithText(ChoiceChip, label);
        await tester.ensureVisible(chip);
        await tester.pump();
        await tester.tap(chip);
      }

      late AppDatabase db;
      late int teamId;
      await tester.runAsync(() async {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        await DriftClubRepository(db).setClubName('CD Prueba');
        final repo = DriftTeamRepository(db);
        teamId = await repo.saveTeam(
          const d.Team(name: 'Infantil A', category: 'Infantil'),
        );
        await repo.addPlayers([
          d.Player(
            teamId: teamId,
            firstName: 'Pablo',
            lastName: 'Portero',
            defaultNumber: 1,
            position: 'Portero',
          ),
          d.Player(
            teamId: teamId,
            firstName: 'Dani',
            lastName: 'Defensa',
            defaultNumber: 4,
            position: 'Defensa central',
          ),
          d.Player(
            teamId: teamId,
            firstName: 'Leo',
            lastName: 'Delantero',
            defaultNumber: 9,
            position: 'Delantero centro',
            active: false,
          ),
        ]);
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            loginAvailableProvider.overrideWithValue(false),
          ],
          child: const BanquilloApp(),
        ),
      );
      appRouter.go('/teams/$teamId');
      await settle();

      // Cabecera: club, equipo, categoría y temporada.
      expect(find.text('CD PRUEBA'), findsOneWidget);
      expect(find.text('Infantil A'), findsWidgets);
      expect(find.text('Infantil'), findsWidgets);
      expect(
        find.text('Temporada ${seasonLabel(DateTime.now())}'),
        findsOneWidget,
      );
      expect(find.text('Cuerpo técnico'), findsOneWidget);
      expect(find.text('Calendario'), findsOneWidget);

      // Los tres jugadores salen en la tabla.
      expect(find.text('Pablo Portero'), findsOneWidget);
      expect(find.text('Dani Defensa'), findsOneWidget);
      expect(find.text('Leo Delantero'), findsOneWidget);

      // Filtrar por línea: solo los defensas.
      await tapChip('Defensas');
      await settle();
      expect(find.text('Dani Defensa'), findsOneWidget);
      expect(find.text('Pablo Portero'), findsNothing);

      // Filtrar por estado: los inactivos.
      await tapChip('Todos');
      await tapChip('Inactivo');
      await settle();
      expect(find.text('Leo Delantero'), findsOneWidget);
      expect(find.text('Dani Defensa'), findsNothing);

      // Cuerpo técnico: aviso de que aún no se guarda.
      await tapText('Cuerpo técnico');
      await settle();
      expect(find.textContaining('cuerpo técnico'), findsOneWidget);

      await tapText('Calendario');
      await settle();
      expect(find.text('Importar calendario'), findsNothing); // solo tooltip
      expect(find.text('Nuevo partido'), findsOneWidget);

      await tapText('Estadísticas');
      await settle();
      expect(tester.takeException(), isNull);

      appRouter.go('/');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }
}
