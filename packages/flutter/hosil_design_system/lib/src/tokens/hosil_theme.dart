import 'package:flutter/material.dart';
import 'hosil_colors.dart';
import 'hosil_spacing.dart';

/// Pre-configured Material 3 theme data for Hosil applications.
abstract final class HosilTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: HosilColors.slate50,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: HosilColors.greenPrimary,
        onPrimary: HosilColors.white,
        secondary: HosilColors.bluePrimary,
        onSecondary: HosilColors.white,
        error: HosilColors.redAlert,
        onError: HosilColors.white,
        surface: HosilColors.white,
        onSurface: HosilColors.slate900,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HosilColors.white,
        foregroundColor: HosilColors.slate900,
        elevation: 0.0,
        scrolledUnderElevation: 1.0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: HosilColors.greenPrimary,
          foregroundColor: HosilColors.white,
          minimumSize: const Size(0, HosilSpacing.s48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(HosilSpacing.s8),
          ),
          elevation: 0.0,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: HosilColors.slate200,
        thickness: 1.0,
        space: 1.0,
      ),
    );
  }
}
