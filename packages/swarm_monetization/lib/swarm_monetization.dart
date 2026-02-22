/// Swarm Platform monetization layer.
///
/// Wraps RevenueCat (purchases_flutter) with a clean domain model, typed use
/// cases, Riverpod providers, and pre-built UI components (paywall + gate).
///
/// **Setup (call once, after Firebase init):**
/// ```dart
/// await RevenueCatService.init(
///   androidApiKey: AppConfig.revenueCatAndroidKey,
///   iosApiKey: AppConfig.revenueCatIosKey,
///   userId: currentUser.id, // or null for anonymous
/// );
/// ```
///
/// **Gating a feature:**
/// ```dart
/// PremiumGate(
///   feature: PremiumFeature.advancedExport,
///   paywallSource: 'advanced_export_button',
///   child: AdvancedExportButton(),
/// )
/// ```
///
/// **Checking access in a use case:**
/// ```dart
/// final useCase = ref.read(checkAccessUseCaseProvider);
/// final result = await useCase(PremiumFeature.advancedExport);
/// ```
library swarm_monetization;

export 'src/domain/entitlement.dart';
export 'src/domain/premium_feature.dart';
export 'src/domain/revenue_cat_service.dart';
export 'src/presentation/paywall_screen.dart';
export 'src/presentation/premium_gate.dart';
export 'src/providers/monetization_providers.dart';
export 'src/usecases/check_access_usecase.dart';
