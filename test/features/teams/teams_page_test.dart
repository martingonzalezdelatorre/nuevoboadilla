import 'package:banquillo/features/teams/presentation/teams_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
