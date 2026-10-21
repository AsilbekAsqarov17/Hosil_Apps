import 'package:flutter/material.dart';
import 'hosil_colors.dart';

/// Standard typographic scale for Hosil applications per docs/design/01_shared_design_system.md.
abstract final class HosilTypography {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 28.0,
    height: 34.0 / 28.0,
    fontWeight: FontWeight.w800,
    color: HosilColors.slate900,
    letterSpacing: -0.5,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 22.0,
    height: 28.0 / 22.0,
    fontWeight: FontWeight.w700,
    color: HosilColors.slate900,
    letterSpacing: -0.2,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 18.0,
    height: 24.0 / 18.0,
    fontWeight: FontWeight.w700,
    color: HosilColors.slate900,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16.0,
    height: 22.0 / 16.0,
    fontWeight: FontWeight.w600,
    color: HosilColors.slate800,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16.0,
    height: 24.0 / 16.0,
    fontWeight: FontWeight.w400,
    color: HosilColors.slate900,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14.0,
    height: 20.0 / 14.0,
    fontWeight: FontWeight.w400,
    color: HosilColors.slate700,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14.0,
    height: 20.0 / 14.0,
    fontWeight: FontWeight.w700,
    color: HosilColors.slate900,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12.0,
    height: 16.0 / 12.0,
    fontWeight: FontWeight.w600,
    color: HosilColors.slate700,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 10.0,
    height: 14.0 / 10.0,
    fontWeight: FontWeight.w700,
    color: HosilColors.slate600,
  );

  /// Tabular figure style for price (UZS), weight (kg/ton), and counts.
  static TextStyle tabular(TextStyle base) {
    return base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
