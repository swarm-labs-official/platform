import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Swarm Platform typography scale using Nunito.
///
/// ## Design rationale (Noa, Platform Designer)
///
/// **Font choice: Nunito**
///
/// Nunito's rounded letterforms are warm and human — exactly right for the
/// Swarm personality. It reads friendly without being childish, legible at
/// all sizes, and distinct from the generic Roboto that ships with Flutter.
///
/// Used successfully in consumer apps like Duolingo-adjacent experiences
/// where approachability and readability are equally important.
///
/// **Weight choices:** Headlines use 700 (ExtraBold in Nunito — heavy but
/// not aggressive due to rounded forms). Body uses 400. Labels use 700 for
/// contrast and punch at small sizes.
///
/// **Usage:**
/// ```dart
/// MaterialApp(
///   theme: SwarmTheme.light(),  // applies Nunito automatically
/// )
///
/// // Or directly:
/// Text('Hello', style: SwarmTypography.headlineLarge)
/// ```
abstract final class SwarmTypography {
  // ── Display ───────────────────────────────────────────────────────────────

  /// Display Large — hero screens, splash, marketing moments. 57px / 700.
  static TextStyle get displayLarge => GoogleFonts.nunito(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        height: 1.12,
      );

  /// Display Medium — section heroes, large feature callouts. 45px / 700.
  static TextStyle get displayMedium => GoogleFonts.nunito(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.16,
      );

  /// Display Small — large feature headers. 36px / 600.
  static TextStyle get displaySmall => GoogleFonts.nunito(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.22,
      );

  // ── Headline ──────────────────────────────────────────────────────────────

  /// Headline Large — page titles, screen headers. 32px / 700.
  static TextStyle get headlineLarge => GoogleFonts.nunito(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.25,
      );

  /// Headline Medium — section headers, modal titles. 28px / 700.
  static TextStyle get headlineMedium => GoogleFonts.nunito(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.29,
      );

  /// Headline Small — card titles, list section headers. 24px / 600.
  static TextStyle get headlineSmall => GoogleFonts.nunito(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.33,
      );

  // ── Title ─────────────────────────────────────────────────────────────────

  /// Title Large — app bar titles, prominent labels. 22px / 600.
  static TextStyle get titleLarge => GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.27,
      );

  /// Title Medium — card headers, list item titles, form section titles. 16px / 600.
  static TextStyle get titleMedium => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.5,
      );

  /// Title Small — sub-labels, chip text. 14px / 600.
  static TextStyle get titleSmall => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.43,
      );

  // ── Body ──────────────────────────────────────────────────────────────────

  /// Body Large — primary reading text. 16px / 400.
  static TextStyle get bodyLarge => GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        height: 1.6,
      );

  /// Body Medium — secondary text, descriptions. 14px / 400.
  static TextStyle get bodyMedium => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.5,
      );

  /// Body Small — captions, helper text, metadata. 12px / 400.
  static TextStyle get bodySmall => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.4,
      );

  // ── Label ─────────────────────────────────────────────────────────────────

  /// Label Large — button text, prominent labels. 14px / 700.
  ///
  /// Nunito at 700 has excellent punch at this size. Use for all button labels.
  static TextStyle get labelLarge => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.43,
      );

  /// Label Medium — badge text, tab labels, tags. 12px / 700.
  static TextStyle get labelMedium => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        height: 1.33,
      );

  /// Label Small — overlines, metadata, timestamps. 11px / 600.
  static TextStyle get labelSmall => GoogleFonts.nunito(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        height: 1.45,
      );

  // ── TextTheme factory ──────────────────────────────────────────────────────

  /// Builds a complete Material 3 [TextTheme] with Nunito applied to all roles.
  ///
  /// Use this with [ThemeData.textTheme] — do not call manually.
  static TextTheme get textTheme => GoogleFonts.nunitoTextTheme(
        TextTheme(
          displayLarge: displayLarge,
          displayMedium: displayMedium,
          displaySmall: displaySmall,
          headlineLarge: headlineLarge,
          headlineMedium: headlineMedium,
          headlineSmall: headlineSmall,
          titleLarge: titleLarge,
          titleMedium: titleMedium,
          titleSmall: titleSmall,
          bodyLarge: bodyLarge,
          bodyMedium: bodyMedium,
          bodySmall: bodySmall,
          labelLarge: labelLarge,
          labelMedium: labelMedium,
          labelSmall: labelSmall,
        ),
      );
}
