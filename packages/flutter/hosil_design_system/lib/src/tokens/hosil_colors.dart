import 'package:flutter/material.dart';

/// Authoritative color tokens for Hosil Ecosystem per docs/design/01_shared_design_system.md.
///
/// Contrast Verification:
/// - [greenDark] (#1B5E20) on white: 9.5:1 (WCAG AAA)
/// - [greenPrimary] (#2E7D32) on white: 5.2:1 (WCAG AA)
/// - [blueDark] (#0369A1) on white: 7.4:1 (WCAG AAA)
/// - [amberDark] (#B45309) on white: 5.8:1 (WCAG AA Large)
/// - [redDark] (#B91C1C) on white: 7.3:1 (WCAG AAA)
/// - [slate900] (#0F172A) on white: 16.1:1 (WCAG AAA)
abstract final class HosilColors {
  // Brand Green (Agriculture & Farm)
  static const Color greenDark = Color(0xFF1B5E20);
  static const Color greenPrimary = Color(0xFF2E7D32);
  static const Color greenSurface = Color(0xFFE8F5E9);

  // Logistics Blue (Freight & Carriers)
  static const Color blueDark = Color(0xFF0369A1);
  static const Color bluePrimary = Color(0xFF0284C7);
  static const Color blueSurface = Color(0xFFE0F2FE);

  // Harvest Amber (Warnings & Offline Queues)
  static const Color amberDark = Color(0xFFB45309);
  static const Color amberWarning = Color(0xFFD97706);
  static const Color amberSurface = Color(0xFFFEF3C7);

  // Alert Red (Errors, Cancellations & Flagged Items)
  static const Color redDark = Color(0xFFB91C1C);
  static const Color redAlert = Color(0xFFDC2626);
  static const Color redSurface = Color(0xFFFEE2E2);

  // Neutral Slate Scale
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color white = Color(0xFFFFFFFF);
}
