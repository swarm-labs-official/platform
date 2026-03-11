import 'dart:io';

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart' as rc;
import 'package:swarm_core/swarm_core.dart';

import 'package:swarm_monetization/src/domain/entitlement.dart';
import 'package:swarm_monetization/src/domain/premium_feature.dart';

/// Thin wrapper around RevenueCat's [rc.Purchases] SDK.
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
    await rc.Purchases.setLogLevel(rc.LogLevel.warn);
    final config = rc.PurchasesConfiguration(apiKey);
    await rc.Purchases.configure(config);
    if (userId != null) {
      await rc.Purchases.logIn(userId);
    }
    AppLogger.info(
      'RevenueCatService initialised'
      '${userId != null ? ' (user: $userId)' : ' (anonymous)'}',
      name: _tag,
    );
  }

  /// Returns all active [Entitlement]s for the current user.
  ///
  /// Maps RevenueCat [rc.CustomerInfo] to typed [Entitlement] objects.
  /// Returns an empty list if the user has no active entitlements.
  static Future<Result<List<Entitlement>, AppException>>
      getEntitlements() async {
    try {
      final info = await rc.Purchases.getCustomerInfo();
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
      await rc.Purchases.logOut();
      AppLogger.info('RevenueCatService reset', name: _tag);
    } on PlatformException catch (e) {
      AppLogger.warn(
        'RevenueCatService.reset failed: ${e.message}',
        name: _tag,
        error: e,
      );
    }
  }

  static Entitlement _mapEntitlement(rc.EntitlementInfo info) {
    return Entitlement(
      identifier: info.identifier,
      isActive: info.isActive,
      productIdentifier: info.productIdentifier,
      expiresAt: info.expirationDate != null
          ? DateTime.tryParse(info.expirationDate!)
          : null,
      willRenew: info.willRenew,
      periodType: _mapPeriodType(info.periodType),
    );
  }

  static EntitlementPeriodType _mapPeriodType(rc.PeriodType type) {
    return switch (type) {
      rc.PeriodType.trial => EntitlementPeriodType.trial,
      rc.PeriodType.intro => EntitlementPeriodType.intro,
      _ => EntitlementPeriodType.normal,
    };
  }
}
