import 'package:flutter/material.dart';

import 'bq_tokens.dart';

/// ThemeData del nuevo diseño, construido solo a partir de [BqTokens].
abstract final class BqTheme {
  static final light = _build(BqTokens.light());
  static final dark = _build(BqTokens.dark());

  static ThemeData _build(BqTokens t) {
    final scheme = ColorScheme(
      brightness: t.brightness,
      primary: t.brand,
      onPrimary: t.onBrand,
      primaryContainer: t.brandSoft,
      onPrimaryContainer: t.onBrandSoft,
      secondary: t.accent,
      onSecondary: t.onAccent,
      error: t.danger,
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.text,
      onSurfaceVariant: t.textMuted,
      outline: t.outline,
      outlineVariant: t.outline,
      surfaceContainerHighest: t.surfaceRaised,
    );
    final shape = RoundedRectangleBorder(borderRadius: BqRadius.mdAll);
    final base = ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      colorScheme: scheme,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Segoe UI', 'Roboto'],
      scaffoldBackgroundColor: t.background,
      extensions: [t],
    );
    final rounded = RoundedRectangleBorder(borderRadius: BqRadius.mdAll);
    final line = BorderSide(color: t.outline);
    final selectedColor = t.isDark ? t.brand : t.brand;
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: t.text,
        displayColor: t.text,
        fontFamily: 'Inter',
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: t.text,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          color: t.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BqRadius.mdAll, side: line),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: t.surface,
          borderRadius: BqRadius.smAll,
          border: Border.all(color: t.outline),
        ),
        labelColor: t.brand,
        unselectedLabelColor: t.textMuted,
        labelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        splashBorderRadius: BqRadius.smAll,
      ),
      dividerTheme: DividerThemeData(color: t.outline, space: 1, thickness: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.accent,
        foregroundColor: t.onAccent,
        elevation: 0,
        highlightElevation: 0,
        shape: rounded,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(BqTouch.min, BqTouch.comfy),
          shape: shape,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(BqTouch.min, BqTouch.comfy),
          shape: shape,
          side: line,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(BqTouch.min, BqTouch.min),
          shape: shape,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(BqTouch.min, BqTouch.min),
          shape: shape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: BqSpace.lg,
          vertical: BqSpace.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BqRadius.mdAll,
          borderSide: line,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BqRadius.mdAll,
          borderSide: line,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BqRadius.mdAll,
          borderSide: BorderSide(color: t.brand, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BqRadius.smAll),
        side: line,
        backgroundColor: t.surface,
        selectedColor: t.brandSoft,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: t.text,
          fontFamily: 'Inter',
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: shape,
          side: line,
          minimumSize: const Size(BqTouch.min, BqTouch.min),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: t.brandSoft,
        indicatorShape: RoundedRectangleBorder(borderRadius: BqRadius.smAll),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected)
                ? selectedColor
                : t.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
            color: s.contains(WidgetState.selected)
                ? selectedColor
                : t.textMuted,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BqRadius.lgAll),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BqRadius.lg),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BqRadius.mdAll, side: line),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.isDark ? t.surfaceRaised : t.ink,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: t.accent,
        shape: shape,
      ),
      listTileTheme: ListTileThemeData(shape: rounded),
    );
  }
}
