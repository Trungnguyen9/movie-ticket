import 'package:flutter/material.dart';
import 'colors.dart';

/// Typography system based on Roboto Condensed (Light 300, Regular 400, Bold 700)
/// with full Vietnamese diacritic support and mobile-optimized scale.
class CinemaTypography {
  CinemaTypography._();

  static const String fontFamily = 'RobotoCondensed';

  static TextStyle condensed({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? CinemaColors.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme get textTheme => TextTheme(
        // H1 – Headline (Hero title, prominent screen)
        displayLarge: condensed(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          height: 1.15,
        ),
        displayMedium: condensed(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          height: 1.2,
        ),
        // H2 – Title (Page title, section title)
        headlineMedium: condensed(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        titleLarge: condensed(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        titleMedium: condensed(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        titleSmall: condensed(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        // Body – Primary content
        bodyLarge: condensed(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: CinemaColors.textPrimary,
          height: 1.45,
        ),
        bodyMedium: condensed(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: CinemaColors.textSecondary,
          height: 1.45,
        ),
        bodySmall: condensed(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: CinemaColors.textMuted,
          height: 1.35,
        ),
        // Label / Caption – CTAs, badges, metadata
        labelLarge: condensed(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
        labelMedium: condensed(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: CinemaColors.textSecondary,
        ),
        labelSmall: condensed(
          fontSize: 11,
          fontWeight: FontWeight.w300,
          color: CinemaColors.textMuted,
        ),
      );
}
