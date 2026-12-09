import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Temas modernos: superficies suaves con bordes finos, esquinas redondeadas,
/// verde de marca como acento y botones grandes pensados para la banda.
class AppTheme {
  static const pitch = Color(0xFF5C957A); // salvia (franjas del césped)
  static const pitchDark = Color(0xFF487D64);
  static const gold = Color(0xFFC9974F);
  static const slate = Color(0xFF3A5A80);

  static ThemeData _base(ColorScheme scheme, {required Color card}) {
    final dark = scheme.brightness == Brightness.dark;
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
    );
    final border = BorderSide(
      color: dark ? AppColors.lineDark : AppColors.line,
    );
    final base = Typography.material2021().black.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Segoe UI', 'Roboto'],
    );
    final textTheme = base.copyWith(
      headlineMedium: base.headlineMedium!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      headlineSmall: base.headlineSmall!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: base.titleLarge!.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium!.copyWith(fontWeight: FontWeight.w700),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Segoe UI', 'Roboto'],
      colorScheme: scheme,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: dark ? AppColors.darkBackground : scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x1A0E1A2B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.radius),
          side: border,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dark ? AppColors.lineDark : AppColors.line,
        space: 1,
        thickness: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: rounded,
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: rounded,
          side: border.copyWith(width: 1.4),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: rounded,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: rounded),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
          borderSide: border,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
          borderSide: border,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
          borderSide: BorderSide(
            color: dark ? AppColors.green : AppColors.greenStrong,
            width: 2,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: border,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: const StadiumBorder(),
          side: border,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: dark
            ? AppColors.green.withAlpha(46)
            : AppColors.greenStrong.withAlpha(30),
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected)
                ? (dark ? AppColors.green : AppColors.greenStrong)
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: s.contains(WidgetState.selected)
                ? (dark ? AppColors.green : AppColors.greenStrong)
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.radiusSmall),
          side: border,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: rounded,
      ),
      listTileTheme: ListTileThemeData(shape: rounded),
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
      surface: AppColors.mist,
      outlineVariant: AppColors.line,
    ),
    card: Colors.white,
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
      surface: AppColors.darkBackground,
      outlineVariant: AppColors.lineDark,
    ),
    card: AppColors.darkCard,
  );
}
