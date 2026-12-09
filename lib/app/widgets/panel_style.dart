import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Aspecto del rediseño (fondo claro y botones verdes) para pantallas que
/// conservan su estructura.
class PanelStyle extends StatelessWidget {
  const PanelStyle({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.light
        ? AppColors.mist
        : theme.scaffoldBackgroundColor;
    final green = FilledButton.styleFrom(
      backgroundColor: AppColors.greenStrong,
      foregroundColor: Colors.white,
    );
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: background,
        appBarTheme: theme.appBarTheme.copyWith(
          backgroundColor: background,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: green.merge(theme.filledButtonTheme.style),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.greenStrong,
          foregroundColor: Colors.white,
        ),
      ),
      child: child,
    );
  }
}
