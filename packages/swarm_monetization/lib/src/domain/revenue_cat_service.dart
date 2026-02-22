import 'dart:io' show Platform;

import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:swarm_analytics/swarm_analytics.dart';
import 'package:swarm_core/swarm_core.dart';

import 'entitlement.dart';

/// Configuration for [RevenueCatService].
class RevenueCatConfig {
  /// Creates a [RevenueCatConfig].
  const RevenueCatConfig({
    required this.androidApiKey,
    required this.iosApiKey,
    this.userId,
    this.debugLogsEnabled = false,
  });

  /// RevenueCat public API key for Android.
  final String androidApiKey;

  /// RevenueCat public API key for iOS.
  final String iosApiKey;

  /// Optional user ID to identify the customer in RevenueCat.
  /// Pass `null` for anonymous users.
  final String? userId;

  /// Whether to enable verbose debug logging from the RevenueCat SDK.
  /// **Disable in production builds.**
  final bool debugLogsEnabled;
}

/// Swarm Platform RevenueCat integration.
///
/// Wraps `purchases_flutter` with error handling, analytics integration,
/// and a typed domain model ([Entitlement]).
///
/// All methods return [Result] types — never throws.
///
/// **Setup:**
/// ```dart
/// await RevenueCatService.init(
///   config: RevenueCatConfig(
///     androidApiKey: AppConfig.revenueCatAndroidKey,
///     iosApiKey: AppConfig.revenueCatIosKey,
///     userId: currentUser.id,
///   ),
/// );
/// ```
abstract final class RevenueCatService {
  /// Initialises the RevenueCat SDK.
  ///
  /// Call once, after `Firebase.initializeApp()` and before any purchase
  /// operations. Safe to call multiple times — subsequent calls are no-ops.
  static Future<Result<void, AppException>> init({
    required RevenueCatConfig config,
  }) async {
    try {
      if (config.debugLogsEnabled) {
        await Purchases.setLogLevel(LogLevel.debug);
      }

      final apiKey =
          Platform.isAndroid ? config.androidApiKey : config.iosApiKey;

      final purchasesConfig = PurchasesConfiguration(apiKey);
      if (config.userId != null) {
        purchasesConfig.appUserID = config.userId;
      }

      await Purchases.configure(purchasesConfig);
      AppLogger.info('RevenueCatService initialised', name: 'RevenueCat');
      return const Ok(null);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.init failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      return Err(AppException('Failed to initialise RevenueCat', cause: e));
    }
  }

  /// Logs in a user after authentication.
  ///
  /// Call this when a user signs in so their purchase history is linked.
  static Future<Result<void, AppException>> logIn(String userId) async {
    try {
      await Purchases.logIn(userId);
      AppLogger.info('RevenueCat: logged in user $userId', name: 'RevenueCat');
      return const Ok(null);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.logIn failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      return Err(AppException('Failed to log in RevenueCat user', cause: e));
    }
  }

  /// Logs out the current user. Call on sign-out.
  static Future<Result<void, AppException>> logOut() async {
    try {
      await Purchases.logOut();
      AppLogger.info('RevenueCat: logged out', name: 'RevenueCat');
      return const Ok(null);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.logOut failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      return Err(AppException('Failed to log out RevenueCat user', cause: e));
    }
  }

