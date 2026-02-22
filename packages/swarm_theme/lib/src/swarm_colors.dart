import 'package:flutter/material.dart';

/// Swarm Platform color palette.
///
/// Provides semantic colors (primary, secondary, error, success) and a full
/// neutral scale from 50 (lightest) to 900 (darkest).
abstract final class SwarmColors {
  /// Primary brand color — violet family.
  static const Color primary = Color(0xFF6C3AE8);

  /// Primary variant — lighter shade for surfaces.
  static const Color primaryLight = Color(0xFF9B6BFF);

  /// Primary variant — darker shade for pressed states.
  static const Color primaryDark = Color(0xFF4B1FC4);

  /// Secondary brand color — cyan / teal.
  static const Color secondary = Color(0xFF00BCD4);

  /// Secondary variant — lighter shade.
  static const Color secondaryLight = Color(0xFF62EFFF);

  /// Secondary variant — darker shade.
  static const Color secondaryDark = Color(0xFF008BA3);

  /// Error / destructive action color — red family.
  static const Color error = Color(0xFFE53935);

  /// Error surface color.
  static const Color errorLight = Color(0xFFFFCDD2);

  /// Success / positive action color — green family.
  static const Color success = Color(0xFF43A047);

  /// Success surface color.
  static const Color successLight = Color(0xFFC8E6C9);

  /// Warning color — amber family.
  static const Color warning = Color(0xFFFB8C00);

  /// Warning surface color.
  static const Color warningLight = Color(0xFFFFE0B2);

  // ── Neutral scale ──────────────────────────────────────────────────────────

  /// Neutral 50 — near white.
  static const Color neutral50 = Color(0xFFFAFAFA);

  /// Neutral 100.
  static const Color neutral100 = Color(0xFFF5F5F5);

  /// Neutral 200.
  static const Color neutral200 = Color(0xFFEEEEEE);

  /// Neutral 300.
  static const Color neutral300 = Color(0xFFE0E0E0);

  /// Neutral 400.
  static const Color neutral400 = Color(0xFFBDBDBD);

  /// Neutral 500 — mid gray.
  static const Color neutral500 = Color(0xFF9E9E9E);

  /// Neutral 600.
  static const Color neutral600 = Color(0xFF757575);

  /// Neutral 700.
  static const Color neutral700 = Color(0xFF616161);

  /// Neutral 800.
  static const Color neutral800 = Color(0xFF424242);

  /// Neutral 900 — near black.
  static const Color neutral900 = Color(0xFF212121);

  // ── Surface / background ───────────────────────────────────────────────────

  /// Default light background.
  static const Color backgroundLight = Color(0xFFF8F7FF);

  /// Default dark background.
  static const Color backgroundDark = Color(0xFF121016);

  /// Light surface (cards, sheets).
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Dark surface (cards, sheets).
  static const Color surfaceDark = Color(0xFF1E1A2E);
}
