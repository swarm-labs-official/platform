import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swarm_core/swarm_core.dart';

import '../domain/entitlement.dart';
import '../domain/premium_feature.dart';
import '../domain/revenue_cat_service.dart';
import '../usecases/check_access_usecase.dart';

// ── Use case providers ────────────────────────────────────────────────────────

/// Provides the [CheckAccessUseCase] singleton.
///
/// Override in tests using [ProviderContainer.overrides]:
/// ```dart
/// final container = ProviderContainer(
///   overrides: [
///     checkAccessUseCaseProvider.overrideWithValue(
///       CheckAccessUseCase(fetchEntitlements: () async => Ok({})),
///     ),
///   ],
/// );
/// ```
final checkAccessUseCaseProvider = Provider<CheckAccessUseCase>(
  (ref) => CheckAccessUseCase(),
  name: 'checkAccessUseCaseProvider',
);

// ── Entitlements state ────────────────────────────────────────────────────────

/// Async provider that fetches and caches the user's current entitlements.
///
/// Refreshes on demand by calling `ref.invalidate(entitlementsProvider)`.
///
/// ```dart
/// final entitlements = ref.watch(entitlementsProvider);
/// entitlements.when(
///   data: (map) => Text('Active: ${map.keys.join(', ')}'),
///   loading: () => CircularProgressIndicator(),
///   error: (e, _) => Text('Error: $e'),
/// );
/// ```
final entitlementsProvider =
    FutureProvider<Map<String, Entitlement>>((ref) async {
  final result = await RevenueCatService.fetchEntitlements();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final error) => throw error,
  };
}, name: 'entitlementsProvider');

// ── Feature access providers ──────────────────────────────────────────────────

/// Family provider that checks access for a specific [PremiumFeature].
///
/// Automatically re-evaluates when [entitlementsProvider] changes.
///
/// ```dart
/// final access = ref.watch(featureAccessProvider(PremiumFeature.advancedExport));
/// access.when(
///   data: (result) => switch (result) {
///     AccessGranted() => buildFeature(),
///     AccessDenied()  => buildPaywallPrompt(),
///   },
///   loading: () => const CircularProgressIndicator(),
///   error: (e, _) => Text('Could not check access'),
/// );
/// ```
final featureAccessProvider = FutureProvider.family<AccessResult, PremiumFeature>(
  (ref, feature) async {
    final useCase = ref.watch(checkAccessUseCaseProvider);
    final result = await useCase(feature);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };
  },
  name: 'featureAccessProvider',
);

// ── Offerings state ───────────────────────────────────────────────────────────

/// Async provider for RevenueCat offerings (products + packages).
///
/// Used by [PaywallScreen] to display available subscription options.
final offeringsProvider = FutureProvider((ref) async {
  final result = await RevenueCatService.fetchOfferings();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final error) => throw error,
  };
}, name: 'offeringsProvider');

// ── Purchase notifier ─────────────────────────────────────────────────────────

/// State for an in-progress purchase operation.
class PurchaseState {
  /// Creates a [PurchaseState].
  const PurchaseState({
    this.isLoading = false,
    this.error,
    this.lastResult,
  });

  /// Whether a purchase or restore is in progress.
  final bool isLoading;

  /// The error from the last failed operation, if any.
  final AppException? error;

  /// The entitlements from the last successful operation.
  final Map<String, Entitlement>? lastResult;

  /// Whether the last operation succeeded (result is present and no error).
  bool get didSucceed => lastResult != null && error == null;

  /// Returns a copy with the given field overrides.
  PurchaseState copyWith({
    bool? isLoading,
    AppException? error,
    Map<String, Entitlement>? lastResult,
  }) {
    return PurchaseState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

/// Notifier that manages purchase and restore-purchase operations.
///
/// ```dart
/// final purchaseNotifier = ref.read(purchaseNotifierProvider.notifier);
///
/// // To purchase a package
/// await purchaseNotifier.purchase(selectedPackage);
///
/// // To restore
/// await purchaseNotifier.restore();
///
/// // Read state
/// final state = ref.watch(purchaseNotifierProvider);
/// if (state.isLoading) showSpinner();
/// if (state.didSucceed) dismissPaywall();
/// ```
class PurchaseNotifier extends AsyncNotifier<PurchaseState> {
  @override
  Future<PurchaseState> build() async => const PurchaseState();

  /// Initiates a purchase for [package].
  ///
  /// Updates [state] to loading while in progress, then to success or error.
  /// On success, invalidates [entitlementsProvider] and [featureAccessProvider]
  /// so all dependent widgets re-evaluate automatically.
  Future<void> purchase(dynamic package) async {
    state = const AsyncValue.loading();
    final result = await RevenueCatService.purchase(package as dynamic);

    state = switch (result) {
      Ok(:final value) => AsyncValue.data(
          PurchaseState(lastResult: value),
        ),
      Err(:final error) => AsyncValue.data(
          PurchaseState(error: error),
        ),
    };

    if (result.isOk) {
      // Invalidate entitlement cache so all feature gates re-check.
      ref.invalidate(entitlementsProvider);
    }
  }

  /// Restores previous purchases.
  Future<void> restore() async {
    state = const AsyncValue.loading();
    final result = await RevenueCatService.restorePurchases();

    state = switch (result) {
      Ok(:final value) => AsyncValue.data(
          PurchaseState(lastResult: value),
        ),
      Err(:final error) => AsyncValue.data(
          PurchaseState(error: error),
        ),
    };

    if (result.isOk) {
      ref.invalidate(entitlementsProvider);
    }
  }
}

/// Provider for [PurchaseNotifier].
final purchaseNotifierProvider =
    AsyncNotifierProvider<PurchaseNotifier, PurchaseState>(
  PurchaseNotifier.new,
  name: 'purchaseNotifierProvider',
);
