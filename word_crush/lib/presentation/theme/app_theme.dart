import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Full "Vivid Verb" / Warm Wood colour palette extracted from the Stitch
/// design token spec (code.html).  Every colour role is defined here so that
/// widgets use Theme.of(context).colorScheme rather than hard-coded hex codes.
class AppTheme {
  AppTheme._();

  // ── Palette ───────────────────────────────────────────────────────────────
  static const Color _primary            = Color(0xFF8D4A00);
  static const Color _onPrimary          = Color(0xFFFFF0E7);
  static const Color _primaryContainer   = Color(0xFFFF8A00);
  static const Color _onPrimaryContainer = Color(0xFF442100);

  static const Color _secondary            = Color(0xFF6B1EF3);
  static const Color _onSecondary         = Color(0xFFF7F0FF);
  static const Color _secondaryContainer  = Color(0xFFD9CAFF);
  static const Color _onSecondaryContainer= Color(0xFF5500CD);

  static const Color _tertiary            = Color(0xFF006571);
  static const Color _onTertiary          = Color(0xFFD8F8FF);
  static const Color _tertiaryContainer   = Color(0xFF00E3FD);
  static const Color _onTertiaryContainer = Color(0xFF004D57);

  static const Color _surface                    = Color(0xFFFFF5ED);
  static const Color _onSurface                  = Color(0xFF462800);
  static const Color _surfaceContainerLowest     = Color(0xFFFFFFFF);
  static const Color _surfaceContainerLow        = Color(0xFFFFEEDF);
  static const Color _surfaceContainer           = Color(0xFFFFE3CA);
  static const Color _surfaceContainerHigh       = Color(0xFFFFDCBB);
  static const Color _surfaceContainerHighest    = Color(0xFFFFD5AC);
  static const Color _onSurfaceVariant           = Color(0xFF7A5427);

  static const Color _outline        = Color(0xFF996E3F);
  static const Color _outlineVariant = Color(0xFFD5A470);

  static const Color _error          = Color(0xFFB02500);
  static const Color _onError        = Color(0xFFFFEFEC);
  static const Color _errorContainer = Color(0xFFF95630);

  static const Color _inverseSurface = Color(0xFF190B00);
  static const Color _inversePrimary = Color(0xFFFF8A00);

  static const Color _shadow = Color(0xFF000000);

  // ── ThemeData ─────────────────────────────────────────────────────────────
  static ThemeData get themeData {
    final base = ThemeData.light(useMaterial3: true);

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 52, fontWeight: FontWeight.w900, color: _onSurface, letterSpacing: -1.5),
      headlineLarge: GoogleFonts.plusJakartaSans(
          fontSize: 38, fontWeight: FontWeight.w900, color: _onSurface),
      headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 28, fontWeight: FontWeight.w800, color: _onSurface),
      headlineSmall: GoogleFonts.plusJakartaSans(
          fontSize: 24, fontWeight: FontWeight.w800, color: _onSurface),
      titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 22, fontWeight: FontWeight.w700, color: _onSurface),
      titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16, fontWeight: FontWeight.w700, color: _onSurface),
      bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 16, fontWeight: FontWeight.w400, color: _onSurface),
      bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: _onSurface),
      labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14, fontWeight: FontWeight.w700, color: _onSurface),
      labelMedium: GoogleFonts.plusJakartaSans(
          fontSize: 12, fontWeight: FontWeight.w700, color: _onSurfaceVariant),
      labelSmall: GoogleFonts.plusJakartaSans(
          fontSize: 11, fontWeight: FontWeight.w600, color: _onSurfaceVariant),
    );

    return base.copyWith(
      scaffoldBackgroundColor: _surface,
      textTheme: textTheme,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: _primary,
        onPrimary: _onPrimary,
        primaryContainer: _primaryContainer,
        onPrimaryContainer: _onPrimaryContainer,
        secondary: _secondary,
        onSecondary: _onSecondary,
        secondaryContainer: _secondaryContainer,
        onSecondaryContainer: _onSecondaryContainer,
        tertiary: _tertiary,
        onTertiary: _onTertiary,
        tertiaryContainer: _tertiaryContainer,
        onTertiaryContainer: _onTertiaryContainer,
        error: _error,
        onError: _onError,
        surface: _surface,
        onSurface: _onSurface,
        surfaceContainerLowest: _surfaceContainerLowest,
        surfaceContainerLow: _surfaceContainerLow,
        surfaceContainer: _surfaceContainer,
        surfaceContainerHigh: _surfaceContainerHigh,
        surfaceContainerHighest: _surfaceContainerHighest,
        onSurfaceVariant: _onSurfaceVariant,
        outline: _outline,
        outlineVariant: _outlineVariant,
        shadow: _shadow,
        inverseSurface: _inverseSurface,
        onInverseSurface: Color(0xFFC39461),
        inversePrimary: _inversePrimary,
        errorContainer: _errorContainer,
        onErrorContainer: Color(0xFF520C00),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _surfaceContainerLow,
        foregroundColor: _onSurface,
        elevation: 0,
        shadowColor: _primary.withAlpha(20),
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          color: _primaryContainer,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryContainer,
          foregroundColor: _onPrimaryContainer,
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 16, fontWeight: FontWeight.w800),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _primaryContainer,
          foregroundColor: _onPrimaryContainer,
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      cardTheme: CardThemeData(
        color: _surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _surfaceContainerLow,
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
