import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette inspired by hadithsworld.com — deep emerald greens with warm gold accents.
class AppColors {
  static const Color primary = Color(0xFF0B3D2E);
  static const Color primaryLight = Color(0xFF1B5E43);
  static const Color primaryDark = Color(0xFF062619);
  static const Color accent = Color(0xFFD4AF37);
  static const Color accentSoft = Color(0xFFEAD28A);
  static const Color creamBg = Color(0xFFFBF8F1);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color textMain = Color(0xFF1A2E28);
  static const Color textMuted = Color(0xFF6B7A74);
  static const Color divider = Color(0xFFE6E2D6);

  static const Color darkBg = Color(0xFF0E1513);
  static const Color darkSurface = Color(0xFF162220);
  static const Color darkCard = Color(0xFF1B2A27);
  static const Color darkText = Color(0xFFE8EAE4);
  static const Color darkMuted = Color(0xFF9BA8A2);
  static const Color darkDivider = Color(0xFF2A3A36);
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textMain,
      displayColor: AppColors.textMain,
    );

    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        onSecondary: AppColors.primaryDark,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.textMain,
        surfaceContainerHighest: AppColors.creamBg,
      ),
      scaffoldBackgroundColor: AppColors.creamBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 19,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.divider),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.divider),
        labelStyle: GoogleFonts.inter(color: AppColors.textMain, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.darkText,
      displayColor: AppColors.darkText,
    );

    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.primaryDark,
        secondary: AppColors.accentSoft,
        onSecondary: AppColors.primaryDark,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
        surfaceContainerHighest: AppColors.darkSurface,
      ),
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          color: AppColors.darkText,
          fontWeight: FontWeight.w600,
          fontSize: 19,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.darkDivider),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.darkDivider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        hintStyle: GoogleFonts.inter(color: AppColors.darkMuted, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
      ),
    );
  }

  /// Arabic-tuned text style using Amiri font (from Google Fonts).
  static TextStyle arabicStyle({double fontSize = 22, Color? color, FontWeight? weight}) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      height: 2.0,
      color: color,
      fontWeight: weight ?? FontWeight.w600,
    );
  }
}
