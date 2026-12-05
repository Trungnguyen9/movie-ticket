import 'package:flutter/material.dart';
import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';

class CinemaTheme {
  CinemaTheme._();

  static ThemeData get lightTheme {
    final textTheme = CinemaTypography.textTheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: CinemaTypography.fontFamily,
      scaffoldBackgroundColor: CinemaColors.background,
      primaryColor: CinemaColors.primary,
      colorScheme: const ColorScheme.light(
        primary: CinemaColors.primary,
        onPrimary: Colors.white,
        primaryContainer: CinemaColors.primaryPale,
        onPrimaryContainer: CinemaColors.primaryDark,
        secondary: CinemaColors.navyDark,
        onSecondary: Colors.white,
        secondaryContainer: CinemaColors.navyFaint,
        onSecondaryContainer: CinemaColors.navyDark,
        surface: CinemaColors.surface,
        onSurface: CinemaColors.textPrimary,
        error: CinemaColors.error,
        onError: Colors.white,
        outline: CinemaColors.border,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: CinemaColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: CinemaTypography.condensed(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: CinemaColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: CinemaRadius.lgAll,
          side: const BorderSide(color: CinemaColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: CinemaColors.border,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: CinemaColors.surface,
        selectedItemColor: CinemaColors.primary,
        unselectedItemColor: CinemaColors.navyLight,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinemaColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: CinemaTypography.condensed(
          color: CinemaColors.textMuted,
          fontSize: 14,
        ),
        errorStyle: CinemaTypography.condensed(
          color: CinemaColors.error,
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: CinemaRadius.mdAll,
          borderSide: const BorderSide(color: CinemaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: CinemaRadius.mdAll,
          borderSide: const BorderSide(color: CinemaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: CinemaRadius.mdAll,
          borderSide: const BorderSide(color: CinemaColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: CinemaRadius.mdAll,
          borderSide: const BorderSide(color: CinemaColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: CinemaRadius.mdAll,
          borderSide: const BorderSide(color: CinemaColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CinemaColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: CinemaColors.disabled,
          disabledForegroundColor: CinemaColors.disabledText,
          shape: RoundedRectangleBorder(borderRadius: CinemaRadius.mdAll),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: CinemaTypography.condensed(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 0.4,
          ),
          elevation: 0,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CinemaColors.navyDark,
        contentTextStyle: CinemaTypography.condensed(
          color: Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: CinemaRadius.mdAll),
      ),
    );
  }

  /// Retained for test compatibility; points to the unified theme.
  static ThemeData get darkTheme => lightTheme;
}
