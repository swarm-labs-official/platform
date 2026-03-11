import 'package:flutter/material.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

import 'package:swarm_monetization/src/domain/premium_feature.dart';

/// Full-screen paywall shown when a user tries to access a
/// [PremiumFeature] without an active entitlement.
///
/// Displays the feature's [PremiumFeature.displayName] and
/// [PremiumFeature.displayDescription] with an upgrade call-to-action.
///
/// ```dart
/// Navigator.of(context).push(
///   MaterialPageRoute<void>(
///     builder: (_) => PaywallScreen(
///       feature: PremiumFeature.aiFeatures,
///       source: 'home_banner',
///       onUpgrade: _launchPurchaseFlow,
///     ),
///   ),
/// );
/// ```
class PaywallScreen extends StatelessWidget {
  /// Creates a [PaywallScreen] for the given [feature].
  const PaywallScreen({
    required this.feature,
    super.key,
    this.source,
    this.onUpgrade,
    this.onDismiss,
  });

  /// The feature being gated.
  final PremiumFeature feature;

  /// Optional analytics source string (e.g. `'export_button'`).
  final String? source;

  /// Called when the user taps the Upgrade button.
  final VoidCallback? onUpgrade;

  /// Called when the user taps the dismiss / "maybe later" button.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade'),
        leading: onDismiss != null
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: onDismiss,
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.all(SwarmSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(
              Icons.workspace_premium_rounded,
              size: 80,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: SwarmSpacing.lg),
            Text(
              feature.displayName,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SwarmSpacing.sm),
            Text(
              feature.displayDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            SwarmButton(
              label: 'Upgrade to Premium',
              onPressed: onUpgrade,
              size: SwarmButtonSize.lg,
              fullWidth: true,
            ),
            const SizedBox(height: SwarmSpacing.sm),
            SwarmButton(
              label: 'Maybe later',
              onPressed: onDismiss,
              variant: SwarmButtonVariant.ghost,
              size: SwarmButtonSize.md,
              fullWidth: true,
            ),
            const SizedBox(height: SwarmSpacing.lg),
          ],
        ),
      ),
    );
  }
}
