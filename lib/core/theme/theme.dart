import 'package:flutter/material.dart';
import 'colors.dart';
import 'typography.dart';

class CinemaTheme {
  CinemaTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CinemaColors.background,
      primaryColor: CinemaColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: CinemaColors.primary,
        onPrimary: Colors.white,
        secondary: CinemaColors.secondary,
        onSecondary: Colors.black,
        surface: CinemaColors.surface,
        onSurface: CinemaColors.textPrimary,
        error: CinemaColors.error,
        onError: Colors.white,
      ),
      textTheme: CinemaTypography.textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: CinemaColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: CinemaColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: CinemaColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: CinemaColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: CinemaColors.surface,
        selectedItemColor: CinemaColors.primary,
        unselectedItemColor: CinemaColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinemaColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: CinemaColors.textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CinemaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CinemaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CinemaColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CinemaColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CinemaColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          elevation: 2,
        ),
      ),
    );
  }
}
