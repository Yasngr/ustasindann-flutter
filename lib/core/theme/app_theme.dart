import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Global theme notifier
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);

  // ─── Renkler ────────────────────────────────────────────────────────────────
  // Light
  static const Color primaryBlue   = Color(0xFF2F80ED);
  static const Color lightBg       = Color(0xFFF4F7FB);
  static const Color lightCard     = Colors.white;
  static const Color lightText     = Color(0xFF1F2937);
  static const Color lightSubText  = Color(0xFF6B7280);
  static const Color lightBorder   = Color(0xFFE5E7EB);
  static const Color lightInputBg  = Color(0xFFF8FAFC);

  // Dark
  static const Color darkPrimary   = Color(0xFF3B82F6);
  static const Color darkBg        = Color(0xFF0F172A);
  static const Color darkCard      = Color(0xFF1E293B);
  static const Color darkText      = Color(0xFFF8FAFC);
  static const Color darkSubText   = Color(0xFF94A3B8);
  static const Color darkBorder    = Color(0xFF334155);
  static const Color darkInputBg   = Color(0xFF0F172A);

  // ─── Türkçe uyumlu yazı tipi ─────────────────────────────────────────────
  // Nunito: Latin Extended-A bloğu dahil — Türkçe ğ ü ş ı ö ç İ Ğ Ş tam destekleniyor.
  static TextTheme _buildTextTheme(Color body, Color sub) {
    return GoogleFonts.nunitoTextTheme(
      TextTheme(
        displayLarge  : TextStyle(color: body, fontWeight: FontWeight.w800),
        displayMedium : TextStyle(color: body, fontWeight: FontWeight.w700),
        displaySmall  : TextStyle(color: body, fontWeight: FontWeight.w700),
        headlineLarge : TextStyle(color: body, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(color: body, fontWeight: FontWeight.w700),
        headlineSmall : TextStyle(color: body, fontWeight: FontWeight.w700),
        titleLarge    : TextStyle(color: body, fontWeight: FontWeight.w700),
        titleMedium   : TextStyle(color: body, fontWeight: FontWeight.w600),
        titleSmall    : TextStyle(color: body, fontWeight: FontWeight.w600),
        bodyLarge     : TextStyle(color: body, fontWeight: FontWeight.w500),
        bodyMedium    : TextStyle(color: body),
        bodySmall     : TextStyle(color: sub),
        labelLarge    : TextStyle(color: sub,  fontWeight: FontWeight.w600),
        labelMedium   : TextStyle(color: sub),
        labelSmall    : TextStyle(color: sub),
      ),
    );
  }

  // ─── Light Theme ────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: lightBg,
      cardColor: lightCard,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: Color(0xFF56CCF2),
        surface: lightCard,
        onSurface: lightText,
        outline: lightBorder,
        surfaceContainerHighest: lightInputBg,
      ),
      iconTheme: const IconThemeData(color: lightText),
      dividerColor: lightBorder,
    );
    return base.copyWith(
      textTheme: _buildTextTheme(lightText, lightSubText),
    );
  }

  // ─── Dark Theme ─────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: darkPrimary,
      scaffoldBackgroundColor: darkBg,
      cardColor: darkCard,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: Color(0xFF38BDF8),
        surface: darkCard,
        onSurface: darkText,
        outline: darkBorder,
        surfaceContainerHighest: darkInputBg,
      ),
      iconTheme: const IconThemeData(color: darkText),
      dividerColor: darkBorder,
    );
    return base.copyWith(
      textTheme: _buildTextTheme(darkText, darkSubText),
    );
  }
}
