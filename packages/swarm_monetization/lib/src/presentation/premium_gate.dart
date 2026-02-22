import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swarm_theme/swarm_theme.dart';
import 'package:swarm_ui/swarm_ui.dart';

import '../domain/premium_feature.dart';
import '../providers/monetization_providers.dart';
import '../usecases/check_access_usecase.dart';
import 'paywall_screen.dart';

/// Gates any widget behind a premium entitlement check.
///
/// When the user has access, [child] renders normally.
/// When they don't, [lockedPlaceholder] renders (or a default locked state),
/// and tapping it opens the [PaywallScreen] as a modal sheet.
///
/// ```dart
/// PremiumGate(
///   feature: PremiumFeature.advancedExport,
///   paywallSource: 'export_button',
///   paywallTitle: 'Unlock Advanced Export',
///   paywallSubtitle: 'Export to PDF and more.',
///   paywallHighlights: ['PDF export', 'CSV export', 'Bulk download'],
///   child: ExportButton(),
/// )
/// ```
class PremiumGate extends ConsumerWidget {
  /// Creates a [PremiumGate].
  ///
  /// [feature] — the feature to gate.
  /// [child] — rendered when access is granted.
  /// [paywallSource] — analytics source identifier.
  const PremiumGate({
    required this.feature,
    required this.child,
    required this.paywallSource,
    super.key,
    this.paywallTitle,
    this.paywallSubtitle,
    this.paywallHighlights = const [],
    this.lockedPlaceholder,
    this.showLockBadge = true,
  });

  /// The premium feature this gate protects.
  final PremiumFeature feature;

  /// The widget to show when the user has access.
  final Widget child;

  /// Analytics source string passed to the paywall.
  final String paywallSource;

  /// Paywall headline. Defaults to feature [PremiumFeature.displayName].
  final String? paywallTitle;

  /// Paywall subtitle. Defaults to feature [PremiumFeature.displayDescription].
  final String? paywallSubtitle;

  /// Feature highlight bullets shown on the paywall.
  final List<String> paywallHighlights;

  /// Custom locked-state widget. Shown instead of the default lock overlay.
  final Widget? lockedPlaceholder;

  /// Whether to show a small lock badge on the locked child. Default: `true`.
  final bool showLockBadge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessAsync = ref.watch(featureAccessProvider(feature));

    return accessAsync.when(
      data: (access) => switch (access) {
        AccessGranted() => child,
        AccessDenied(:final feature) => lockedPlaceholder ??
            _LockedOverlay(
              feature: feature,
              showLockBadge: showLockBadge,
              child: child,
              onTap: () => _openPaywall(context),
            ),
      },
      // While loading, show the child in a slightly dimmed state so layout
      // doesn't shift — avoids jarring UI jumps on fast connections.
      loading: () => Opacity(opacity: 0.5, child: child),
      // On error (network failure etc.), fail open — show the content.
      // A failed entitlement check should never block the user entirely.
      error: (_, __) => child,
    );
  }

  void _openPaywall(BuildContext context) {
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.92,
        child: PaywallScreen(
          feature: feature,
          source: paywallSource,
          title: paywallTitle ?? feature.displayName,
          subtitle: paywallSubtitle ?? feature.displayDescription,
          featureHighlights: paywallHighlights,
        ),
      ),
    );
  }
}

/// Internal locked-state overlay widget.
class _LockedOverlay extends StatelessWidget {
  const _LockedOverlay({
    required this.feature,
    required this.child,
    required this.onTap,
    required this.showLockBadge,
  });

  final PremiumFeature feature;
  final Widget child;
  final VoidCallback onTap;
  final bool showLockBadge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              theme.colorScheme.surface.withAlpha(140),
              BlendMode.srcOver,
            ),
            child: IgnorePointer(child: child),
          ),
          if (showLockBadge)
            Positioned(
              top: SwarmSpacing.xs,
              right: SwarmSpacing.xs,
              child: _LockBadge(featureName: feature.displayName),
            ),
        ],
      ),
    );
  }
}

class _LockBadge extends StatelessWidget {
  const _LockBadge({required this.featureName});
  final String featureName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SwarmSpacing.sm,
        vertical: SwarmSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: SwarmRadius.asFull(),
        boxShadow: SwarmShadows.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            'Premium',
            style: SwarmTypography.labelSmall.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
