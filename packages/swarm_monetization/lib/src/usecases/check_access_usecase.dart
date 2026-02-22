import 'package:swarm_core/swarm_core.dart';

import '../domain/entitlement.dart';
import '../domain/premium_feature.dart';
import '../domain/revenue_cat_service.dart';

/// Result of a [CheckAccessUseCase] call.
sealed class AccessResult {
  const AccessResult();
}

/// The user has access to the requested feature.
final class AccessGranted extends AccessResult {
  /// Creates an [AccessGranted] result with the active [entitlement].
  const AccessGranted({required this.entitlement});

  /// The active entitlement that grants access.
  final Entitlement entitlement;
}

/// The user does not have access — they need to subscribe.
final class AccessDenied extends AccessResult {
  /// Creates an [AccessDenied] result with the [feature] that was requested.
  const AccessDenied({required this.feature});

  /// The feature that requires a purchase.
  final PremiumFeature feature;
}

/// Checks whether the current user has access to a [PremiumFeature].
///
/// This is the single authoritative source for feature-gate logic. Both
/// [PremiumGate] widgets and business logic use this use case — never
/// check entitlements directly.
///
/// Returns [AccessGranted] when the user has an active entitlement matching
/// the feature's [PremiumFeature.requiredEntitlement].
/// Returns [AccessDenied] when they do not.
/// Returns [Err] only when the network/SDK call itself fails.
///
/// ```dart
/// final useCase = CheckAccessUseCase();
/// final result = await useCase(PremiumFeature.advancedExport);
///
/// switch (result) {
///   case Ok(value: AccessGranted(:final entitlement)):
///     // user has access
///   case Ok(value: AccessDenied(:final feature)):
///     showPaywall(feature);
///   case Err(:final error):
///     showError(error.message);
/// }
/// ```
class CheckAccessUseCase {
  /// Creates a [CheckAccessUseCase].
  ///
  /// In tests, pass a mock [_fetchEntitlements] to avoid SDK calls.
  CheckAccessUseCase({
    Future<Result<Map<String, Entitlement>, AppException>> Function()?
        fetchEntitlements,
  }) : _fetchEntitlements =
            fetchEntitlements ?? RevenueCatService.fetchEntitlements;

  final Future<Result<Map<String, Entitlement>, AppException>> Function()
      _fetchEntitlements;

  /// Checks access for [feature].
  ///
  /// [feature] — the feature the user is attempting to access.
  ///
  /// Returns [Ok]<[AccessGranted]> when access is granted.
  /// Returns [Ok]<[AccessDenied]> when access is denied (paywall should show).
  /// Returns [Err] when the entitlement check itself fails (network error, etc.).
  Future<Result<AccessResult, AppException>> call(
    PremiumFeature feature,
  ) async {
    AppLogger.debug(
      'Checking access for ${feature.name} '
      '(requires: ${feature.requiredEntitlement})',
      name: 'CheckAccessUseCase',
    );

    final result = await _fetchEntitlements();
    return result.map((entitlements) {
      final entitlement = entitlements[feature.requiredEntitlement];

      if (entitlement != null && entitlement.isActive && !entitlement.isExpired) {
        AppLogger.debug(
          'Access GRANTED for ${feature.name}',
          name: 'CheckAccessUseCase',
        );
        return AccessGranted(entitlement: entitlement);
      }

      AppLogger.debug(
        'Access DENIED for ${feature.name}',
        name: 'CheckAccessUseCase',
      );
      return AccessDenied(feature: feature);
    });
  }
}
