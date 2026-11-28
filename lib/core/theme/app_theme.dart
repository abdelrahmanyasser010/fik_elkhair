import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        surface: Colors.white,
      ),
    );

    final textTheme = GoogleFonts.cairoTextTheme(base.textTheme).copyWith(
      headlineLarge: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.3),
      headlineMedium: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.35),
      headlineSmall: GoogleFonts.cairo(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.35),
      titleLarge: GoogleFonts.cairo(fontSize: 18.5, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.35),
      titleMedium: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.4),
      titleSmall: GoogleFonts.cairo(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.4),
      bodyLarge: GoogleFonts.cairo(fontSize: 15.5, fontWeight: FontWeight.w500, color: AppColors.ink, height: 1.55),
      bodyMedium: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.ink, height: 1.55),
      bodySmall: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.muted, height: 1.5),
      labelLarge: GoogleFonts.cairo(fontSize: 14.5, fontWeight: FontWeight.w800),
      labelMedium: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700),
      labelSmall: GoogleFonts.cairo(fontSize: 11.5, fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.mintStrong,
        labelTextStyle: WidgetStatePropertyAll(textTheme.bodySmall?.copyWith(fontSize: 12.5, fontWeight: FontWeight.w700)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }
}
