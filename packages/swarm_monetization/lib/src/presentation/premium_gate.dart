import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/premium_feature.dart';
import '../providers/monetization_providers.dart';
import 'paywall_screen.dart';

/// Wraps [child] behind a premium entitlement check.
///
/// While the entitlement is loading, shows a [CircularProgressIndicator].
/// If the user does not have access, replaces [child] with a lock icon that
/// opens [PaywallScreen] when tapped.
///
/// ```dart
/// PremiumGate(
///   feature: PremiumFeature.advancedExport,
///   paywallSource: 'export_fab',
///   child: ExportFab(),
/// )
/// ```
class PremiumGate extends ConsumerWidget {
  /// Creates a [PremiumGate].
  const PremiumGate({
    super.key,
    required this.feature,
    required this.child,
    this.paywallSource = 'unknown',
    this.lockedPlaceholder,
  });

  /// The feature to gate.
  final PremiumFeature feature;

  /// The widget to show when the user has access.
  final Widget child;

  /// Analytics source tag passed to [PaywallScreen].
  final String paywallSource;

  /// Custom widget shown when [feature] is locked.
  ///
  /// If `null`, a default lock-icon button is used.
  final Widget? lockedPlaceholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessAsync = ref.watch(hasAccessProvider(feature));

    return accessAsync.when(
      loading: () => const CircularProgressIndicator.adaptive(),
      error: (_, __) => const SizedBox.shrink(),
      data: (hasAccess) {
        if (hasAccess) return child;

        return lockedPlaceholder ??
            IconButton(
              icon: const Icon(Icons.lock_outline),
              tooltip: 'Unlock ${feature.displayName}',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PaywallScreen(
                    feature: feature,
                    source: paywallSource,
                  ),
                ),
              ),
            );
      },
    );
  }
}
