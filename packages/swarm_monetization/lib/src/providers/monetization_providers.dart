import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swarm_core/swarm_core.dart';

import 'package:swarm_monetization/src/domain/entitlement.dart';
import 'package:swarm_monetization/src/domain/revenue_cat_service.dart';
import 'package:swarm_monetization/src/usecases/check_access_usecase.dart';

/// Provider for active [Entitlement]s.
///
/// Calls [RevenueCatService.getEntitlements] and returns a list of active
/// entitlements for the current user.
///
/// Override in tests or feature-flag stubs with [ProviderContainer.overrides].
///
/// ```dart
/// final entitlements = ref.watch(entitlementsProvider);
/// ```
final entitlementsProvider = FutureProvider<List<Entitlement>>((ref) async {
  final result = await RevenueCatService.getEntitlements();
  return result.fold(
    (entitlements) => entitlements,
    (error) {
      AppLogger.warn(
        'entitlementsProvider: ${error.message}',
        name: 'monetization',
      );
      // Fail open — never block the user on a RevenueCat error.
      return <Entitlement>[];
    },
  );
});

/// Provider for a [CheckAccessUseCase] instance.
///
/// Use this to check feature access in view models and use cases:
/// ```dart
/// final useCase = ref.read(checkAccessUseCaseProvider);
/// final result = await useCase(PremiumFeature.aiFeatures);
/// ```
final checkAccessUseCaseProvider = Provider<CheckAccessUseCase>(
  (_) => const CheckAccessUseCase(),
);
