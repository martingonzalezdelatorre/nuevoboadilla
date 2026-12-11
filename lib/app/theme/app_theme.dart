import 'package:flutter/material.dart';

import '../design/bq_theme.dart';

/// Temas de la app: todo sale del sistema de diseño (`lib/app/design`).
class AppTheme {
  /// Franjas del césped en el campo (ver `pitch_view.dart`).
  static const pitch = Color(0xFF2A7A55);
  static const pitchDark = Color(0xFF226B49);

  static final light = BqTheme.light;
  static final dark = BqTheme.dark;
}
