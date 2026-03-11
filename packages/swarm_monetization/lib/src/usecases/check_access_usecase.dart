import 'package:swarm_core/swarm_core.dart';

import 'package:swarm_monetization/src/domain/premium_feature.dart';
import 'package:swarm_monetization/src/domain/revenue_cat_service.dart';

/// Use case that checks whether the current user can access a
/// [PremiumFeature].
///
/// Wraps [RevenueCatService.hasAccess] in a [Result] type, so callers
/// get explicit error handling without exception catching at the call site.
///
/// **Usage with Riverpod:**
/// ```dart
/// final useCase = ref.read(checkAccessUseCaseProvider);
/// final result = await useCase(PremiumFeature.advancedExport);
/// result.fold(
///   (hasAccess) => hasAccess ? unlock() : showPaywall(),
///   (error) => logger.warn('Access check failed: $error'),
/// );
/// ```
class CheckAccessUseCase {
  /// Creates a [CheckAccessUseCase].
  ///
  /// In production, resolve via [checkAccessUseCaseProvider] rather than
  /// constructing directly.
  const CheckAccessUseCase();

  /// Checks whether the current user has access to [feature].
  ///
  /// Returns [Ok]`(true)` if the user is entitled,
  /// [Ok]`(false)` if the user is not entitled, or
  /// [Err] if the entitlement check itself failed (e.g. network error).
  Future<Result<bool, AppException>> call(PremiumFeature feature) =>
      RevenueCatService.hasAccess(feature);
}
