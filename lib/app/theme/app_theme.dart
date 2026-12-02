import 'package:flutter/material.dart';

/// Temas sobrios: azul pizarra, salvia suave y acento arena, con
/// superficies cálidas y botones grandes.
class AppTheme {
  static const pitch = Color(0xFF5C957A); // salvia (franjas del césped)
  static const pitchDark = Color(0xFF487D64);
  static const gold = Color(0xFFC9974F);
  static const slate = Color(0xFF3A5A80);

  static ThemeData _base(ColorScheme scheme, Color card) {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: rounded,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: rounded,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static final light = _base(
    ColorScheme.fromSeed(seedColor: slate).copyWith(
      primary: slate,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDCE6F2),
      onPrimaryContainer: const Color(0xFF14263B),
      secondary: const Color(0xFF487D64),
      secondaryContainer: const Color(0xFFDDEBE3),
      tertiary: const Color(0xFFA9742F),
      tertiaryContainer: const Color(0xFFF5E8D3),
      onTertiaryContainer: const Color(0xFF3B2610),
      surface: const Color(0xFFF5F5F2),
      outlineVariant: const Color(0xFFDAD9D3),
    ),
    Colors.white,
  );

  static final dark = _base(
    ColorScheme.fromSeed(
      seedColor: slate,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF9DB9DD),
      onPrimary: const Color(0xFF10233A),
      primaryContainer: const Color(0xFF2B4666),
      onPrimaryContainer: const Color(0xFFDCE6F2),
      secondary: const Color(0xFF8FC0A8),
      tertiary: const Color(0xFFDDB373),
      tertiaryContainer: const Color(0xFF4A3A1E),
      onTertiaryContainer: const Color(0xFFF5E8D3),
      surface: const Color(0xFF11151A),
      outlineVariant: const Color(0xFF2C343D),
    ),
    const Color(0xFF1A2027),
  );
}
