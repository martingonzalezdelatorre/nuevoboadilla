import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sistema de diseño de Banquillo: todos los valores visuales salen de aquí.
///
/// Los colores y estilos de texto dependen del brillo, así que viven en la
/// [ThemeExtension] [BqTokens] (`context.bq`). Espaciado, radios y zonas
/// táctiles no cambian entre temas y son constantes.
abstract final class BqSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class BqRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Zonas táctiles pensadas para usar la app con una sola mano en la banda.
abstract final class BqTouch {
  /// Mínimo para cualquier control.
  static const double min = 48;

  /// Acciones frecuentes (gol, tarjeta, cambio).
  static const double comfy = 56;

  /// Acciones principales de la parte inferior.
  static const double primary = 64;
}

abstract final class BqMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Curve curve = Curves.easeOutCubic;
}

/// Tipos de respuesta háptica, para que ninguna pantalla llame a
/// [HapticFeedback] directamente.
abstract final class BqHaptics {
  static void tap() => HapticFeedback.selectionClick();
  static void action() => HapticFeedback.mediumImpact();
  static void important() => HapticFeedback.heavyImpact();
}

@immutable
class BqTokens extends ThemeExtension<BqTokens> {
  const BqTokens({
    required this.brightness,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.onBrandSoft,
    required this.accent,
    required this.onAccent,
    required this.inkAccent,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.outline,
    required this.text,
    required this.textMuted,
    required this.pitch,
    required this.pitchLine,
    required this.ink,
    required this.onInk,
    required this.onInkMuted,
    required this.yellowCard,
    required this.redCard,
    required this.goal,
    required this.substitution,
    required this.injured,
    required this.danger,
    required this.score,
    required this.timer,
    required this.number,
    required this.label,
  });

  final Brightness brightness;

  // Marca.
  final Color brand; // índigo
  final Color onBrand;
  final Color brandSoft; // fondo suave de marca (chips, seleccionado)
  final Color onBrandSoft;
  final Color accent; // la acción clave de cada pantalla
  final Color onAccent;
  final Color inkAccent; // resalte sobre paneles oscuros (reloj, equipo propio)

  // Neutros fríos.
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color outline;
  final Color text;
  final Color textMuted;

  // Campo.
  final Color pitch;
  final Color pitchLine;

  // Panel oscuro fijo (marcador): igual en claro y oscuro, como en TV.
  final Color ink;
  final Color onInk;
  final Color onInkMuted;

  // Semánticos. Cada uno va siempre con su icono ([BqEvent]).
  final Color yellowCard;
  final Color redCard;
  final Color goal;
  final Color substitution;
  final Color injured;
  final Color danger;

  // Tipografía.
  final TextStyle score;
  final TextStyle timer;
  final TextStyle number;
  final TextStyle label;

  bool get isDark => brightness == Brightness.dark;

