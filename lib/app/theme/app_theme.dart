import 'package:flutter/material.dart';

/// Temas pensados para la banda: alto contraste y botones grandes.
class AppTheme {
  static ThemeData _base(ColorScheme scheme) => ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 56),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 56),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      );

  static final light = _base(ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B6E4F),
    brightness: Brightness.light,
  ));

  static final dark = _base(ColorScheme.fromSeed(
    seedColor: const Color(0xFF2ECC71),
    brightness: Brightness.dark,
  ).copyWith(surface: const Color(0xFF0B0F0D)));
}
