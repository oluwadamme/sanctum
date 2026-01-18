import 'package:flutter/material.dart';

/// App theme following design principles:
/// - Calm UI: Minimal distractions
/// - Neutral colors: Soft sage, warm earth tones
/// - Clear feedback: Progress indicators
/// - No guilt language: Encouraging, not punishing
class AppTheme {
  AppTheme._();

  // Color palette - Calm Sage Theme
  static const Color primary = Color(0xFF7D9B8C); // Sage green
  static const Color secondary = Color(0xFF9BB5A5); // Light sage
  static const Color surface = Color(0xFFF5F0E8); // Cream white
  static const Color background = Color(0xFFFAF8F5); // Off-white
  static const Color error = Color(0xFFB85C5C); // Muted red
  static const Color onPrimary = Colors.white;
  static const Color onSecondary = Color(0xFF2D3830); // Dark sage
  static const Color onSurface = Color(0xFF2D3830);
  static const Color onBackground = Color(0xFF2D3830);

  // Text colors
  static const Color textPrimary = Color(0xFF2D3830);
  static const Color textSecondary = Color(0xFF5A6B5E);
  static const Color textHint = Color(0xFF8A9B8E);

  // Additional accent colors
  static const Color accent = Color(0xFFB5A78C); // Warm earth tone
  static const Color success = Color(0xFF6B8E6B); // Forest green
  static const Color warning = Color(0xFFD4A574); // Warm amber

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        surface: surface,
        onSurface: onSurface,
        error: error,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: textHint,
          fontSize: 12,
        ),
      ),
    );
  }
}
