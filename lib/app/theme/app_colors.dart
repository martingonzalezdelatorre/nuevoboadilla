import 'package:flutter/material.dart';

/// Colores y medidas de la identidad de Banquillo, comunes a la app y al panel.
abstract final class AppColors {
  static const night = Color(0xFF101C2B);

  /// Un tono más claro que [night], para degradados y elementos sobre él.
  static const nightSoft = Color(0xFF182A40);

  /// Fondo claro de los paneles.
  static const mist = Color(0xFFF4F7FA);

  /// Verde de marca: acentos, enlaces e iconos.
  static const green = Color(0xFF35BD75);

  /// Verde de los botones: con texto blanco se lee también al sol.
  static const greenStrong = Color(0xFF1B7F4B);

  // Acentos para distinguir de un vistazo cada área (iconos y datos).
  static const blue = Color(0xFF3B82F6);
  static const amber = Color(0xFFF59E0B);
  static const violet = Color(0xFF8B5CF6);
  static const rose = Color(0xFFE5484D);
  static const teal = Color(0xFF14B8A6);

  /// Borde fino de tarjetas.
  static const line = Color(0xFFE3E9F0);
  static const lineDark = Color(0xFF263140);

  /// Fondo de las superficies en modo oscuro.
  static const darkBackground = Color(0xFF0C1118);
  static const darkCard = Color(0xFF151C26);

  /// Degradado de las tarjetas destacadas (portada).
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF101C2B), Color(0xFF14543A), Color(0xFF1B7F4B)],
    stops: [0, 0.62, 1],
  );
}

/// Medidas comunes: así todas las pantallas respiran igual.
abstract final class AppSpace {
  static const double radius = 20;
  static const double radiusSmall = 14;
  static const double gap = 16;

  /// Ancho máximo del contenido en pantallas grandes.
  static const double content = 1180;
}

extension AppThemeX on ThemeData {
  bool get isDark => brightness == Brightness.dark;

  /// Fondo de página.
  Color get pageColor => isDark ? AppColors.darkBackground : AppColors.mist;

  /// Verde legible sobre el fondo del tema (el fuerte en claro, el vivo en oscuro).
  Color get accent => isDark ? AppColors.green : AppColors.greenStrong;
}
