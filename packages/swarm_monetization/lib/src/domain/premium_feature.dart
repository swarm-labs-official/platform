/// Org-wide registry of features that require a premium entitlement.
///
/// **Adding a new gated feature:**
/// 1. Add a value here with a clear name matching the product requirement.
/// 2. Specify which [requiredEntitlement] unlocks it.
/// 3. Add a [displayName] and [displayDescription] for the paywall copy.
/// 4. Use [PremiumGate] or [CheckAccessUseCase] at the call site.
/// 5. PR requires Architect + Product Owner review (touches monetization).
///
/// ```dart
/// // Feature-level access check
/// PremiumGate(
///   feature: PremiumFeature.advancedExport,
///   paywallSource: 'export_button',
///   child: ExportButton(),
/// )
/// ```
enum PremiumFeature {
  /// Full access to all premium features.
  ///
  /// Use when a single "premium" entitlement unlocks everything.
  fullAccess(
    requiredEntitlement: 'premium',
    displayName: 'Swarm Premium',
    displayDescription: 'Unlock all premium features.',
  ),

  /// Advanced export functionality (PDF, CSV, bulk download).
  advancedExport(
    requiredEntitlement: 'premium',
    displayName: 'Advanced Export',
    displayDescription: 'Export your data in multiple formats.',
  ),

  /// AI-powered features (generation, summarisation, etc.).
  aiFeatures(
    requiredEntitlement: 'premium',
    displayName: 'AI Features',
    displayDescription: 'Unlock AI-powered capabilities.',
  ),

  /// Unlimited storage / items (beyond the free tier limit).
  unlimitedStorage(
    requiredEntitlement: 'premium',
    displayName: 'Unlimited Storage',
    displayDescription: 'Store as much as you need.',
  ),

  /// Priority support access.
  prioritySupport(
    requiredEntitlement: 'premium',
    displayName: 'Priority Support',
    displayDescription: 'Skip the queue and get help faster.',
  );

  const PremiumFeature({
    required this.requiredEntitlement,
    required this.displayName,
    required this.displayDescription,
  });

  /// The RevenueCat entitlement ID required to access this feature.
  final String requiredEntitlement;

  /// Short feature name shown in paywall UI.
  final String displayName;

  /// One-line feature description shown in paywall UI.
  final String displayDescription;
}
