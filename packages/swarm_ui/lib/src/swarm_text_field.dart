import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';

/// Swarm Platform text field component.
///
/// Wraps Flutter's [TextFormField] with Swarm design tokens and adds:
/// - [label] above the field
/// - [hint] placeholder text
/// - [errorText] error message shown below
/// - [helperText] helper text shown below (when no error)
/// - [obscureText] password mode with a toggle button
/// - [prefixIcon] and [suffixIcon] slots
///
/// ```dart
/// SwarmTextField(
///   label: 'Email',
///   hint: 'you@example.com',
///   controller: _emailController,
///   keyboardType: TextInputType.emailAddress,
/// )
/// ```
class SwarmTextField extends StatefulWidget {
  /// Creates a [SwarmTextField].
  const SwarmTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.autofocus = false,
  });

  /// Label displayed above the field.
  final String? label;

  /// Placeholder text displayed when the field is empty.
  final String? hint;

  /// Helper text displayed below the field when there is no error.
  final String? helperText;

  /// Error message displayed below the field. Overrides [helperText].
  final String? errorText;

  /// Controls the text being edited.
  final TextEditingController? controller;

  /// Controls focus for this field.
  final FocusNode? focusNode;

  /// Keyboard type to use.
  final TextInputType? keyboardType;

  /// Action button on the keyboard.
  final TextInputAction? textInputAction;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// When `true`, hides the text and shows a visibility toggle button.
  final bool obscureText;

  /// When `false`, the field is read-only and visually dimmed.
  final bool enabled;

  /// When `true`, the field is read-only but not dimmed.
  final bool readOnly;

  /// Maximum number of lines. Use `null` for unlimited.
  final int? maxLines;

  /// Icon widget shown at the start of the field.
  final Widget? prefixIcon;

  /// Icon widget shown at the end of the field (overridden by password toggle
  /// when [obscureText] is `true`).
  final Widget? suffixIcon;

  /// Whether to focus this field automatically.
  final bool autofocus;

  @override
  State<SwarmTextField> createState() => _SwarmTextFieldState();
}

class _SwarmTextFieldState extends State<SwarmTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  void _toggleObscured() => setState(() => _obscured = !_obscured);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: SwarmTypography.labelMedium.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: SwarmSpacing.xs),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          obscureText: _obscured,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: _obscured ? 1 : widget.maxLines,
          autofocus: widget.autofocus,
          style: SwarmTypography.bodyMedium.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            helperText: widget.helperText,
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscured ? Icons.visibility_off : Icons.visibility,
                      size: 20,
                    ),
                    onPressed: _toggleObscured,
                    tooltip: _obscured ? 'Show password' : 'Hide password',
                  )
                : widget.suffixIcon,
          ),
        ),
      ],
    );
  }
}
