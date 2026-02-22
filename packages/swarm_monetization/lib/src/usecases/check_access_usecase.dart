import '../domain/premium_feature.dart';
import '../domain/revenue_cat_service.dart';

/// Checks whether the current user has access to a [PremiumFeature].
///
/// Inject via Riverpod:
/// ```dart
/// final useCase = ref.read(checkAccessUseCaseProvider);
/// final canAccess = await useCase(PremiumFeature.advancedExport);
/// ```
class CheckAccessUseCase {
  /// Creates a [CheckAccessUseCase].
  const CheckAccessUseCase(this._revenueCat);

  final RevenueCatService _revenueCat;

  /// Returns `true` if the user holds the entitlement required by [feature].
  Future<bool> call(PremiumFeature feature) =>
      _revenueCat.hasEntitlement(feature.requiredEntitlement);
}
