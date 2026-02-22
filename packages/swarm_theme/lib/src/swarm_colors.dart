import 'package:flutter/material.dart';

/// Swarm Platform color palette.
///
/// ## Design rationale (Noa, Platform Designer)
///
/// **Primary — Electric Violet `#7C3AED`**
/// Confident, modern, premium. Not corporate blue — violet has personality.
/// Sits beautifully against warm neutrals and the amber accent.
///
/// **Secondary — Warm Amber `#F59E0B`**
/// Energetic, optimistic, celebratory. Complements violet perfectly.
/// Used for highlights, active indicators, and achievement moments.
///
/// **Neutrals — Warm-tinted, never cold grey**
/// Cold greys (`#9E9E9E`) feel sterile and dated. Our neutrals carry a
/// very slight warm (yellow-beige) tint, making surfaces feel inviting.
///
/// **Surfaces — Off-white and near-black**
/// Background is `#F5F5EE` (light) and `#1A1A15` (dark). Never pure
/// `#FFFFFF` or `#000000` — those extremes are harsh on the eye.
abstract final class SwarmColors {
  // ── Primary — Electric Violet ─────────────────────────────────────────────

  /// Primary brand colour — Electric Violet.
  ///
  /// The defining colour of the Swarm platform. Confident, modern, premium.
  static const Color primary = Color(0xFF7C3AED);

  /// Lighter violet for hover states, tinted backgrounds, and dark-mode primary.
  static const Color primaryLight = Color(0xFFA78BFA);

  /// Darker violet for pressed states and deep accents.
  static const Color primaryDark = Color(0xFF5B21B6);

  /// Very light violet tint for primary container surfaces.
  static const Color primaryContainer = Color(0xFFEDE9FE);

  // ── Secondary — Warm Amber ────────────────────────────────────────────────

  /// Secondary brand colour — Warm Amber.
  ///
  /// Energetic and celebratory. Used for achievement moments, active states,
  /// and as a highlight accent alongside violet.
  static const Color secondary = Color(0xFFF59E0B);

  /// Lighter amber for surfaces and tinted backgrounds.
  static const Color secondaryLight = Color(0xFFFDE68A);

  /// Darker amber for pressed states.
  static const Color secondaryDark = Color(0xFFD97706);

  /// Very light amber tint for secondary container surfaces.
  static const Color secondaryContainer = Color(0xFFFEF3C7);

  // ── Semantic ──────────────────────────────────────────────────────────────

  /// Success / positive state — Emerald.
  static const Color success = Color(0xFF10B981);

  /// Success surface tint.
  static const Color successContainer = Color(0xFFD1FAE5);

  /// Error / destructive action — Red.
  static const Color error = Color(0xFFEF4444);

  /// Error surface tint.
  static const Color errorContainer = Color(0xFFFEE2E2);

  /// Warning / caution — matches [secondary] amber.
  static const Color warning = Color(0xFFF59E0B);

  /// Warning surface tint.
  static const Color warningContainer = Color(0xFFFEF3C7);

  /// Informational — Blue (used sparingly, only for informational contexts).
  static const Color info = Color(0xFF3B82F6);

  /// Info surface tint.
  static const Color infoContainer = Color(0xFFDBEAFE);

  // ── Warm Neutral Scale ────────────────────────────────────────────────────
  //
  // Unlike cold Material greys, these neutrals carry a very slight warm
  // (yellow-beige) undertone that makes UI feel inviting rather than clinical.

  /// Neutral 50 — warm off-white. Used for input fills and subtle surfaces.
  static const Color neutral50 = Color(0xFFFAFAF5);

  /// Neutral 100 — lightest warm background.
  static const Color neutral100 = Color(0xFFF5F5EE);

  /// Neutral 200 — borders and dividers in light mode.
  static const Color neutral200 = Color(0xFFE8E8DF);

  /// Neutral 300 — disabled borders and separators.
  static const Color neutral300 = Color(0xFFD4D4C8);

  /// Neutral 400 — placeholder text and empty state icons.
  static const Color neutral400 = Color(0xFFA8A89A);

  /// Neutral 500 — secondary / muted text.
  static const Color neutral500 = Color(0xFF78786C);

  /// Neutral 600 — supporting text (helper text, captions).
  static const Color neutral600 = Color(0xFF5C5C52);

  /// Neutral 700 — primary body text in light mode.
  static const Color neutral700 = Color(0xFF3D3D35);

  /// Neutral 800 — borders and dividers in dark mode. Dark surfaces.
  static const Color neutral800 = Color(0xFF2A2A23);

  /// Neutral 900 — near-black. Warmly tinted, never pure black.
  static const Color neutral900 = Color(0xFF1A1A15);

  // ── Surfaces ──────────────────────────────────────────────────────────────

  /// Light mode page background — warm off-white, never pure white.
  static const Color backgroundLight = Color(0xFFF5F5EE);

  /// Dark mode page background — warm near-black, never pure black.
  static const Color backgroundDark = Color(0xFF1A1A15);

  /// Light mode surface (cards, sheets, inputs) — very slightly warm white.
  static const Color surfaceLight = Color(0xFFFFFFFA);

  /// Dark mode surface — clearly elevated above [backgroundDark].
  static const Color surfaceDark = Color(0xFF2A2A23);

  /// Dark mode elevated surface (modals, menus on top of surface).
  static const Color surfaceElevatedDark = Color(0xFF383830);
}
