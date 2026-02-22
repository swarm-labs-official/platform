import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Size variants for [SwarmAvatar].
enum SwarmAvatarSize {
  /// Extra-small — 24 px diameter.
  xs,

  /// Small — 32 px diameter.
  sm,

  /// Medium — 40 px diameter (default).
  md,

  /// Large — 56 px diameter.
  lg,

  /// Extra-large — 80 px diameter.
  xl,
}

/// Swarm Platform avatar component.
///
/// Displays a circular avatar from an image URL or falls back to the user's
/// initials on a colored background when the image is unavailable.
///
/// ```dart
/// // With image URL
/// SwarmAvatar(
///   imageUrl: user.avatarUrl,
///   name: user.fullName,
///   size: SwarmAvatarSize.lg,
/// )
///
/// // Initials only
/// SwarmAvatar(name: 'Vera Architect')
/// ```
class SwarmAvatar extends StatelessWidget {
  /// Creates a [SwarmAvatar].
  const SwarmAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = SwarmAvatarSize.md,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// URL of the avatar image. Falls back to initials when `null` or on error.
  final String? imageUrl;

  /// Used to derive initials when [imageUrl] is null or fails to load.
  final String? name;

  /// Avatar size. Defaults to [SwarmAvatarSize.md].
  final SwarmAvatarSize size;

  /// Override background color for the initials fallback.
  final Color? backgroundColor;

  /// Override text / icon color for the initials fallback.
  final Color? foregroundColor;

  double get _diameter => switch (size) {
        SwarmAvatarSize.xs => 24,
        SwarmAvatarSize.sm => 32,
        SwarmAvatarSize.md => 40,
        SwarmAvatarSize.lg => 56,
        SwarmAvatarSize.xl => 80,
      };

  double get _fontSize => switch (size) {
        SwarmAvatarSize.xs => 8,
        SwarmAvatarSize.sm => 12,
        SwarmAvatarSize.md => 16,
        SwarmAvatarSize.lg => 22,
        SwarmAvatarSize.xl => 32,
      };

  String get _initials {
    if (name == null || name!.trim().isEmpty) return '?';
    final parts = name!.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Color _bgColor(BuildContext context) =>
      backgroundColor ?? Theme.of(context).colorScheme.primaryContainer;

  Color _fgColor(BuildContext context) =>
      foregroundColor ?? Theme.of(context).colorScheme.onPrimaryContainer;

  @override
  Widget build(BuildContext context) {
    final d = _diameter;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: d,
          height: d,
          child: Image.network(
            imageUrl!,
            width: d,
            height: d,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _InitialsAvatar(
              diameter: d,
              initials: _initials,
              fontSize: _fontSize,
              backgroundColor: _bgColor(context),
              foregroundColor: _fgColor(context),
            ),
          ),
        ),
      );
    }

    return _InitialsAvatar(
      diameter: d,
      initials: _initials,
      fontSize: _fontSize,
      backgroundColor: _bgColor(context),
      foregroundColor: _fgColor(context),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.diameter,
    required this.initials,
    required this.fontSize,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final double diameter;
  final String initials;
  final double fontSize;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: SwarmTypography.labelMedium.copyWith(
          fontSize: fontSize,
          color: foregroundColor,
          height: 1,
        ),
      ),
    );
  }
}