  static const _fontFamily = 'Inter';
  static const _fallback = ['Segoe UI', 'Roboto'];
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle _style(
    Color color,
    double size,
    FontWeight weight, {
    double letterSpacing = 0,
    bool tabular = false,
  }) => TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fallback,
    color: color,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    height: 1.1,
    fontFeatures: tabular ? _tabular : null,
  );

  /// Claro: contraste alto (texto sobre fondo > 15:1, marca con blanco > 9:1)
  /// para leerse a pleno sol.
  factory BqTokens.light() {
    const text = Color(0xFF111827);
    return BqTokens(
      brightness: Brightness.light,
      brand: const Color(0xFF2A3592),
      onBrand: Colors.white,
      brandSoft: const Color(0xFFE8EBFA),
      onBrandSoft: const Color(0xFF1C2468),
      accent: const Color(0xFF2A3592),
      onAccent: Colors.white,
      inkAccent: const Color(0xFFC7CEFF),
      background: const Color(0xFFF6F7FB),
      surface: Colors.white,
      surfaceRaised: const Color(0xFFEEF0F8),
      outline: const Color(0xFFE1E5EF),
      text: text,
      textMuted: const Color(0xFF4B5675),
      pitch: const Color(0xFF1D6B47),
      pitchLine: const Color(0xCCFFFFFF),
      ink: const Color(0xFF1B2470),
      onInk: Colors.white,
      onInkMuted: const Color(0xFFB7C0EA),
      yellowCard: const Color(0xFFF2B800),
      redCard: const Color(0xFFD42A1C),
      goal: const Color(0xFF157347),
      substitution: const Color(0xFF1B5FD1),
      injured: const Color(0xFFC2410C),
      danger: const Color(0xFFB42318),
      score: _style(
        text,
        52,
        FontWeight.w700,
        letterSpacing: -1.5,
        tabular: true,
      ),
      timer: _style(
        text,
        34,
        FontWeight.w700,
        letterSpacing: -0.5,
        tabular: true,
      ),
      number: _style(text, 18, FontWeight.w700, tabular: true),
      label: _style(
        const Color(0xFF4B5675),
        11,
        FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }

  factory BqTokens.dark() {
    const text = Color(0xFFF2F6F9);
    return BqTokens(
      brightness: Brightness.dark,
      brand: const Color(0xFF8C9BFF),
      onBrand: const Color(0xFF0B1033),
      brandSoft: const Color(0xFF1B2250),
      onBrandSoft: const Color(0xFFD6DBFF),
      accent: const Color(0xFF8C9BFF),
      onAccent: const Color(0xFF0B1033),
      inkAccent: const Color(0xFFB4BEFF),
      background: const Color(0xFF0B0E1A),
      surface: const Color(0xFF121626),
      surfaceRaised: const Color(0xFF1B2034),
      outline: const Color(0xFF2A3050),
      text: text,
      textMuted: const Color(0xFFA6B4C1),
      pitch: const Color(0xFF14653F),
      pitchLine: const Color(0x99FFFFFF),
      ink: const Color(0xFF070A18),
      onInk: Colors.white,
      onInkMuted: const Color(0xFFA6B4C1),
      yellowCard: const Color(0xFFFFD21F),
      redCard: const Color(0xFFFF5A4D),
      goal: const Color(0xFF5BDB9E),
      substitution: const Color(0xFF6FA2FF),
      injured: const Color(0xFFFF9A5C),
      danger: const Color(0xFFFF6B5E),
      score: _style(
        text,
        52,
        FontWeight.w700,
        letterSpacing: -1.5,
        tabular: true,
      ),
      timer: _style(
        text,
        34,
        FontWeight.w700,
        letterSpacing: -0.5,
        tabular: true,
      ),
      number: _style(text, 18, FontWeight.w700, tabular: true),
      label: _style(
        const Color(0xFFA6B4C1),
        11,
        FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }

  @override
  BqTokens copyWith({Brightness? brightness}) => brightness == Brightness.dark
      ? BqTokens.dark()
      : brightness == Brightness.light
      ? BqTokens.light()
      : this;

  @override
  BqTokens lerp(ThemeExtension<BqTokens>? other, double t) {
    if (other is! BqTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    TextStyle s(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return BqTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      brand: c(brand, other.brand),
      onBrand: c(onBrand, other.onBrand),
      brandSoft: c(brandSoft, other.brandSoft),
      onBrandSoft: c(onBrandSoft, other.onBrandSoft),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      inkAccent: c(inkAccent, other.inkAccent),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      outline: c(outline, other.outline),
      text: c(text, other.text),
      textMuted: c(textMuted, other.textMuted),
      pitch: c(pitch, other.pitch),
      pitchLine: c(pitchLine, other.pitchLine),
      ink: c(ink, other.ink),
      onInk: c(onInk, other.onInk),
      onInkMuted: c(onInkMuted, other.onInkMuted),
      yellowCard: c(yellowCard, other.yellowCard),
      redCard: c(redCard, other.redCard),
      goal: c(goal, other.goal),
      substitution: c(substitution, other.substitution),
      injured: c(injured, other.injured),
      danger: c(danger, other.danger),
      score: s(score, other.score),
      timer: s(timer, other.timer),
      number: s(number, other.number),
      label: s(label, other.label),
    );
  }
}

extension BqContext on BuildContext {
  BqTokens get bq => Theme.of(this).extension<BqTokens>()!;
}
