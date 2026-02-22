import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

import '../domain/premium_feature.dart';
import '../providers/monetization_providers.dart';

/// Pre-built paywall screen that App Teams configure with copy and pricing.
///
/// Displays available subscription packages from RevenueCat and handles
/// purchase + restore flows. All purchase logic is wired via [PurchaseNotifier].
///
/// App Teams customise:
/// - [title], [subtitle], [featureHighlights] — copy
/// - [headerGradient] — brand colours
///
/// Everything else (package display, purchase, restore, loading states,
/// error handling) is handled by the platform.
///
/// ```dart
/// PaywallScreen(
///   feature: PremiumFeature.advancedExport,
///   source: 'export_button',
///   title: 'Unlock Advanced Export',
///   subtitle: 'Export to PDF, CSV, and more.',
///   featureHighlights: [
///     'PDF and CSV export',
///     'Bulk download',
///     'Priority processing',
///   ],
/// )
/// ```
class PaywallScreen extends ConsumerWidget {
  /// Creates a [PaywallScreen].
  const PaywallScreen({
    required this.feature,
    required this.source,
    required this.title,
    required this.subtitle,
    required this.featureHighlights,
    super.key,
    this.headerGradient,
    this.onDismiss,
  });

  /// The feature this paywall unlocks.
  final PremiumFeature feature;

  /// Analytics source identifier (e.g. `'export_button'`, `'onboarding'`).
  final String source;

  /// Main paywall headline.
  final String title;

  /// Supporting text below the headline.
  final String subtitle;

  /// List of benefit bullet points shown to the user.
  final List<String> featureHighlights;

  /// Custom gradient for the header area. Defaults to primary → secondary.
  final LinearGradient? headerGradient;

  /// Called when the user dismisses the paywall without purchasing.
  /// If `null`, the screen pops itself.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offeringsAsync = ref.watch(offeringsProvider);
    final purchaseAsync = ref.watch(purchaseNotifierProvider);
    final theme = Theme.of(context);

    // Auto-dismiss on successful purchase
    ref.listen(purchaseNotifierProvider, (_, next) {
      next.whenData((state) {
        if (state.didSucceed && context.mounted) {
          Navigator.of(context).pop(true);
        }
      });
    });

    final isPurchasing = purchaseAsync.isLoading;
    final purchaseError =
        purchaseAsync.valueOrNull?.error?.message;

    final gradient = headerGradient ??
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [SwarmColors.primary, SwarmColors.secondary],
        );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Header ────────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: SwarmColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                if (onDismiss != null) {
                  onDismiss!();
                } else {
                  Navigator.of(context).pop(false);
                }
              },
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(gradient: gradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(SwarmSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(SwarmSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            borderRadius: SwarmRadius.asMd(),
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: SwarmSpacing.md),
                        Text(
                          title,
                          style: SwarmTypography.headlineSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: SwarmSpacing.xs),
                        Text(
                          subtitle,
                          style: SwarmTypography.bodyMedium.copyWith(
                            color: Colors.white.withAlpha(220),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Feature highlights ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(SwarmSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What you get',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: SwarmSpacing.sm),
                  ...featureHighlights.map(
                    (highlight) => Padding(
                      padding: const EdgeInsets.only(bottom: SwarmSpacing.sm),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: SwarmColors.success,
                            size: 20,
                          ),
                          const SizedBox(width: SwarmSpacing.sm),
                          Expanded(
                            child: Text(
                              highlight,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Packages ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SwarmSpacing.md),
              child: offeringsAsync.when(
                data: (offerings) {
                  final packages =
                      offerings.current?.availablePackages ?? [];
                  if (packages.isEmpty) {
                    return const SwarmEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No packages available',
                      subtitle: 'Check back later.',
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose a plan',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: SwarmSpacing.sm),
                      ...packages.map((pkg) => _PackageTile(
                            package: pkg,
                            isPurchasing: isPurchasing,
                            onTap: () => ref
                                .read(purchaseNotifierProvider.notifier)
                                .purchase(pkg),
                          )),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(SwarmSpacing.xxl),
                    child: SwarmLoadingIndicator(label: 'Loading plans…'),
                  ),
                ),
                error: (e, _) => SwarmEmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load plans',
                  subtitle: e.toString(),
                  action: SwarmButton(
                    label: 'Retry',
                    variant: SwarmButtonVariant.secondary,
                    onPressed: () => ref.invalidate(offeringsProvider),
                  ),
                ),
              ),
            ),
          ),

          // ── Error message ─────────────────────────────────────────────────
          if (purchaseError != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SwarmSpacing.md),
                child: SwarmCard(
                  padding: SwarmCardPadding.sm,
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: SwarmColors.error, size: 18),
                      const SizedBox(width: SwarmSpacing.sm),
                      Expanded(
                        child: Text(
                          purchaseError,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: SwarmColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Footer ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(SwarmSpacing.md),
              child: Column(
                children: [
                  SwarmButton(
                    label: 'Restore purchases',
                    variant: SwarmButtonVariant.ghost,
                    loading: isPurchasing,
                    onPressed: isPurchasing
                        ? null
                        : () => ref
                            .read(purchaseNotifierProvider.notifier)
                            .restore(),
                  ),
                  const SizedBox(height: SwarmSpacing.sm),
                  Text(
                    'Subscriptions auto-renew unless cancelled 24h before the end of '
                    'the billing period. Manage in your device Settings.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: SwarmSpacing.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.package,
    required this.isPurchasing,
    required this.onTap,
  });

  final Package package;
  final bool isPurchasing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = package.storeProduct;

    return Padding(
      padding: const EdgeInsets.only(bottom: SwarmSpacing.sm),
      child: SwarmCard(
        onTap: isPurchasing ? null : onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: theme.textTheme.titleSmall),
                  Text(
                    product.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: SwarmSpacing.sm),
            SwarmButton(
              label: product.priceString,
              size: SwarmButtonSize.sm,
              loading: isPurchasing,
              onPressed: isPurchasing ? null : onTap,
            ),
          ],
        ),
      ),
    );
  }
}
