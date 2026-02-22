import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_core/swarm_core.dart';
import 'package:swarm_monetization/swarm_monetization.dart';

void main() {
  // ── Entitlement ────────────────────────────────────────────────────────────

  group('Entitlement', () {
    final activeEntitlement = Entitlement(
      identifier: 'premium',
      isActive: true,
      productIdentifier: 'premium_monthly',
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      willRenew: true,
    );

    final expiredEntitlement = Entitlement(
      identifier: 'premium',
      isActive: true, // cached as active but actually expired
      productIdentifier: 'premium_annual',
      expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
    );

    final lifetimeEntitlement = const Entitlement(
      identifier: 'premium',
      isActive: true,
      productIdentifier: 'premium_lifetime',
    );

    test('isExpired returns false when expiresAt is in the future', () {
      expect(activeEntitlement.isExpired, isFalse);
    });

    test('isExpired returns true when expiresAt is in the past', () {
      expect(expiredEntitlement.isExpired, isTrue);
    });

    test('isExpired returns false for lifetime (null expiresAt)', () {
      expect(lifetimeEntitlement.isExpired, isFalse);
    });

    test('isLifetime returns true when expiresAt is null', () {
      expect(lifetimeEntitlement.isLifetime, isTrue);
    });

    test('isLifetime returns false when expiresAt is set', () {
      expect(activeEntitlement.isLifetime, isFalse);
    });

    test('copyWith overrides specified fields', () {
      final copy = activeEntitlement.copyWith(isActive: false);
      expect(copy.isActive, isFalse);
      expect(copy.identifier, activeEntitlement.identifier);
      expect(copy.productIdentifier, activeEntitlement.productIdentifier);
    });

    test('equality: same values → equal', () {
      final a = Entitlement(
        identifier: 'p',
        isActive: true,
        productIdentifier: 'p_monthly',
        expiresAt: DateTime(2027),
      );
      final b = Entitlement(
        identifier: 'p',
        isActive: true,
        productIdentifier: 'p_monthly',
        expiresAt: DateTime(2027),
      );
      expect(a, b);
    });

    test('equality: different identifier → not equal', () {
      final a = const Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'prod',
      );
      final b = const Entitlement(
        identifier: 'pro',
        isActive: true,
        productIdentifier: 'prod',
      );
      expect(a, isNot(b));
    });

    test('toString contains identifier and active status', () {
      expect(activeEntitlement.toString(), contains('premium'));
      expect(activeEntitlement.toString(), contains('true'));
    });

    test('periodType defaults to normal', () {
      expect(
        const Entitlement(
          identifier: 'p',
          isActive: true,
          productIdentifier: 'p',
        ).periodType,
        EntitlementPeriodType.normal,
      );
    });

    test('periodType can be set to trial', () {
      expect(
        const Entitlement(
          identifier: 'p',
          isActive: true,
          productIdentifier: 'p',
          periodType: EntitlementPeriodType.trial,
        ).periodType,
        EntitlementPeriodType.trial,
      );
    });
  });

  // ── PremiumFeature ─────────────────────────────────────────────────────────

  group('PremiumFeature', () {
    test('all features have non-empty requiredEntitlement', () {
      for (final feature in PremiumFeature.values) {
        expect(
          feature.requiredEntitlement,
          isNotEmpty,
          reason: '${feature.name}.requiredEntitlement must not be empty',
        );
      }
    });

    test('all features have non-empty displayName', () {
      for (final feature in PremiumFeature.values) {
        expect(
          feature.displayName,
          isNotEmpty,
          reason: '${feature.name}.displayName must not be empty',
        );
      }
    });

    test('all features have non-empty displayDescription', () {
      for (final feature in PremiumFeature.values) {
        expect(
          feature.displayDescription,
          isNotEmpty,
          reason: '${feature.name}.displayDescription must not be empty',
        );
      }
    });

    test('fullAccess requires premium entitlement', () {
      expect(PremiumFeature.fullAccess.requiredEntitlement, 'premium');
    });

    test('advancedExport requires premium entitlement', () {
      expect(PremiumFeature.advancedExport.requiredEntitlement, 'premium');
    });
  });

  // ── CheckAccessUseCase ─────────────────────────────────────────────────────

  group('CheckAccessUseCase', () {
    Entitlement _activeEntitlement(String id) => Entitlement(
          identifier: id,
          isActive: true,
          productIdentifier: '${id}_monthly',
          expiresAt: DateTime.now().add(const Duration(days: 30)),
        );

    Entitlement _expiredEntitlement(String id) => Entitlement(
          identifier: id,
          isActive: true,
          productIdentifier: '${id}_monthly',
          expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
        );

    test('returns AccessGranted when entitlement is active', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => Ok({
          'premium': _activeEntitlement('premium'),
        }),
      );
      final result = await useCase(PremiumFeature.advancedExport);
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, isA<AccessGranted>());
    });

    test('returns AccessDenied when entitlement is missing', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => const Ok({}),
      );
      final result = await useCase(PremiumFeature.advancedExport);
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, isA<AccessDenied>());
    });

    test('returns AccessDenied when entitlement is expired', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => Ok({
          'premium': _expiredEntitlement('premium'),
        }),
      );
      final result = await useCase(PremiumFeature.advancedExport);
      expect(result.isOk, isTrue);
      final access = result.valueOrNull;
      expect(access, isA<AccessDenied>());
    });

    test('AccessDenied carries the requested feature', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => const Ok({}),
      );
      final result = await useCase(PremiumFeature.aiFeatures);
      final denied = result.valueOrNull as AccessDenied;
      expect(denied.feature, PremiumFeature.aiFeatures);
    });

    test('AccessGranted carries the active entitlement', () async {
      final entitlement = _activeEntitlement('premium');
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => Ok({'premium': entitlement}),
      );
      final result = await useCase(PremiumFeature.unlimitedStorage);
      final granted = result.valueOrNull as AccessGranted;
      expect(granted.entitlement.identifier, 'premium');
    });

    test('returns Err when fetchEntitlements fails', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async =>
            const Err(NetworkException('Network unavailable')),
      );
      final result = await useCase(PremiumFeature.fullAccess);
      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<NetworkException>());
    });

    test('returns AccessDenied when entitlement is inactive', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => const Ok({
          'premium': Entitlement(
            identifier: 'premium',
            isActive: false,
            productIdentifier: 'premium_monthly',
          ),
        }),
      );
      final result = await useCase(PremiumFeature.prioritySupport);
      expect(result.valueOrNull, isA<AccessDenied>());
    });

    test('multiple features checked independently', () async {
      final useCase = CheckAccessUseCase(
        fetchEntitlements: () async => Ok({
          'premium': _activeEntitlement('premium'),
        }),
      );
      // All features require 'premium' — should all be granted
      for (final feature in PremiumFeature.values) {
        final result = await useCase(feature);
        expect(
          result.valueOrNull,
          isA<AccessGranted>(),
          reason: '${feature.name} should be AccessGranted',
        );
      }
    });
  });

  // ── PurchaseState ──────────────────────────────────────────────────────────

  group('PurchaseState', () {
    test('default state: not loading, no error, no result', () {
      const state = PurchaseState();
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
      expect(state.lastResult, isNull);
      expect(state.didSucceed, isFalse);
    });

    test('didSucceed is true when lastResult is set and no error', () {
      final state = PurchaseState(lastResult: {'premium': const Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'p',
      )});
      expect(state.didSucceed, isTrue);
    });

    test('didSucceed is false when error is set', () {
      final state = PurchaseState(
        lastResult: {},
        error: const NetworkException('failed'),
      );
      expect(state.didSucceed, isFalse);
    });

    test('copyWith overrides isLoading', () {
      const state = PurchaseState();
      final loading = state.copyWith(isLoading: true);
      expect(loading.isLoading, isTrue);
      expect(loading.error, isNull);
    });
  });
}
