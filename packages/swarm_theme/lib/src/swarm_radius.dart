import 'package:flutter/material.dart';

/// Swarm Platform border-radius tokens.
///
/// ## Design rationale (Noa, Platform Designer)
///
/// Previous values (4/8/16/999) were too sharp for the Swarm personality.
/// Swarm is rounded, friendly, and modern — not flat and angular.
///
/// Updated values: 8/12/20/999. Every surface is now noticeably rounded.
/// Buttons use [full] (pill shape). Cards and inputs use [md]. Modals use [lg].
///
/// ```dart
/// // Card
/// Container(decoration: BoxDecoration(borderRadius: SwarmRadius.asMd()))
///
/// // Pill button
/// RoundedRectangleBorder(borderRadius: SwarmRadius.asFull())
///
/// // Modal / bottom sheet
/// RoundedRectangleBorder(borderRadius: BorderRadius.vertical(
///   top: SwarmRadius.radiusLg,
/// ))
/// ```
abstract final class SwarmRadius {
  /// Small radius — **8px**. Compact chips, small inputs, tag badges.
  static const double sm = 8;

  /// Medium radius — **12px**. Cards, standard buttons, text fields.
  ///
  /// This is the most-used radius in the system.
  static const double md = 12;

  /// Large radius — **20px**. Modals, bottom sheets, large cards.
  static const double lg = 20;

  /// Full / pill radius — **999px**.
  ///
  /// Use for: primary buttons, floating action buttons, avatar containers,
  /// count badges, status indicators. Creates a true pill shape on any height.
  static const double full = 999;

  // ── BorderRadius helpers ───────────────────────────────────────────────────

  /// Returns [BorderRadius.circular] with [sm] (8px).
  static BorderRadius asSm() => BorderRadius.circular(sm);

  /// Returns [BorderRadius.circular] with [md] (12px).
  static BorderRadius asMd() => BorderRadius.circular(md);

  /// Returns [BorderRadius.circular] with [lg] (20px).
  static BorderRadius asLg() => BorderRadius.circular(lg);

  /// Returns [BorderRadius.circular] with [full] (999px) — pill shape.
  static BorderRadius asFull() => BorderRadius.circular(full);

  /// Returns [BorderRadius.vertical] with [top: lg] — for bottom sheets.
  ///
  /// ```dart
  /// showModalBottomSheet(
  ///   shape: const RoundedRectangleBorder(
  ///     borderRadius: SwarmRadius.topLg,
  ///   ),
  ///   ...
  /// )
  /// ```
  static const BorderRadius topLg = BorderRadius.vertical(
    top: Radius.circular(lg),
  );

  // ── Radius constants ───────────────────────────────────────────────────────

  /// [Radius.circular] with [sm] (8px).
  static const Radius radiusSm = Radius.circular(sm);

  /// [Radius.circular] with [md] (12px).
  static const Radius radiusMd = Radius.circular(md);

  /// [Radius.circular] with [lg] (20px).
  static const Radius radiusLg = Radius.circular(lg);

  /// [Radius.circular] with [full] (999px).
  static const Radius radiusFull = Radius.circular(full);
}
