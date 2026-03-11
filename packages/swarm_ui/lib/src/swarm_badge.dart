import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/src/swarm_avatar.dart' show SwarmAvatar;
import 'package:swarm_ui/swarm_ui.dart' show SwarmAvatar;

/// Visual variant for [SwarmBadge].
enum SwarmBadgeVariant {
  /// Numeric count badge (e.g. unread messages).
  count,

  /// Solid status dot (e.g. online/offline indicator).
  dot,
}

/// Swarm Platform badge component.
///
/// Provides two variants:
/// - [SwarmBadgeVariant.count] — shows a numeric count.
/// - [SwarmBadgeVariant.dot] — shows a status dot.
///
/// Use [SwarmBadge.positioned] to overlay the badge on another widget
/// (e.g. on a [SwarmAvatar] or icon button).
///
/// ```dart
/// // Count badge
/// SwarmBadge(count: 5)
///
/// // Dot badge (online)
/// SwarmBadge.dot(color: SwarmColors.success)
///
/// // Positioned overlay on an avatar
/// SwarmBadge.positioned(
///   badge: SwarmBadge(count: 3),
///   child: SwarmAvatar(name: 'Vera'),
/// )
/// ```
class SwarmBadge extends StatelessWidget {
  /// Creates a count [SwarmBadge].
  const SwarmBadge({
    required this.count,
    super.key,
    this.color,
    this.maxCount = 99,
  })  : variant = SwarmBadgeVariant.count,
        dotColor = null;

  /// Creates a dot [SwarmBadge] — internal named constructor.
  const SwarmBadge._dot({
    required Color this.dotColor,
    super.key,
  })  : variant = SwarmBadgeVariant.dot,
        count = 0,
        color = null,
        maxCount = 0;

  /// Creates a solid status dot badge.
  factory SwarmBadge.dot({Key? key, Color? color}) => SwarmBadge._dot(
        key: key,
        dotColor: color ?? SwarmColors.success,
      );

  /// Overlays [badge] on [child] at the top-right corner.
  ///
  /// [child] is the widget to badge (e.g. an icon or avatar).
  /// [badge] is the [SwarmBadge] to display.
  /// [offset] adjusts the badge position from the top-right corner.
  // ignore: prefer_constructors_over_static_methods
  static Widget positioned({
    required Widget child,
    required SwarmBadge badge,
    Key? key,
    Offset offset = Offset.zero,
  }) {
    return Stack(
      key: key,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: offset.dy - 4,
          right: offset.dx - 4,
          child: badge,
        ),
      ],
    );
  }

  /// The variant — [SwarmBadgeVariant.count] or [SwarmBadgeVariant.dot].
  final SwarmBadgeVariant variant;

  /// Numeric count to display. Values > [maxCount] are shown as "[maxCount]+".
  final int count;

  /// Maximum count to show before truncating. Defaults to 99.
  final int maxCount;

  /// Background color for the count badge. Defaults to the primary color.
  final Color? color;

  /// Color of the dot badge.
  final Color? dotColor;

  String get _label {
    if (count > maxCount) return '$maxCount+';
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    if (variant == SwarmBadgeVariant.dot) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: dotColor ?? SwarmColors.success,
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).colorScheme.surface,
            width: 1.5,
          ),
        ),
      );
    }

    final badgeColor = color ?? Theme.of(context).colorScheme.primary;

    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: SwarmRadius.asFull(),
      ),
      child: Center(
        child: Text(
          _label,
          style: SwarmTypography.labelSmall.copyWith(
            color: Colors.white,
            height: 1,
          ),
        ),
      ),
    );
  }
}
