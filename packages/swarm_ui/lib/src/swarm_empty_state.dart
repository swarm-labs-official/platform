import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/src/swarm_button.dart' show SwarmButton;
import 'package:swarm_ui/swarm_ui.dart' show SwarmButton;

/// Swarm Platform empty-state component.
///
/// Displays an empty / zero-data state with an [icon], [title], [subtitle],
/// and an optional [action] button.
///
/// ```dart
/// SwarmEmptyState(
///   icon: Icons.inbox_outlined,
///   title: 'No messages',
///   subtitle: 'You\'re all caught up!',
///   action: SwarmButton(
///     label: 'Compose',
///     onPressed: _openCompose,
///   ),
/// )
/// ```
class SwarmEmptyState extends StatelessWidget {
  /// Creates a [SwarmEmptyState].
  ///
  /// [icon] and [title] are required.
  const SwarmEmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.action,
    this.iconSize = 64,
    this.iconColor,
  });

  /// The icon to display above the title.
  final IconData icon;

  /// Primary empty-state message.
  final String title;

  /// Secondary descriptive text below [title].
  final String? subtitle;

  /// Optional call-to-action widget (typically a [SwarmButton]).
  final Widget? action;

  /// Size of the icon. Defaults to 64.
  final double iconSize;

  /// Color of the icon. Defaults to the scheme's outline color.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIconColor = iconColor ?? theme.colorScheme.outline;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SwarmSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: effectiveIconColor,
            ),
            const SizedBox(height: SwarmSpacing.md),
            Text(
              title,
              style: SwarmTypography.titleMedium.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: SwarmSpacing.xs),
              Text(
                subtitle!,
                style: SwarmTypography.bodyMedium.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: SwarmSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
