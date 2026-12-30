import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'fanoos_colors.dart';

/// Typography tokens for Fanoos:
/// - Arabic = "Cairo" (headings 800, body 600)
/// - English / Numbers = "Nunito"
/// - Child screens: min 20px body, 28-40px headings
/// - Parent screens: 14-16px body
abstract final class FanoosTypography {
  /// Allows disabling runtime GoogleFonts HTTP fetching in headless tests.
  static bool useGoogleFonts = true;

  static TextStyle _baseStyle({
    required bool isArabic,
    required double fontSize,
    required FontWeight fontWeight,
    Color color = FanoosColors.text,
    double? height,
  }) {
    final fallback = isArabic ? 'Cairo' : 'Nunito';
    final base = TextStyle(
      fontFamily: fallback,
      fontFamilyFallback: const ['Cairo', 'Nunito', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );

    if (!useGoogleFonts) return base;

    try {
      return isArabic
          ? GoogleFonts.cairo(textStyle: base)
          : GoogleFonts.nunito(textStyle: base);
    } catch (_) {
      return base;
    }
  }

  /// Display / Hero heading for child screens (36-40px, weight 800).
  static TextStyle childHero({
    required bool isArabic,
    Color color = FanoosColors.text,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.2,
      );

  /// Section heading for child screens (28px, weight 800).
  static TextStyle childHeading({
    required bool isArabic,
    Color color = FanoosColors.text,
    double size = 28,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size.clamp(28.0, 40.0),
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.25,
      );

  /// Body text for child screens (minimum 20px, weight 600).
  static TextStyle childBody({
    required bool isArabic,
    Color color = FanoosColors.text,
    double size = 20,
    FontWeight weight = FontWeight.w600,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size < 20 ? 20 : size,
        fontWeight: weight,
        color: color,
        height: 1.4,
      );

  /// Button label for child screens (20-22px, weight 800).
  static TextStyle childButton({
    required bool isArabic,
    Color color = Colors.white,
    double size = 20,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size < 20 ? 20 : size,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.2,
      );

  /// Heading for parent screens (20-24px, weight 800).
  static TextStyle parentHeading({
    required bool isArabic,
    Color color = FanoosColors.text,
    double size = 22,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.3,
      );

  /// Body text for parent screens (14-16px, weight 600).
  static TextStyle parentBody({
    required bool isArabic,
    Color color = FanoosColors.text,
    double size = 15,
    FontWeight weight = FontWeight.w600,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size.clamp(14.0, 16.0),
        fontWeight: weight,
        color: color,
        height: 1.45,
      );

  /// Compact caption / label (12-14px).
  static TextStyle caption({
    required bool isArabic,
    Color color = FanoosColors.mutedText,
    double size = 13,
    FontWeight weight = FontWeight.w700,
  }) =>
      _baseStyle(
        isArabic: isArabic,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.3,
      );

  /// Nunito tabular style specifically for numbers, XP counts, and timers.
  static TextStyle numeric({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w800,
    Color color = FanoosColors.text,
  }) =>
      _baseStyle(
        isArabic: false,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: 1.15,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

