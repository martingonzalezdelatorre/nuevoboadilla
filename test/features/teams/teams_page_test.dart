import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:banquillo/app/design/bq_theme.dart';
import 'package:banquillo/features/teams/presentation/teams_visuals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<TeamItem> _many() => [
  for (var i = 0; i < 5; i++)
    TeamItem(
      name: 'Alevín ${String.fromCharCode(65 + i)}',
      category: 'Alevín',
      football: 7,
    ),
  for (var i = 0; i < 3; i++)
    TeamItem(
      name: 'Juvenil ${String.fromCharCode(65 + i)}',
      category: 'Juvenil',
      division: 'Preferente',
      football: 11,
      record: const TeamRecord(wins: 3, draws: 1, losses: 2),
    ),
  const TeamItem(name: 'Cadete A', category: 'Cadete', football: 11),
];

Widget _host(Widget child, {Size? size}) =>
    MaterialApp(home: Scaffold(body: child));

extension on WidgetTester {
  Future<void> setSize(double w, double h) async {
    view.devicePixelRatio = 1;
    view.physicalSize = Size(w, h);
    addTearDown(view.reset);
  }
}

void main() {
  testWidgets('filtra por tipo de fútbol', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TeamsLayout(
            emptyMessage: 'vacío',
            teams: [
              TeamItem(
                name: 'Juvenil A',
                category: 'Juvenil',
                football: 11,
                detail: 'Plantilla (2)',
              ),
              TeamItem(
                name: 'Alevín B',
                category: 'Alevín',
                football: 7,
                detail: 'Plantilla (0)',
              ),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.widgetWithText(ChoiceChip, 'Fútbol 7'));
    await t.pump();
    expect(find.text('Alevín B'), findsOneWidget);
    expect(find.text('Juvenil A'), findsNothing);

    await t.tap(find.widgetWithText(ChoiceChip, 'Todos'));
    await t.pump();
    expect(find.text('Juvenil A'), findsOneWidget);
  });

  testWidgets('sin equipos muestra el aviso y ningún filtro', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TeamsLayout(emptyMessage: 'vacío', teams: []),
        ),
      ),
    );
    expect(find.text('vacío'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('filtra por categoría con chips y se puede quitar', (t) async {
    await t.pumpWidget(
      _host(
        TeamsLayout(
          emptyMessage: 'vacío',
          categoryOrder: const ['Alevín', 'Cadete', 'Juvenil'],
          teams: _many(),
        ),
      ),
    );
    expect(find.widgetWithText(ChoiceChip, 'Alevín'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Juvenil'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, 'Juvenil'));
    await t.pump();
    expect(find.text('Juvenil B'), findsOneWidget);
    expect(find.text('Alevín A'), findsNothing);
    // Con una categoría elegida la lista ya no se agrupa.
    expect(find.text('JUVENIL'), findsNothing);
    // Pulsar de nuevo la categoría quita el filtro.
    await t.tap(find.widgetWithText(ChoiceChip, 'Juvenil'));
    await t.pump();
    expect(find.text('Alevín A'), findsOneWidget);
  });

  testWidgets('con muchos equipos agrupa por categoría en su orden', (t) async {
    await t.setSize(800, 2400);
    await t.pumpWidget(
      _host(
        TeamsLayout(
          emptyMessage: 'vacío',
          categoryOrder: const ['Alevín', 'Cadete', 'Juvenil'],
          teams: _many(),
        ),
      ),
    );
    final alevin = t.getTopLeft(find.text('ALEVÍN')).dy;
    final cadete = t.getTopLeft(find.text('CADETE')).dy;
    final juvenil = t.getTopLeft(find.text('JUVENIL')).dy;
    expect(alevin, lessThan(cadete));
    expect(cadete, lessThan(juvenil));
    // El contador de cada grupo.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('con pocos equipos no hay títulos de grupo', (t) async {
    await t.pumpWidget(
      _host(
        TeamsLayout(emptyMessage: 'vacío', teams: _many().take(4).toList()),
      ),
    );
    expect(find.text('ALEVÍN'), findsNothing);
  });

  testWidgets('busca por nombre, categoría o división', (t) async {
    await t.pumpWidget(
      _host(TeamsLayout(emptyMessage: 'vacío', teams: _many())),
    );
    await t.enterText(find.byType(TextField), 'preferente');
    await t.pump();
    expect(find.text('Juvenil A'), findsOneWidget);
    expect(find.text('Alevín A'), findsNothing);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    expect(
      find.text('Ningún equipo coincide con los filtros.'),
      findsOneWidget,
    );
  });

  testWidgets('la fila muestra chapa, etiquetas y balance G-E-P', (t) async {
    await t.pumpWidget(
      _host(
        TeamsLayout(
          emptyMessage: 'vacío',
          teams: [
            TeamItem(
              name: 'Juvenil A',
              category: 'Juvenil',
              division: 'Preferente',
              football: 11,
              detail: '18 jugadores',
              record: const TeamRecord(wins: 3, draws: 1, losses: 2),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    expect(find.text('JA'), findsOneWidget); // chapa con las iniciales
    expect(find.text('JUVENIL · PREFERENTE · FÚTBOL 11'), findsOneWidget);
    expect(find.text('18 jugadores'), findsOneWidget);
    expect(find.text('3-1-2'), findsOneWidget);
    expect(find.text('1 equipo · 1 categoría'), findsOneWidget);
  });

  test('iniciales de la chapa', () {
    expect(TeamBadge.initials('Infantil A'), 'IA');
    expect(TeamBadge.initials('Juvenil'), 'JU');
    expect(TeamBadge.initials("AFICIONADO C.D. NUEVO BOADILLA 'A'"), 'AA');
    expect(TeamBadge.initials('Real Madrid'), 'RM');
  });

  test('balance de un equipo a partir de los marcadores', () {
    final r = TeamRecord.fromScores([(2, 0), (1, 1), (0, 3), (4, 1)])!;
    expect((r.wins, r.draws, r.losses), (2, 1, 1));
    expect((r.goalsFor, r.goalsAgainst, r.played), (7, 5, 4));
    expect(TeamRecord.fromScores(const []), isNull);
  });

  for (final w in [360.0, 768.0, 1024.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets('sin desbordes a $w px (${dark ? 'oscuro' : 'claro'})', (
        t,
      ) async {
        await t.setSize(w, 900);
        await t.pumpWidget(
          MaterialApp(
            theme: dark ? BqTheme.dark : BqTheme.light,
            home: Scaffold(
              body: TeamsLayout(
                emptyMessage: 'vacío',
                categoryOrder: const ['Alevín', 'Cadete', 'Juvenil'],
                teams: [
                  for (final x in _many())
                    TeamItem(
                      name: '${x.name} con un nombre larguísimo del club',
                      category: x.category,
                      division: x.division,
                      football: x.football,
                      record: x.record,
                      detail: 'Entrenadores: Luis Gil, Ana María Pérez',
                      menu: IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.more_vert),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull);
      });
    }
  }
}
