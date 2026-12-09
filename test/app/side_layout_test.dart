import 'package:banquillo/app/widgets/side_layout.dart';
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app({bool topBar = true, ValueChanged<int>? onSelected}) =>
      MaterialApp(
        home: SideLayout(
          selectedIndex: 0,
          onSelected: onSelected ?? (_) {},
          accountLabel: 'Juan Díaz',
          showTopBar: topBar,
          footer: (extended) =>
              SideMenuFooter(title: 'CD Prueba', extended: extended),
          destinations: const [
            SideDestination(
              label: 'Inicio',
              icon: Icons.home_outlined,
              selected: Icons.home,
            ),
            SideDestination(
              label: 'Equipos',
              icon: Icons.groups_outlined,
              selected: Icons.groups,
            ),
          ],
          child: const Text('contenido'),
        ),
      );

  testWidgets('el botón del menú lo pliega y lo despliega', (t) async {
    t.view.physicalSize = const Size(1400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app());

    // Con pantalla ancha arranca desplegado y con el avatar de la cuenta.
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.extendedWidth);
    expect(find.text('JD'), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);

    await t.tap(find.byTooltip('Plegar el menú'));
    await t.pump();
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.compactWidth);
    // Plegado conserva los rótulos bajo los iconos.
    expect(find.text('Equipos'), findsOneWidget);

    await t.tap(find.byTooltip('Desplegar el menú'));
    await t.pump();
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.extendedWidth);
    expect(t.takeException(), isNull);
  });

  testWidgets('elegir una entrada avisa con su posición', (t) async {
    t.view.physicalSize = const Size(1400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final picked = <int>[];
    await t.pumpWidget(app(onSelected: picked.add));
    await t.tap(find.text('Equipos'));
    expect(picked, [1]);
  });

  testWidgets('sin barra superior no hay botón de menú', (t) async {
    t.view.physicalSize = const Size(1400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(topBar: false));
    expect(find.byTooltip('Plegar el menú'), findsNothing);
  });
}
