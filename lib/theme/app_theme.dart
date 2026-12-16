import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// HydroSage Theme System enforcing Quicksand typography and clean Light/Dark palettes.
class HydroSageTheme {
  HydroSageTheme._();

  // Dark Theme Tokens
  static const Color darkBackground = Color(0xFF0B160E);
  static const Color darkSurface = Color(0xFF132419);
  static const Color darkSurfaceElevated = Color(0xFF1A3122);
  static const Color darkPrimary = Color(0xFF22C55E);
  static const Color darkPrimaryBright = Color(0xFF4ADE80);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF233D2C);

  // Light Theme Tokens
  static const Color lightBackground = Color(0xFFF4FBF6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFEAF5EE);
  static const Color lightPrimary = Color(0xFF15803D);
  static const Color lightPrimaryAccent = Color(0xFF22C55E);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightTextMuted = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFD9EAE0);

  // Status Colors
  static const Color statusOptimal = Color(0xFF22C55E);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusAlert = Color(0xFFEF4444);
  static const Color infoBlue = Color(0xFF0EA5E9);

  static TextTheme _buildQuicksandTextTheme(TextTheme base, Color textColor, Color mutedColor) {
    final quicksand = GoogleFonts.quicksandTextTheme(base);
    return quicksand.copyWith(
      headlineLarge: quicksand.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineMedium: quicksand.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleLarge: quicksand.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleMedium: quicksand.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleSmall: quicksand.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: quicksand.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      bodyMedium: quicksand.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      bodySmall: quicksand.bodySmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: mutedColor,
      ),
      labelLarge: quicksand.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
    );
  }

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = _buildQuicksandTextTheme(base.textTheme, lightText, lightTextMuted);
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      primaryColor: lightPrimary,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        secondary: lightPrimaryAccent,
        surface: lightSurface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: lightText,
        outline: lightBorder,
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: lightBorder),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: lightText),
        titleTextStyle: GoogleFonts.quicksand(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: lightText,
        ),
      ),
      dividerColor: lightBorder,
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = _buildQuicksandTextTheme(base.textTheme, darkText, darkTextMuted);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      primaryColor: darkPrimary,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: darkPrimaryBright,
        surface: darkSurface,
        onPrimary: Color(0xFF052E16),
        onSecondary: Color(0xFF052E16),
        onSurface: darkText,
        outline: darkBorder,
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: darkText),
        titleTextStyle: GoogleFonts.quicksand(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: darkText,
        ),
      ),
      dividerColor: darkBorder,
    );
  }
}
