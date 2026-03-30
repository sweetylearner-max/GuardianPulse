import 'package:flutter/material.dart';

// GuardianPulse Color Palette (matches Kotlin original)
const Color guardianDark    = Color(0xFF0A0A0F);
const Color guardianSurface = Color(0xFF12121A);
const Color guardianCard    = Color(0xFF1A1A26);
const Color guardianAccent  = Color(0xFF1E1E2E);

const Color guardianTeal    = Color(0xFF00D4AA);
const Color guardianPurple  = Color(0xFF9B59D9);
const Color guardianRed     = Color(0xFFE53E3E);
const Color guardianRedDark = Color(0xFF9B2727);
const Color dangerOrange    = Color(0xFFFF8C00);

const Color textPrimary   = Color(0xFFEEEEEE);
const Color textSecondary = Color(0xFF888899);

ThemeData buildGuardianTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: guardianDark,
    colorScheme: const ColorScheme.dark(
      primary: guardianTeal,
      secondary: guardianPurple,
      surface: guardianSurface,
      error: guardianRed,
    ),
    cardTheme: const CardTheme(
      color: guardianCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: guardianSurface,
      foregroundColor: textPrimary,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge:  TextStyle(color: textPrimary),
      bodyMedium: TextStyle(color: textSecondary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: guardianAccent,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF333344)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF333344)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: guardianTeal),
      ),
      labelStyle: const TextStyle(color: textSecondary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: guardianTeal,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    dialogTheme: const DialogTheme(
      backgroundColor: guardianSurface,
      titleTextStyle: TextStyle(color: textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
      contentTextStyle: TextStyle(color: textSecondary, fontSize: 14),
    ),
    useMaterial3: true,
  );
}
