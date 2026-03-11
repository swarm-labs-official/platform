import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swarm_ui/swarm_ui.dart';

import 'package:swarm_monetization/src/domain/premium_feature.dart';
import 'package:swarm_monetization/src/presentation/paywall_screen.dart';
import 'package:swarm_monetization/src/providers/monetization_providers.dart';

/// Widget that gates [child] behind a [PremiumFeature] entitlement check.
///
/// Reads [entitlementsProvider] to determine whether the current user can
/// access the feature. Shows [child] on access granted, [PaywallScreen] on
/// access denied, and [SwarmLoadingIndicator] while loading.
///
/// Fails **open**: if the entitlement check errors, [child] is shown rather
/// than blocking the user — analytics failures must never break the UX.
///
/// ```dart
/// PremiumGate(
///   feature: PremiumFeature.advancedExport,
///   paywallSource: 'export_button',
///   child: AdvancedExportButton(),
/// )
/// ```
class PremiumGate extends ConsumerWidget {
  /// Creates a [PremiumGate].
  const PremiumGate({
    required this.feature,
    required this.child,
    super.key,
    this.paywallSource,
  });

  /// The feature to check access for.
  final PremiumFeature feature;

  /// The widget to show when access is granted.
  final Widget child;

  /// Optional analytics source tag passed to [PaywallScreen].
  final String? paywallSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlementsAsync = ref.watch(entitlementsProvider);
    return entitlementsAsync.when(
      loading: () => const Center(child: SwarmLoadingIndicator()),
      error: (_, __) => child,
      data: (entitlements) {
        final hasAccess = entitlements.any(
          (e) => e.isActive && e.identifier == feature.requiredEntitlement,
        );
        if (hasAccess) return child;
        return PaywallScreen(
          feature: feature,
          source: paywallSource,
        );
      },
    );
  }
}