  /// Fetches the current customer's entitlements.
  ///
  /// Returns a map of entitlement identifier → [Entitlement].
  /// Returns an empty map if the customer has no active entitlements.
  static Future<Result<Map<String, Entitlement>, AppException>>
      fetchEntitlements() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final entitlements = _mapEntitlements(info.entitlements.all);
      return Ok(entitlements);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.fetchEntitlements failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      return Err(AppException('Failed to fetch entitlements', cause: e));
    }
  }

  /// Fetches available offerings from RevenueCat.
  ///
  /// Returns the current [Offerings] object. Use this to populate your paywall.
  static Future<Result<Offerings, AppException>> fetchOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      return Ok(offerings);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.fetchOfferings failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      return Err(AppException('Failed to fetch offerings', cause: e));
    }
  }

  /// Initiates a purchase for the given [package].
  ///
  /// Tracks [AnalyticsEvent.purchaseCompleted] or [AnalyticsEvent.purchaseFailed]
  /// automatically.
  ///
  /// Returns the updated [Entitlement] map on success, or an [AppException]
  /// if the purchase failed or was cancelled by the user.
  static Future<Result<Map<String, Entitlement>, AppException>> purchase(
    Package package,
  ) async {
    try {
      await SwarmAnalytics.track(
        AnalyticsEvent.purchaseInitiated,
        params: {AnalyticsParam.itemId: package.storeProduct.productIdentifier},
      );

      final info = await Purchases.purchasePackage(package);
      final entitlements = _mapEntitlements(info.entitlements.all);

      await SwarmAnalytics.track(
        AnalyticsEvent.purchaseCompleted,
        params: {
          AnalyticsParam.itemId: package.storeProduct.productIdentifier,
          AnalyticsParam.value: package.storeProduct.price,
          AnalyticsParam.currency: package.storeProduct.currencyCode,
        },
      );

      AppLogger.info(
        'Purchase completed: ${package.storeProduct.productIdentifier}',
        name: 'RevenueCat',
      );
      return Ok(entitlements);
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        AppLogger.info('Purchase cancelled by user', name: 'RevenueCat');
        return Err(AppException('Purchase was cancelled'));
      }
      await SwarmAnalytics.track(
        AnalyticsEvent.purchaseFailed,
        params: {
          AnalyticsParam.itemId: package.storeProduct.productIdentifier,
          AnalyticsParam.errorMessage: e.toString(),
        },
      );
      return Err(AppException('Purchase failed', cause: e));
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.purchase failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      await SwarmAnalytics.track(
        AnalyticsEvent.purchaseFailed,
        params: {
          AnalyticsParam.itemId: package.storeProduct.productIdentifier,
          AnalyticsParam.errorMessage: e.toString(),
        },
      );
      return Err(AppException('Purchase failed unexpectedly', cause: e));
    }
  }

  /// Restores previous purchases for the current user.
  ///
  /// Must be accessible from the paywall — App Store guidelines require it.
  static Future<Result<Map<String, Entitlement>, AppException>>
      restorePurchases() async {
    try {
      final info = await Purchases.restorePurchases();
      final entitlements = _mapEntitlements(info.entitlements.all);

      await SwarmAnalytics.track(
        AnalyticsEvent.purchasesRestored,
        params: {AnalyticsParam.success: true},
      );

      AppLogger.info('Purchases restored', name: 'RevenueCat');
      return Ok(entitlements);
    } catch (e, st) {
      AppLogger.error(
        'RevenueCatService.restorePurchases failed',
        name: 'RevenueCat',
        error: e,
        stackTrace: st,
      );
      await SwarmAnalytics.track(
        AnalyticsEvent.purchasesRestored,
        params: {AnalyticsParam.success: false},
      );
      return Err(AppException('Failed to restore purchases', cause: e));
    }
  }

  /// Maps RevenueCat's [EntitlementInfo] map to Swarm's [Entitlement] domain model.
  static Map<String, Entitlement> _mapEntitlements(
    Map<String, EntitlementInfo> raw,
  ) {
    return raw.map((key, info) {
      return MapEntry(
        key,
        Entitlement(
          identifier: info.identifier,
          isActive: info.isActive,
          productIdentifier: info.productIdentifier,
          expiresAt: info.expirationDate != null
              ? DateTime.tryParse(info.expirationDate!)
              : null,
          willRenew: info.willRenew,
          periodType: _mapPeriodType(info.periodType),
        ),
      );
    });
  }

  static EntitlementPeriodType _mapPeriodType(PeriodType type) =>
      switch (type) {
        PeriodType.trial => EntitlementPeriodType.trial,
        PeriodType.intro => EntitlementPeriodType.intro,
        _ => EntitlementPeriodType.normal,
      };
}
