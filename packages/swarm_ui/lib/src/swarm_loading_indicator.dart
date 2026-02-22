import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Swarm Platform loading indicator.
///
/// A [CircularProgressIndicator] branded with the Swarm primary color.
/// Optionally shows a [label] below the spinner.
///
/// ```dart
/// // Inline
/// const SwarmLoadingIndicator()
///
/// // Full-screen overlay
/// SwarmLoadingIndicator.fullScreen(label: 'Loading…')
/// ```
class SwarmLoadingIndicator extends StatelessWidget {
  /// Creates a [SwarmLoadingIndicator].
  const SwarmLoadingIndicator({
    super.key,
    this.size = 32,
    this.strokeWidth = 3,
    this.color,
    this.label,
  }) : _fullScreen = false;

  const SwarmLoadingIndicator._full({
    this.size = 48,
    this.strokeWidth = 4,
    this.color,
    this.label,
  }) : _fullScreen = true;

  /// Creates a full-screen centered loading overlay.
  ///
  /// Fills the available space and centers the indicator + optional [label].
  static Widget fullScreen({
    Key? key,
    String? label,
    Color? color,
  }) =>
      SwarmLoadingIndicator._full(
        color: color,
        label: label,
      );

  /// Diameter of the spinner. Defaults to 32.
  final double size;

  /// Stroke width of the spinner. Defaults to 3.
  final double strokeWidth;

  /// Color override. Defaults to the theme's primary color.
  final Color? color;

  /// Optional label displayed below the spinner.
  final String? label;

  final bool _fullScreen;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;

    Widget indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
      ),
    );

    if (label != null) {
      indicator = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: SwarmSpacing.sm),
          Text(
            label!,
            style: SwarmTypography.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    if (_fullScreen) {
      return Center(child: indicator);
    }

    return indicator;
  }
}
