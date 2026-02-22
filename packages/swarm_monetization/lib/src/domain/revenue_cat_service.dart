import 'dart:io';

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:swarm_core/swarm_core.dart';

import 'entitlement.dart';
import 'premium_feature.dart';

/// Thin wrapper around RevenueCat's [Purchases] SDK.
///
/// Provides a typed, platform-agnostic API for initialising RevenueCat,
/// fetching entitlements, and checking feature access.
///
/// **Setup (call once, after Firebase init):**
/// ```dart
/// await RevenueCatService.init(
///   androidApiKey: Env.revenueCatAndroid,
///   iosApiKey: Env.revenueCatIos,
///   userId: currentUser.id,
/// );
/// ```
///
/// **Checking access:**
/// ```dart
/// final canExport = await RevenueCatService.hasAccess(
///   PremiumFeature.advancedExport,
/// );
/// ```
abstract final class RevenueCatService {
  static const String _tag = 'RevenueCatService';

  /// Initialises the RevenueCat SDK.
  ///
  /// [androidApiKey] — RevenueCat public API key for Android.
  /// [iosApiKey] — RevenueCat public API key for iOS.
  /// [userId] — optional authenticated user ID for attribution.
  ///   Pass `null` for anonymous users.
  ///
  /// Must be called once before any other [RevenueCatService] method.
  static Future<void> init({
    required String androidApiKey,
    required String iosApiKey,
    String? userId,
  }) async {
    final apiKey = Platform.isAndroid ? androidApiKey : iosApiKey;
    await Purchases.setLogLevel(LogLevel.warn);
    final config = PurchasesConfiguration(apiKey);
    await Purchases.configure(config);
    if (userId != null) {
      await Purchases.logIn(userId);
    }
    AppLogger.info(
      'RevenueCatService initialised'
      '${userId != null ? ' (user: $userId)' : ' (anonymous)'}',
      name: _tag,
    );
  }

  /// Returns all active [Entitlement]s for the current user.
  ///
  /// Maps RevenueCat [CustomerInfo] to typed [Entitlement] objects.
  /// Returns an empty list if the user has no active entitlements.
  static Future<Result<List<Entitlement>, AppException>>
      getEntitlements() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final entitlements =
          info.entitlements.active.values.map(_mapEntitlement).toList();
      AppLogger.debug(
        'getEntitlements: ${entitlements.length} active',
        name: _tag,
      );
      return Ok(entitlements);
    } on PlatformException catch (e) {
      final err = AppException('RevenueCat error: ${e.message}', cause: e);
      AppLogger.error('getEntitlements failed', name: _tag, error: e);
      return Err(err);
    } catch (e, st) {
      AppLogger.error(
        'getEntitlements unexpected error',
        name: _tag,
        error: e,
        stackTrace: st,
      );
      return Err(
        AppException('Unexpected error fetching entitlements', cause: e),
      );
    }
  }

  /// Returns `true` if the current user has access to [feature].
  ///
  /// Checks whether any active entitlement matches the feature's
  /// [PremiumFeature.requiredEntitlement] identifier.
  static Future<Result<bool, AppException>> hasAccess(
    PremiumFeature feature,
  ) async {
    final result = await getEntitlements();
    return result.map(
      (entitlements) => entitlements.any(
        (e) => e.isActive && e.identifier == feature.requiredEntitlement,
      ),
    );
  }

  /// Resets the current user's RevenueCat identity.
  ///
  /// Call this on sign-out to ensure entitlement data is cleared for the
  /// next user session.
  static Future<void> reset() async {
    try {
      await Purchases.logOut();
      AppLogger.info('RevenueCatService reset', name: _tag);
    } on PlatformException catch (e) {
      AppLogger.warn(
        'RevenueCatService.reset failed: ${e.message}',
        name: _tag,
        error: e,
      );
    }
  }

  static Entitlement _mapEntitlement(EntitlementInfo info) {
    return Entitlement(
      identifier: info.identifier,
      isActive: info.isActive,
      productIdentifier: info.productIdentifier,
      expiresAt: info.expirationDate,
      willRenew: info.willRenew,
      periodType: _mapPeriodType(info.periodType),
    );
  }

  static EntitlementPeriodType _mapPeriodType(PeriodType type) {
    return switch (type) {
      PeriodType.trial => EntitlementPeriodType.trial,
      PeriodType.intro => EntitlementPeriodType.intro,
      _ => EntitlementPeriodType.normal,
    };
  }
}
