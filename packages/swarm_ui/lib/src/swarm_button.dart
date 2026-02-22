import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Visual style variant for [SwarmButton].
enum SwarmButtonVariant {
  /// Filled with the primary brand color.
  primary,

  /// Outlined with primary color — less prominent.
  secondary,

  /// Filled with the error color — for irreversible actions.
  destructive,

  /// No background or border — lowest visual weight.
  ghost,
}

/// Size of a [SwarmButton].
enum SwarmButtonSize {
  /// Small — 32 px height.
  sm,

  /// Medium — 44 px height (default).
  md,

  /// Large — 56 px height.
  lg,
}

/// Swarm Platform button component.
///
/// Supports four [variant]s (primary, secondary, destructive, ghost),
/// three [size]s, a [loading] state, [disabled] state, and a [fullWidth] flag.
///
/// ```dart
/// SwarmButton(
///   label: 'Sign in',
///   onPressed: _handleSignIn,
///   variant: SwarmButtonVariant.primary,
///   size: SwarmButtonSize.lg,
///   fullWidth: true,
/// )
/// ```
class SwarmButton extends StatelessWidget {
  /// Creates a [SwarmButton].
  ///
  /// [label] is required.
  /// [onPressed] — tap callback; pass `null` to disable (equivalent to
  ///   [disabled] = true).
  const SwarmButton({
    required this.label,
    super.key,
    this.onPressed,
    this.variant = SwarmButtonVariant.primary,
    this.size = SwarmButtonSize.md,
    this.loading = false,
    this.disabled = false,
    this.fullWidth = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  /// Button label text.
  final String label;

  /// Callback fired when the button is tapped.
  ///
  /// Passing `null` renders the button in a disabled state.
  final VoidCallback? onPressed;

  /// Visual variant. Defaults to [SwarmButtonVariant.primary].
  final SwarmButtonVariant variant;

  /// Size. Defaults to [SwarmButtonSize.md].
  final SwarmButtonSize size;

  /// When `true`, replaces the label with a loading indicator.
  final bool loading;

  /// When `true`, the button ignores taps.
  final bool disabled;

  /// When `true`, the button expands to fill available horizontal space.
  final bool fullWidth;

  /// Optional icon shown before the label.
  final Widget? leadingIcon;

  /// Optional icon shown after the label.
  final Widget? trailingIcon;

  bool get _isDisabled => disabled || loading || onPressed == null;

  double get _height => switch (size) {
        SwarmButtonSize.sm => 32,
        SwarmButtonSize.md => 44,
        SwarmButtonSize.lg => 56,
      };

  double get _fontSize => switch (size) {
        SwarmButtonSize.sm => 12,
        SwarmButtonSize.md => 14,
        SwarmButtonSize.lg => 16,
      };

  double get _iconSize => switch (size) {
        SwarmButtonSize.sm => 14,
        SwarmButtonSize.md => 16,
        SwarmButtonSize.lg => 20,
      };

  EdgeInsets get _padding => switch (size) {
        SwarmButtonSize.sm =>
          const EdgeInsets.symmetric(horizontal: SwarmSpacing.sm),
        SwarmButtonSize.md =>
          const EdgeInsets.symmetric(horizontal: SwarmSpacing.md),
        SwarmButtonSize.lg =>
          const EdgeInsets.symmetric(horizontal: SwarmSpacing.lg),
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final button = _buildButton(context, colorScheme);
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildButton(BuildContext context, ColorScheme colorScheme) {
    return switch (variant) {
      SwarmButtonVariant.primary => _ElevatedSwarmButton(
          label: label,
          onPressed: _isDisabled ? null : onPressed,
          height: _height,
          fontSize: _fontSize,
          iconSize: _iconSize,
          padding: _padding,
          loading: loading,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      SwarmButtonVariant.destructive => _ElevatedSwarmButton(
          label: label,
          onPressed: _isDisabled ? null : onPressed,
          height: _height,
          fontSize: _fontSize,
          iconSize: _iconSize,
          padding: _padding,
          loading: loading,
          backgroundColor: SwarmColors.error,
          foregroundColor: Colors.white,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      SwarmButtonVariant.secondary => _OutlinedSwarmButton(
          label: label,
          onPressed: _isDisabled ? null : onPressed,
          height: _height,
          fontSize: _fontSize,
          iconSize: _iconSize,
          padding: _padding,
          loading: loading,
          color: colorScheme.primary,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      SwarmButtonVariant.ghost => _GhostSwarmButton(
          label: label,
          onPressed: _isDisabled ? null : onPressed,
          height: _height,
          fontSize: _fontSize,
          iconSize: _iconSize,
          padding: _padding,
          loading: loading,
          color: colorScheme.primary,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal button implementations
// ─────────────────────────────────────────────────────────────────────────────

class _ElevatedSwarmButton extends StatelessWidget {
  const _ElevatedSwarmButton({
    required this.label,
    required this.onPressed,
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.padding,
    required this.loading,
    required this.backgroundColor,
    required this.foregroundColor,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final double iconSize;
  final EdgeInsets padding;
  final bool loading;
  final Color backgroundColor;
  final Color foregroundColor;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: backgroundColor.withAlpha(100),
          disabledForegroundColor: foregroundColor.withAlpha(100),
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asMd(),
          ),
          elevation: 0,
        ),
        child: _ButtonContent(
          label: label,
          loading: loading,
          fontSize: fontSize,
          iconSize: iconSize,
          color: foregroundColor,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      ),
    );
  }
}

class _OutlinedSwarmButton extends StatelessWidget {
  const _OutlinedSwarmButton({
    required this.label,
    required this.onPressed,
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.padding,
    required this.loading,
    required this.color,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final double iconSize;
  final EdgeInsets padding;
  final bool loading;
  final Color color;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: color.withAlpha(100),
          side: BorderSide(color: color),
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asMd(),
          ),
        ),
        child: _ButtonContent(
          label: label,
          loading: loading,
          fontSize: fontSize,
          iconSize: iconSize,
          color: color,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      ),
    );
  }
}

class _GhostSwarmButton extends StatelessWidget {
  const _GhostSwarmButton({
    required this.label,
    required this.onPressed,
    required this.height,
    required this.fontSize,
    required this.iconSize,
    required this.padding,
    required this.loading,
    required this.color,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double fontSize;
  final double iconSize;
  final EdgeInsets padding;
  final bool loading;
  final Color color;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: color.withAlpha(100),
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: SwarmRadius.asMd(),
          ),
        ),
        child: _ButtonContent(
          label: label,
          loading: loading,
          fontSize: fontSize,
          iconSize: iconSize,
          color: color,
          leadingIcon: leadingIcon,
          trailingIcon: trailingIcon,
        ),
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.loading,
    required this.fontSize,
    required this.iconSize,
    required this.color,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final bool loading;
  final double fontSize;
  final double iconSize;
  final Color color;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: leadingIcon,
          ),
          const SizedBox(width: SwarmSpacing.xs),
        ],
        Text(
          label,
          style: SwarmTypography.labelLarge.copyWith(fontSize: fontSize),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: SwarmSpacing.xs),
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: trailingIcon,
          ),
        ],
      ],
    );
  }
}
