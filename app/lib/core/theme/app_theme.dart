import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  // ── H1: Shared text theme builder ────────────────────────────────────
  static TextTheme _textTheme(TextTheme base) =>
      GoogleFonts.playfairDisplayTextTheme(base).copyWith(
        bodyLarge: GoogleFonts.playfairDisplay(
            fontSize: 16, fontWeight: FontWeight.w400),
        bodyMedium: GoogleFonts.playfairDisplay(
            fontSize: 14, fontWeight: FontWeight.w400),
        bodySmall: GoogleFonts.playfairDisplay(
            fontSize: 12, fontWeight: FontWeight.w400),
        titleLarge: GoogleFonts.playfairDisplay(
            fontSize: 28, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.playfairDisplay(
            fontSize: 22, fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.playfairDisplay(
            fontSize: 18, fontWeight: FontWeight.w600),
      );

  static InputDecorationTheme _inputTheme(
          Color fill, Color border, Color focused) =>
      InputDecorationTheme(
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: focused),
        ),
      );

  // ── Light Theme ───────────────────────────────────────────────────────
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.primaryForeground,
        secondary: AppColors.secondary,
        onSecondary: AppColors.secondaryForeground,
        surface: AppColors.background,
        onSurface: AppColors.foreground,
        error: AppColors.destructive,
        onError: AppColors.primaryForeground,
        outline: AppColors.border,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        centerTitle: false,
      ),
      dividerColor: AppColors.border,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          side: const BorderSide(color: Colors.black, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: _inputTheme(
        AppColors.inputBackground,
        AppColors.border,
        AppColors.foreground,
      ),
    );
  }

  // Dark theme intentionally removed.
}
