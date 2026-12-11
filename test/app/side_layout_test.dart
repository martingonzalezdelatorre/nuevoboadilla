import 'package:banquillo/app/design/bq_theme.dart';
import 'package:banquillo/app/design/bq_tokens.dart';
import 'package:banquillo/app/widgets/side_layout.dart';
import 'package:banquillo/app/widgets/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app({
    bool topBar = true,
    ValueChanged<int>? onSelected,
    ThemeData? theme,
    VoidCallback? onSettings,
  }) => MaterialApp(
    theme: theme ?? BqTheme.light,
    home: SideLayout(
      selectedIndex: 1,
      onSelected: onSelected ?? (_) {},
      accountLabel: 'Juan Díaz',
      accountRole: 'Entrenador',
      menuSubtitle: 'Entrenador',
      onAccount: onSettings,
      showTopBar: topBar,
      entity: const BarPill(child: EntityLabel(name: 'CD Prueba')),
      destinations: const [
        SideDestination(
          label: 'Inicio',
          icon: Icons.home_outlined,
          selected: Icons.home,
        ),
        SideDestination(
          section: 'Competición',
          label: 'Equipos',
          icon: Icons.groups_outlined,
          selected: Icons.groups,
        ),
        SideDestination(
          label: 'Partidos',
          icon: Icons.calendar_month_outlined,
          selected: Icons.calendar_month,
        ),
        SideDestination(
          pinned: true,
          label: 'Ajustes',
          icon: Icons.settings_outlined,
          selected: Icons.settings,
        ),
      ],
      child: const Text('contenido'),
    ),
  );

  void wide(WidgetTester t, [Size size = const Size(1400, 900)]) {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('el botón del menú lo pliega y lo despliega', (t) async {
    wide(t);
    await t.pumpWidget(app());

    // Con pantalla ancha arranca desplegado, como tarjeta con margen.
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.extendedWidth);
    expect(t.getTopLeft(find.byType(SideMenu)), const Offset(12, 12));
    expect(find.text('JD'), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);

    await t.tap(find.byTooltip('Plegar el menú'));
    await t.pump();
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.compactWidth);
    // Plegado solo quedan los iconos, con su rótulo emergente.
    expect(
      find.descendant(of: find.byType(SideMenu), matching: find.text('Equipos')),
      findsNothing,
    );
    expect(find.byTooltip('Equipos'), findsOneWidget);

    await t.tap(find.byTooltip('Desplegar el menú'));
    await t.pump();
    expect(t.getSize(find.byType(SideMenu)).width, SideMenu.extendedWidth);
    expect(t.takeException(), isNull);
  });

  testWidgets('el menú muestra secciones, entradas y Ajustes al pie', (t) async {
    wide(t);
    await t.pumpWidget(app());
    expect(find.text('Competición'), findsOneWidget);
    expect(find.text('Entrenador'), findsOneWidget); // bajo el nombre
    for (final l in ['Inicio', 'Equipos', 'Partidos', 'Ajustes']) {
      expect(find.text(l), findsOneWidget);
    }
    // Ajustes (fija) queda por debajo de las demás.
    expect(
      t.getTopLeft(find.text('Ajustes')).dy,
      greaterThan(t.getTopLeft(find.text('Partidos')).dy),
    );
  });

  testWidgets('la entrada seleccionada es una píldora de marca', (t) async {
    wide(t);
    await t.pumpWidget(app());
    final tokens = BqTokens.light();
    final pill = t.widget<Material>(
      find
          .ancestor(of: find.text('Equipos'), matching: find.byType(Material))
          .first,
    );
    expect(pill.color, tokens.brandSoft);
    final other = t.widget<Material>(
      find
          .ancestor(of: find.text('Partidos'), matching: find.byType(Material))
          .first,
    );
    expect(other.color, Colors.transparent);
  });

  testWidgets('elegir una entrada avisa con su posición', (t) async {
    wide(t);
    final picked = <int>[];
    await t.pumpWidget(app(onSelected: picked.add));
    await t.tap(find.text('Partidos'));
    expect(picked, [2]);
  });

  testWidgets('Ctrl+K abre la paleta, filtra y navega', (t) async {
    wide(t);
    final picked = <int>[];
    await t.pumpWidget(app(onSelected: picked.add));

    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyK);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await t.enterText(find.byType(TextField), 'ajus');
    await t.pump();
    await t.tap(find.descendant(
      of: find.byType(Dialog),
      matching: find.text('Ajustes'),
    ));
    await t.pumpAndSettle();
    expect(picked, [3]);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('el buscador de la barra abre la paleta; Intro elige', (t) async {
    wide(t);
    final picked = <int>[];
    await t.pumpWidget(app(onSelected: picked.add));
    await t.tap(find.text('Buscar pantallas y acciones…'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'parti');
    await t.pump();
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(picked, [2]);
  });

  testWidgets('el menú de la cuenta lleva a Ajustes', (t) async {
    wide(t);
    var settings = 0;
    await t.pumpWidget(app(onSettings: () => settings++));
    await t.tap(find.text('Juan Díaz'));
    await t.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsNothing); // no se ha dado onSignOut
    await t.tap(find.text('Ajustes').last);
    await t.pumpAndSettle();
    expect(settings, 1);
  });

  testWidgets('sin barra superior no hay botón de menú', (t) async {
    wide(t);
    await t.pumpWidget(app(topBar: false));
    expect(find.byTooltip('Plegar el menú'), findsNothing);
  });

  for (final size in const [
    Size(768, 1024),
    Size(1024, 768),
    Size(1440, 900),
    Size(700, 600),
  ]) {
    for (final theme in [BqTheme.light, BqTheme.dark]) {
      testWidgets('sin overflow en ${size.width.toInt()} (${theme.brightness})', (
        t,
      ) async {
        wide(t, size);
        await t.pumpWidget(app(theme: theme));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
