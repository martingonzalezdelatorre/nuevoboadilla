import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:banquillo/app/design/bq_gallery.dart';
import 'package:banquillo/app/design/bq_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Genera capturas de la galería si se define SHOT_DIR. Sin ella, solo
/// comprueba que la galería se construye sin errores.
void main() {
  final dir = Platform.environment['SHOT_DIR'];

  Future<void> loadFonts() async {
    final l = FontLoader('Inter');
    for (final f in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
      final data = File('assets/fonts/Inter-$f.ttf').readAsBytesSync();
      l.addFont(Future.value(ByteData.sublistView(data)));
    }
    await l.load();
    final icons = FontLoader('MaterialIcons');
    final path = Platform.environment['FLUTTER_ROOT'];
    if (path != null) {
      final f = File(
        '$path/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      );
      if (f.existsSync()) {
        icons.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        await icons.load();
      }
    }
  }

  Future<void> shot(
    WidgetTester tester,
    String name,
    Size size,
    ThemeData theme,
  ) async {
    final key = GlobalKey();
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = size * 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const BqGallery(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (dir == null) return;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('galería', (tester) async {
    if (dir != null) await loadFonts();
    await shot(tester, 'bq_movil_claro', const Size(360, 940), BqTheme.light);
    await shot(tester, 'bq_movil_oscuro', const Size(360, 940), BqTheme.dark);
    await shot(tester, 'bq_tablet_claro', const Size(1024, 700), BqTheme.light);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
  });
}
