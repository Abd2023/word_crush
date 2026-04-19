import 'package:flutter/material.dart';

class AppTheme {
  static const Color surface = Color(0xFFFFF5ED);
  static const Color surfaceContainerLow = Color(0xFFFFEEDF);
  static const Color surfaceContainerHighest = Color(0xFFFFD5AC);
  static const Color primaryContainer = Color(0xFFFF8A00);
  static const Color onPrimaryContainer = Color(0xFF442100);
  static const Color onSurface = Color(0xFF462800);
  
  static ThemeData get themeData {
    return ThemeData(
      scaffoldBackgroundColor: surface,
      colorScheme: ColorScheme.light(
        surface: surface,
        primary: primaryContainer,
        onSurface: onSurface,
        onPrimary: onPrimaryContainer,
        primaryContainer: primaryContainer,
        secondaryContainer: const Color(0xFFE2D3FC),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 56, letterSpacing: -1.12, color: onSurface, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(fontSize: 28, color: onSurface, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontSize: 22, color: onSurface, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryContainer,
          foregroundColor: onPrimaryContainer,
          shape: const StadiumBorder(),
          elevation: 0,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceContainerLow,
        foregroundColor: onSurface,
        elevation: 0,
      ),
    );
  }
}
