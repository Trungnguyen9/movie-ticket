import 'package:flutter/material.dart';
import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';

class CinemaTheme {
  CinemaTheme._();

  static ThemeData get darkTheme {
    final textTheme = CinemaTypography.textTheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: CinemaTypography.fontFamily,
      scaffoldBackgroundColor: CinemaColors.background,
      primaryColor: CinemaColors.primary,
      canvasColor: CinemaColors.background,
      colorScheme: const ColorScheme.dark(
        primary: CinemaColors.primary,
        onPrimary: Colors.white,
        primaryContainer: CinemaColors.primaryPale,
        onPrimaryContainer: CinemaColors.primaryLight,
        secondary: CinemaColors.warning,
        onSecondary: CinemaColors.background,
        secondaryContainer: CinemaColors.warningPale,
        onSecondaryContainer: CinemaColors.warning,
        surface: CinemaColors.surface,
        onSurface: CinemaColors.textPrimary,
        error: CinemaColors.error,
        onError: Colors.white,
        outline: CinemaColors.border,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: CinemaColors.background,
        foregroundColor: CinemaColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: CinemaTypography.condensed(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: CinemaColors.textPrimary,
          letterSpacing: 0.3,
        ),
        iconTheme: const IconThemeData(color: CinemaColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: CinemaColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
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
        unselectedItemColor: CinemaColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CinemaColors.surface,
        indicatorColor: CinemaColors.primaryPale,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? CinemaColors.primary
                : CinemaColors.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return CinemaTypography.condensed(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? CinemaColors.primary
                : CinemaColors.textSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinemaColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: CinemaTypography.condensed(color: CinemaColors.textMuted, fontSize: 14),
        labelStyle: CinemaTypography.condensed(color: CinemaColors.textSecondary, fontSize: 13),
        errorStyle: CinemaTypography.condensed(color: CinemaColors.error, fontSize: 12),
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
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CinemaColors.primary,
          side: const BorderSide(color: CinemaColors.primary),
          shape: RoundedRectangleBorder(borderRadius: CinemaRadius.mdAll),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: CinemaColors.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: CinemaColors.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CinemaColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: CinemaRadius.lgAll),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CinemaColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CinemaColors.surfaceElevated,
        contentTextStyle: CinemaTypography.condensed(color: CinemaColors.textPrimary, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: CinemaRadius.mdAll),
      ),
    );
  }

  static ThemeData get lightTheme => darkTheme;
}
