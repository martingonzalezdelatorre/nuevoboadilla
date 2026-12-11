import 'package:banquillo/app/design/bq_theme.dart';
import 'package:banquillo/features/match_setup/presentation/matches_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  MatchItem match(String rival, DateTime date, MatchState state) => MatchItem(
    date: date,
    team: 'Juvenil A',
    opponent: rival,
    isHome: true,
    state: state,
    competition: 'Liga Regional · Jornada 12',
    score: state == MatchState.scheduled ? null : '2 - 1',
  );

  for (final size in const [Size(360, 740), Size(1200, 800)]) {
    testWidgets('calendario, resultados y directo en $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: BqTheme.light,
          home: Scaffold(
            body: MatchesLayout(
              emptyMessage: 'vacío',
              today: DateTime(2026, 12, 5),
              matches: [
                match(
                  'Pasado',
                  DateTime(2026, 11, 29, 10),
                  MatchState.finished,
                ),
                match(
                  'Próximo',
                  DateTime(2026, 12, 6, 10),
                  MatchState.scheduled,
                ),
                match('Jugando', DateTime(2026, 12, 13, 12), MatchState.live),
              ],
            ),
          ),
        ),
      );
      // Se abre en el próximo día con partidos.
      expect(find.text('Próximo'), findsOneWidget);
      expect(find.text('Pasado'), findsNothing);

      await t.tap(find.byTooltip('Día anterior'));
      await t.pump();
      expect(find.text('Pasado'), findsOneWidget);

      await t.tap(find.text('Resultados'));
      await t.pump();
      expect(find.text('Pasado'), findsOneWidget);
      expect(find.text('Próximo'), findsNothing);

      await t.ensureVisible(find.text('En directo (1)'));
      await t.pump();
      await t.tap(find.text('En directo (1)'));
      await t.pump();
      expect(find.text('Jugando'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
