import 'package:flutter/material.dart';

/// Tokyo Nihongo Moodboard Color Palette adapted for Modern Cinema UI.
/// Uses Primary Red for brand identity & CTAs, Navy Dark for depth & headers,
/// and airy light neutrals for comfortable content reading.
class CinemaColors {
  CinemaColors._();

  // Primary Red – Brand Identity
  static const Color primaryDark = Color(0xFF9B0000);
  static const Color primary = Color(0xFFD90429);
  static const Color primaryMid = Color(0xFFEF233C);
  static const Color primaryLight = Color(0xFFF7A8A8);
  static const Color primaryPale = Color(0xFFFDECEA);

  // Secondary Navy – Depth, Navigation & Neutrals
  static const Color navyDark = Color(0xFF282D42);
  static const Color navyMid = Color(0xFF3D4460);
  static const Color navyLight = Color(0xFF6B7394);
  static const Color navyPale = Color(0xFFD0D3E0);
  static const Color navyFaint = Color(0xFFF0F1F5);

  // Semantic Colors
  static const Color success = Color(0xFF20A83A);
  static const Color successPale = Color(0xFFE8F7EB);
  static const Color warning = Color(0xFFF5A900);
  static const Color warningPale = Color(0xFFFFF6E0);
  static const Color error = Color(0xFFE52B83);
  static const Color errorPale = Color(0xFFFCE8F2);
  static const Color danger = primary;
  static const Color disabled = Color(0xFFD9D9D9);
  static const Color disabledText = Color(0xFF8C8C8C);
  static const Color info = navyMid;

  // Surfaces & Backgrounds (Light-first airy content)
  static const Color background = navyFaint;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFF8F9FC);
  static const Color surfaceDark = navyDark;

  // Accent alias (Ratings / VIP highlight)
  static const Color secondary = warning;
  static const Color secondaryDark = Color(0xFFC78600);

  // Text Colors
  static const Color textPrimary = navyDark;
  static const Color textSecondary = navyMid;
  static const Color textMuted = navyLight;
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = navyPale;

  // Borders & Dividers
  static const Color border = navyPale;
  static const Color borderFocused = primary;

  // Seat Status Colors
  static const Color seatAvailable = Color(0xFFFFFFFF);
  static const Color seatAvailableBorder = navyPale;
  static const Color seatVip = warningPale;
  static const Color seatVipBorder = warning;
  static const Color seatCouple = errorPale;
  static const Color seatCoupleBorder = error;
  static const Color seatSelected = primary;
  static const Color seatBooked = disabled;
  static const Color seatBookedBorder = Color(0xFFC2C2C2);
}
