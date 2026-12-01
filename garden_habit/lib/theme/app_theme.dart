import 'package:flutter/material.dart';

/// Colors for new habits. Stored as ARGB ints so they serialize directly.
const List<int> kHabitPalette = [
  0xFF2E7D32, // forest
  0xFF00897B, // teal
  0xFF1E88E5, // sky
  0xFF8E24AA, // lavender
  0xFFE53935, // rose
  0xFFF4511E, // ember
  0xFFFFB300, // amber
  0xFF6D4C41, // bark
];

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF2E7D32);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }
}
