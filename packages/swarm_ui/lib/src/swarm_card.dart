import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Padding size variant for [SwarmCard].
enum SwarmCardPadding {
  /// No inner padding.
  none,

  /// Small inner padding — [SwarmSpacing.sm] on all sides.
  sm,

  /// Medium inner padding — [SwarmSpacing.md] on all sides (default).
  md,

  /// Large inner padding — [SwarmSpacing.lg] on all sides.
  lg,
}

/// Swarm Platform card component.
///
/// A surface container with optional [header], [footer], configurable
/// [padding], and an optional [onTap] callback to make it interactive.
///
/// ```dart
/// SwarmCard(
///   padding: SwarmCardPadding.md,
///   header: Text('Title'),
///   child: Text('Card content'),
///   onTap: () => doSomething(),
/// )
/// ```
class SwarmCard extends StatelessWidget {
  /// Creates a [SwarmCard].
  ///
  /// [child] is required.
  const SwarmCard({
    required this.child,
    super.key,
    this.header,
    this.footer,
    this.padding = SwarmCardPadding.md,
    this.onTap,
    this.elevation = 0,
  });

  /// The main content of the card.
  final Widget child;

  /// Optional widget shown above [child] with a divider.
  final Widget? header;

  /// Optional widget shown below [child] with a divider.
  final Widget? footer;

  /// Inner padding for [child]. Defaults to [SwarmCardPadding.md].
  final SwarmCardPadding padding;

  /// If non-null, the card is wrapped in an [InkWell] with this callback.
  final VoidCallback? onTap;

  /// Card elevation. Defaults to 0 (flat, border-only).
  final double elevation;

  EdgeInsets get _contentPadding => switch (padding) {
        SwarmCardPadding.none => EdgeInsets.zero,
        SwarmCardPadding.sm =>
          const EdgeInsets.all(SwarmSpacing.sm),
        SwarmCardPadding.md =>
          const EdgeInsets.all(SwarmSpacing.md),
        SwarmCardPadding.lg =>
          const EdgeInsets.all(SwarmSpacing.lg),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surface;
    final borderRadius = SwarmRadius.asMd();

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SwarmSpacing.md,
              vertical: SwarmSpacing.sm,
            ),
            child: header,
          ),
          const Divider(height: 1),
        ],
        Padding(
          padding: _contentPadding,
          child: child,
        ),
        if (footer != null) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SwarmSpacing.md,
              vertical: SwarmSpacing.sm,
            ),
            child: footer,
          ),
        ],
      ],
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: content,
      );
    }

    return Card(
      elevation: elevation,
      color: cardColor,
      shape: theme.cardTheme.shape,
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
