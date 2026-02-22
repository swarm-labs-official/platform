import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/premium_feature.dart';
import '../providers/monetization_providers.dart';

/// Full-screen paywall presented when a user attempts to access a premium
/// feature without an active entitlement.
///
/// Displays feature benefits, pricing, and triggers the purchase flow via
/// [RevenueCatService].
///
/// ```dart
/// Navigator.of(context).push(
///   MaterialPageRoute(
///     builder: (_) => PaywallScreen(
///       feature: PremiumFeature.advancedExport,
///       source: 'export_button',
///     ),
///   ),
/// );
/// ```
class PaywallScreen extends ConsumerWidget {
  /// Creates a [PaywallScreen] for [feature].
  ///
  /// [source] is logged as an analytics event to track where the paywall was
  /// triggered from.
  const PaywallScreen({
    super.key,
    required this.feature,
    this.source = 'unknown',
  });

  /// The premium feature the user is trying to unlock.
  final PremiumFeature feature;

  /// Analytics source tag — where the paywall was opened from.
  final String source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final revenueCat = ref.read(revenueCatServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(feature.displayName),
        leading: const CloseButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text(
              feature.displayName,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              feature.displayDescription,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            FilledButton(
              onPressed: () async {
                try {
                  await revenueCat.purchase('premium_monthly');
                  if (context.mounted) Navigator.of(context).pop(true);
                } on Exception catch (_) {
                  // Purchase failed or cancelled — stay on screen.
                }
              },
              child: const Text('Subscribe'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await revenueCat.restorePurchases();
                if (context.mounted) Navigator.of(context).pop(true);
              },
              child: const Text('Restore Purchases'),
            ),
          ],
        ),
      ),
    );
  }
}
