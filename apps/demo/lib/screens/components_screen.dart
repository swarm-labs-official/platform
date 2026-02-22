import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

/// Interactive demo of every Swarm Platform UI component.
///
/// Each section is collapsible and shows every documented variant / state so
/// that App Teams can immediately see what the platform provides.
class ComponentsScreen extends StatefulWidget {
  /// Creates the [ComponentsScreen].
  const ComponentsScreen({super.key});

  @override
  State<ComponentsScreen> createState() => _ComponentsScreenState();
}

class _ComponentsScreenState extends State<ComponentsScreen> {
  // ── Button state ───────────────────────────────────────────────────────────
  bool _buttonLoading = false;

  Future<void> _simulateLoading() async {
    setState(() => _buttonLoading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _buttonLoading = false);
  }

  // ── TextField controllers ──────────────────────────────────────────────────
  final _textController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;

  void _validateEmail(String value) {
    setState(() {
      _emailError = value.contains('@') ? null : 'Please enter a valid email';
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Components'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
            tooltip: 'Search components',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: SwarmSpacing.sm),
        children: [
          _ComponentSection(
            title: 'SwarmButton',
            children: [
              _DemoRow(label: 'Primary', child: _buildPrimaryButtons()),
              _DemoRow(label: 'Secondary', child: _buildSecondaryButtons()),
              _DemoRow(label: 'Destructive', child: _buildDestructiveButtons()),
              _DemoRow(label: 'Ghost', child: _buildGhostButtons()),
              _DemoRow(label: 'Sizes', child: _buildSizedButtons()),
              _DemoRow(label: 'States', child: _buildStateButtons()),
              _DemoRow(
                label: 'Full Width',
                child: SwarmButton(
                  label: 'Full Width Primary',
                  onPressed: () {},
                  fullWidth: true,
                ),
              ),
              _DemoRow(
                label: 'With Icons',
                child: _buildIconButtons(),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmTextField',
            children: [
              _DemoRow(
                label: 'Default',
                child: SwarmTextField(
                  label: 'Username',
                  hint: 'Enter your username',
                  controller: _textController,
                ),
              ),
              _DemoRow(
                label: 'With validation',
                child: SwarmTextField(
                  label: 'Email',
                  hint: 'you@example.com',
                  errorText: _emailError,
                  helperText: 'We will never share your email',
                  keyboardType: TextInputType.emailAddress,
                  onChanged: _validateEmail,
                  prefixIcon: const Icon(Icons.email_outlined, size: 18),
                ),
              ),
              _DemoRow(
                label: 'Password',
                child: SwarmTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                ),
              ),
              _DemoRow(
                label: 'Disabled',
                child: const SwarmTextField(
                  label: 'Disabled field',
                  hint: 'Cannot edit this',
                  enabled: false,
                ),
              ),
              _DemoRow(
                label: 'Error state',
                child: const SwarmTextField(
                  label: 'Card number',
                  hint: '1234 5678 9012 3456',
                  errorText: 'Card number is invalid',
                  prefixIcon: Icon(Icons.credit_card, size: 18),
                ),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmCard',
            children: [
              _DemoRow(
                label: 'Default',
                child: const SwarmCard(
                  child: Text('Simple card with default padding'),
                ),
              ),
              _DemoRow(
                label: 'With header & footer',
                child: SwarmCard(
                  header: Row(
                    children: [
                      const Icon(Icons.star_outline, size: 16),
                      const SizedBox(width: SwarmSpacing.xs),
                      Text(
                        'Featured',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  footer: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SwarmButton(
                        label: 'Dismiss',
                        variant: SwarmButtonVariant.ghost,
                        size: SwarmButtonSize.sm,
                        onPressed: () {},
                      ),
                      const SizedBox(width: SwarmSpacing.xs),
                      SwarmButton(
                        label: 'Learn more',
                        size: SwarmButtonSize.sm,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const Text(
                    'Cards can have headers and footers with dividers. '
                    'Use the footer slot for action buttons.',
                  ),
                ),
              ),
              _DemoRow(
                label: 'Tappable',
                child: SwarmCard(
                  onTap: () => _showSnack(context, 'Card tapped!'),
                  child: Row(
                    children: [
                      const Icon(Icons.touch_app_outlined),
                      const SizedBox(width: SwarmSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tappable card',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              'Tap anywhere on the card',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              _DemoRow(
                label: 'Padding variants',
                child: Column(
                  children: [
                    SwarmCard(
                      padding: SwarmCardPadding.sm,
                      child: Text(
                        'Small padding (8px)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: SwarmSpacing.sm),
                    SwarmCard(
                      padding: SwarmCardPadding.lg,
                      child: Text(
                        'Large padding (24px)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmAvatar',
            children: [
              _DemoRow(
                label: 'Sizes',
                child: Wrap(
                  spacing: SwarmSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: SwarmAvatarSize.values.map((size) {
                    return Column(
                      children: [
                        SwarmAvatar(name: 'Vera Architect', size: size),
                        const SizedBox(height: SwarmSpacing.xs),
                        Text(
                          size.name,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              _DemoRow(
                label: 'Initials fallback',
                child: Wrap(
                  spacing: SwarmSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: const [
                    SwarmAvatar(name: 'Cole DevOps'),
                    SwarmAvatar(name: 'Finn'),
                    SwarmAvatar(name: 'Raye'),
                    SwarmAvatar(name: 'Zara Tester'),
                    SwarmAvatar(name: 'Sam PO'),
                  ],
                ),
              ),
              _DemoRow(
                label: 'Broken image → fallback',
                child: const SwarmAvatar(
                  imageUrl: 'https://example.com/nonexistent.jpg',
                  name: 'Broken Image',
                  size: SwarmAvatarSize.lg,
                ),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmBadge',
            children: [
              _DemoRow(
                label: 'Count variants',
                child: Wrap(
                  spacing: SwarmSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: const [
                    SwarmBadge(count: 1),
                    SwarmBadge(count: 9),
                    SwarmBadge(count: 42),
                    SwarmBadge(count: 100, maxCount: 99),
                    SwarmBadge(count: 999, maxCount: 99),
                  ],
                ),
              ),
              _DemoRow(
                label: 'Dot status indicators',
                child: Wrap(
                  spacing: SwarmSpacing.lg,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _StatusDot(
                      label: 'Online',
                      color: SwarmColors.success,
                    ),
                    _StatusDot(
                      label: 'Away',
                      color: SwarmColors.warning,
                    ),
                    _StatusDot(
                      label: 'Busy',
                      color: SwarmColors.error,
                    ),
                    _StatusDot(
                      label: 'Offline',
                      color: SwarmColors.neutral400,
                    ),
                  ],
                ),
              ),
              _DemoRow(
                label: 'Positioned on avatar',
                child: Wrap(
                  spacing: SwarmSpacing.lg,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SwarmBadge.positioned(
                      badge: const SwarmBadge(count: 3),
                      child: const SwarmAvatar(name: 'Vera Architect'),
                    ),
                    SwarmBadge.positioned(
                      badge: SwarmBadge.dot(color: SwarmColors.success),
                      child: const SwarmAvatar(name: 'Cole DevOps'),
                    ),
                    SwarmBadge.positioned(
                      badge: const SwarmBadge(count: 99, maxCount: 99),
                      child: const Icon(Icons.notifications_outlined, size: 32),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmEmptyState',
            children: [
              _DemoRow(
                label: 'No action',
                child: SwarmEmptyState(
                  icon: Icons.search_off,
                  title: 'No results found',
                  subtitle:
                      'Try adjusting your search or filters to find what you\'re looking for.',
                ),
              ),
              _DemoRow(
                label: 'With action',
                child: SwarmEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Your inbox is empty',
                  subtitle: 'When you receive messages, they\'ll appear here.',
                  action: SwarmButton(
                    label: 'Compose message',
                    leadingIcon: const Icon(Icons.edit_outlined, size: 16),
                    onPressed: () => _showSnack(context, 'Compose tapped'),
                  ),
                ),
              ),
            ],
          ),
          _ComponentSection(
            title: 'SwarmLoadingIndicator',
            children: [
              _DemoRow(
                label: 'Inline',
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SwarmLoadingIndicator(),
                    SizedBox(width: SwarmSpacing.md),
                    SwarmLoadingIndicator(size: 48, strokeWidth: 4),
                    SizedBox(width: SwarmSpacing.md),
                    SwarmLoadingIndicator(size: 64, strokeWidth: 5),
                  ],
                ),
              ),
              _DemoRow(
                label: 'With label',
                child: const SwarmLoadingIndicator(
                  label: 'Fetching data…',
                ),
              ),
              _DemoRow(
                label: 'Custom color',
                child: SwarmLoadingIndicator(
                  color: SwarmColors.success,
                  label: 'Saving…',
                ),
              ),
            ],
          ),
          const SizedBox(height: SwarmSpacing.xxl),
        ],
      ),
    );
  }

  // ── Button builder helpers ─────────────────────────────────────────────────

  Widget _buildPrimaryButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        SwarmButton(label: 'Default', onPressed: () {}),
        const SwarmButton(label: 'Disabled', onPressed: null),
        SwarmButton(
          label: 'Loading',
          onPressed: _simulateLoading,
          loading: _buttonLoading,
        ),
      ],
    );
  }

  Widget _buildSecondaryButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        SwarmButton(
          label: 'Default',
          variant: SwarmButtonVariant.secondary,
          onPressed: () {},
        ),
        const SwarmButton(
          label: 'Disabled',
          variant: SwarmButtonVariant.secondary,
          onPressed: null,
        ),
      ],
    );
  }

  Widget _buildDestructiveButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        SwarmButton(
          label: 'Delete account',
          variant: SwarmButtonVariant.destructive,
          leadingIcon: const Icon(Icons.delete_outline, size: 16),
          onPressed: () => _showSnack(context, 'Destructive action!'),
        ),
        const SwarmButton(
          label: 'Disabled',
          variant: SwarmButtonVariant.destructive,
          onPressed: null,
        ),
      ],
    );
  }

  Widget _buildGhostButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        SwarmButton(
          label: 'Default',
          variant: SwarmButtonVariant.ghost,
          onPressed: () {},
        ),
        const SwarmButton(
          label: 'Disabled',
          variant: SwarmButtonVariant.ghost,
          onPressed: null,
        ),
      ],
    );
  }

  Widget _buildSizedButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SwarmButton(
          label: 'Small',
          size: SwarmButtonSize.sm,
          onPressed: () {},
        ),
        SwarmButton(
          label: 'Medium',
          onPressed: () {},
        ),
        SwarmButton(
          label: 'Large',
          size: SwarmButtonSize.lg,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildStateButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        const SwarmButton(label: 'null onPressed', onPressed: null),
        const SwarmButton(
          label: 'disabled: true',
          disabled: true,
          onPressed: null,
        ),
      ],
    );
  }

  Widget _buildIconButtons() {
    return Wrap(
      spacing: SwarmSpacing.sm,
      runSpacing: SwarmSpacing.sm,
      children: [
        SwarmButton(
          label: 'Upload',
          leadingIcon: const Icon(Icons.upload_outlined, size: 16),
          onPressed: () {},
        ),
        SwarmButton(
          label: 'Next',
          trailingIcon: const Icon(Icons.arrow_forward, size: 16),
          variant: SwarmButtonVariant.secondary,
          onPressed: () {},
        ),
      ],
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ── Support widgets ──────────────────────────────────────────────────────────

/// Section container with a title and collapsible body.
class _ComponentSection extends StatefulWidget {
  const _ComponentSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  State<_ComponentSection> createState() => _ComponentSectionState();
}

class _ComponentSectionState extends State<_ComponentSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SwarmSpacing.md,
              vertical: SwarmSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(bottom: SwarmSpacing.lg),
            child: Column(children: widget.children),
          ),
      ],
    );
  }
}

/// Labelled demo row with a top-aligned label and the child widget.
class _DemoRow extends StatelessWidget {
  const _DemoRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SwarmSpacing.md,
        vertical: SwarmSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: SwarmSpacing.sm),
          child,
        ],
      ),
    );
  }
}

/// Small inline status dot + label widget used in the badge demo.
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwarmBadge.dot(color: color),
        const SizedBox(width: SwarmSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
