import 'package:flutter/material.dart';

class AppTheme {
  // Monochrome Professional Palette
  static const Color surfacePrimaryDark = Color(0xFF000000);
  static const Color surfaceSecondaryDark = Color(0xFF1C1C1E);
  static const Color surfaceTertiaryDark = Color(0xFF2C2C2E);
  
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFF8E8E93);
  
  static const Color accent = Color(0xFFFFFFFF); // Glowing white accent
  static const Color success = Color(0xFF30D158);
  static const Color warning = Color(0xFFFFF200); // Higher contrast yellow
  static const Color destructive = Color(0xFFFF453A);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: surfacePrimaryDark,
      primaryColor: accent,
      colorScheme: const ColorScheme.dark(
        surface: surfaceSecondaryDark,
        onSurface: textPrimaryDark,
        primary: accent,
        secondary: textSecondaryDark,
      ),
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimaryDark,
          letterSpacing: -1.0,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimaryDark,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimaryDark,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textPrimaryDark,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondaryDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: surfacePrimaryDark,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Placeholder for light theme if needed, currently defaulting to dark
  static ThemeData get lightTheme => darkTheme;
}
