/// Swarm Platform spacing scale.
///
/// Use these constants for all padding, margin, and gap values to ensure
/// visual consistency across the platform.
///
/// ```dart
/// Padding(
///   padding: EdgeInsets.all(SwarmSpacing.md),
/// )
/// ```
abstract final class SwarmSpacing {
  /// Extra-small — 4 px.
  static const double xs = 4;

  /// Small — 8 px.
  static const double sm = 8;

  /// Medium — 16 px.
  static const double md = 16;

  /// Large — 24 px.
  static const double lg = 24;

  /// Extra-large — 32 px.
  static const double xl = 32;

  /// Double extra-large — 48 px.
  static const double xxl = 48;
}
