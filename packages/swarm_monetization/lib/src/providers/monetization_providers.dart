import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entitlement.dart';
import '../domain/premium_feature.dart';
import '../domain/revenue_cat_service.dart';
import '../usecases/check_access_usecase.dart';

/// Provides the singleton [RevenueCatService] implementation.
///
/// Override in tests:
/// ```dart
/// final container = ProviderContainer(
///   overrides: [
///     revenueCatServiceProvider.overrideWithValue(FakeRevenueCatService()),
///   ],
/// );
/// ```
///
/// **Must be overridden** in the app's `ProviderScope` before the first use.
final revenueCatServiceProvider = Provider<RevenueCatService>(
  (ref) => throw UnimplementedError(
    'revenueCatServiceProvider must be overridden in ProviderScope.',
  ),
);

/// Provides [CheckAccessUseCase] backed by [revenueCatServiceProvider].
final checkAccessUseCaseProvider = Provider<CheckAccessUseCase>(
  (ref) => CheckAccessUseCase(ref.read(revenueCatServiceProvider)),
);

/// Streams the current list of active [Entitlement]s for the signed-in user.
final entitlementsProvider = FutureProvider<List<Entitlement>>(
  (ref) => ref.read(revenueCatServiceProvider).getEntitlements(),
);

/// Returns `true` if the current user can access [feature].
///
/// Auto-refreshes when [entitlementsProvider] updates.
final hasAccessProvider =
    FutureProvider.family<bool, PremiumFeature>((ref, feature) {
  final useCase = ref.read(checkAccessUseCaseProvider);
  return useCase(feature);
});
