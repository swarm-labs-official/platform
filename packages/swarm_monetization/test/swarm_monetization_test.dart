// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:swarm_monetization/swarm_monetization.dart';

void main() {
  // ── Entitlement ──────────────────────────────────────────────────────────

  group('Entitlement', () {
    final now = DateTime(2026, 6, 1);
    final past = DateTime(2025, 1, 1);
    final future = DateTime(2027, 1, 1);

    test('isExpired returns false when expiresAt is null', () {
      const e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_lifetime',
      );
      expect(e.isExpired, isFalse);
    });

    test('isExpired returns true when expiresAt is in the past', () {
      final e = Entitlement(
        identifier: 'premium',
        isActive: false,
        productIdentifier: 'premium_monthly',
        expiresAt: past,
      );
      expect(e.isExpired, isTrue);
    });

    test('isExpired returns false when expiresAt is in the future', () {
      final e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_annual',
        expiresAt: future,
      );
      expect(e.isExpired, isFalse);
    });

    test('isLifetime returns true when expiresAt is null', () {
      const e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_lifetime',
      );
      expect(e.isLifetime, isTrue);
    });

    test('isLifetime returns false when expiresAt is set', () {
      final e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_annual',
        expiresAt: future,
      );
      expect(e.isLifetime, isFalse);
    });

    test('copyWith overrides specified fields', () {
      const original = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_monthly',
      );
      final copy = original.copyWith(isActive: false);
      expect(copy.identifier, 'premium');
      expect(copy.isActive, isFalse);
      expect(copy.productIdentifier, 'premium_monthly');
    });

    test('equality holds for identical values', () {
      final e1 = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_annual',
        expiresAt: now,
      );
      final e2 = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_annual',
        expiresAt: now,
      );
      expect(e1, equals(e2));
    });

    test('equality fails for different isActive', () {
      const e1 = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_monthly',
      );
      const e2 = Entitlement(
        identifier: 'premium',
        isActive: false,
        productIdentifier: 'premium_monthly',
      );
      expect(e1, isNot(equals(e2)));
    });

    test('toString contains identifier and active state', () {
      const e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_monthly',
      );
      expect(e.toString(), contains('premium'));
      expect(e.toString(), contains('true'));
    });

    test('periodType defaults to normal', () {
      const e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'monthly',
      );
      expect(e.periodType, EntitlementPeriodType.normal);
    });

    test('willRenew defaults to false', () {
      const e = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'monthly',
      );
      expect(e.willRenew, isFalse);
    });
  });

  // ── EntitlementPeriodType ────────────────────────────────────────────────

  group('EntitlementPeriodType', () {
    test('has three variants', () {
      expect(EntitlementPeriodType.values.length, 3);
    });

    test('values are normal, trial, intro', () {
      expect(
        EntitlementPeriodType.values,
        containsAll([
          EntitlementPeriodType.normal,
          EntitlementPeriodType.trial,
          EntitlementPeriodType.intro,
        ]),
      );
    });
  });

  // ── PremiumFeature ───────────────────────────────────────────────────────

  group('PremiumFeature', () {
    test('all features have a requiredEntitlement', () {
      for (final feature in PremiumFeature.values) {
        expect(feature.requiredEntitlement, isNotEmpty);
      }
    });

    test('all features have a displayName', () {
      for (final feature in PremiumFeature.values) {
        expect(feature.displayName, isNotEmpty);
      }
    });

    test('all features have a displayDescription', () {
      for (final feature in PremiumFeature.values) {
        expect(feature.displayDescription, isNotEmpty);
      }
    });

    test('fullAccess uses premium entitlement', () {
      expect(
        PremiumFeature.fullAccess.requiredEntitlement,
        'premium',
      );
    });

    test('all five features are defined', () {
      expect(PremiumFeature.values.length, 5);
    });
  });

  // ── CheckAccessUseCase ───────────────────────────────────────────────────

  group('CheckAccessUseCase', () {
    test('can be instantiated', () {
      const useCase = CheckAccessUseCase();
      expect(useCase, isNotNull);
    });
  });
}
