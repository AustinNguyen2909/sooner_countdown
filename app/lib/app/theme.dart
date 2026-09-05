import 'package:flutter/material.dart';

/// The visual language is deliberately low-chrome and high-saturation: the
/// event's own colour fills the row and the detail screen, and everything else
/// gets out of the way. Legibility at a glance is the core product value
/// (business-analysis.md §2.3).
final class SoonerTheme {
  const SoonerTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2F6FED),
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
      ),
    );
  }

  /// Text colour that stays legible on an arbitrary user-chosen event colour.
  static Color onEventColour(int argb) {
    final colour = Color(argb);
    return ThemeData.estimateBrightnessForColor(colour) == Brightness.dark
        ? Colors.white
        : Colors.black87;
  }
}
