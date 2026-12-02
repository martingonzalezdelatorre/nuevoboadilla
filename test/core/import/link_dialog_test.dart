import 'package:banquillo/core/import/import_source_bar.dart';
import 'package:banquillo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, ValueChanged<String> onText) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ImportSourceBar(allowLink: true, onText: onText),
        ),
      ),
    );
    await tester.tap(find.text('Enlace'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  testWidgets('cancelar el diálogo del enlace no lanza errores', (
    tester,
  ) async {
    await open(tester, (_) {});
    await tester.enterText(find.byType(TextField), 'https://ejemplo.es');
    await tester.tap(find.text('Cancelar'));
    // Atraviesa la animación de cierre: ahí fallaba el campo ya liberado.
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cerrar tocando fuera tampoco falla', (tester) async {
    await open(tester, (_) {});
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
