import 'package:flutter/material.dart';

/// Swarm Platform elevation shadow tokens.
///
/// Use these for consistent shadow / elevation styling across all components.
///
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     boxShadow: SwarmShadows.md,
///   ),
/// )
/// ```
abstract final class SwarmShadows {
  static const Color _shadowColor = Color(0x1A000000);
  static const Color _shadowColorStrong = Color(0x26000000);

  /// Small elevation shadow — subtle lift for cards and chips.
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: _shadowColor,
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: _shadowColor,
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  /// Medium elevation shadow — standard for modals and dropdowns.
  static const List<BoxShadow> md = [
    BoxShadow(
      color: _shadowColor,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: _shadowColor,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  /// Large elevation shadow — prominent for bottom sheets and dialogs.
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: _shadowColorStrong,
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: _shadowColor,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];
}
