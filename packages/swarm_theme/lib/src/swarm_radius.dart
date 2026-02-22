import 'package:flutter/material.dart';

/// Swarm Platform border-radius tokens.
///
/// Use these for consistent rounded corners across all widgets.
///
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     borderRadius: SwarmRadius.asMd(),
///   ),
/// )
/// ```
abstract final class SwarmRadius {
  /// Small radius — 4 px.
  static const double sm = 4;

  /// Medium radius — 8 px.
  static const double md = 8;

  /// Large radius — 16 px.
  static const double lg = 16;

  /// Full / pill radius — 999 px (effectively circular for any height).
  static const double full = 999;

  /// Returns [BorderRadius.circular] with [sm].
  static BorderRadius asSm() => BorderRadius.circular(sm);

  /// Returns [BorderRadius.circular] with [md].
  static BorderRadius asMd() => BorderRadius.circular(md);

  /// Returns [BorderRadius.circular] with [lg].
  static BorderRadius asLg() => BorderRadius.circular(lg);

  /// Returns [BorderRadius.circular] with [full].
  static BorderRadius asFull() => BorderRadius.circular(full);

  /// Returns [Radius.circular] with [sm].
  static const Radius radiusSm = Radius.circular(sm);

  /// Returns [Radius.circular] with [md].
  static const Radius radiusMd = Radius.circular(md);

  /// Returns [Radius.circular] with [lg].
  static const Radius radiusLg = Radius.circular(lg);

  /// Returns [Radius.circular] with [full].
  static const Radius radiusFull = Radius.circular(full);
}
