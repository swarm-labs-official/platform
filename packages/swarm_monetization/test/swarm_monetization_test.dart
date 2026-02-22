import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:swarm_monetization/swarm_monetization.dart';

class _MockRevenueCatService extends Mock implements RevenueCatService {}

void main() {
  group('CheckAccessUseCase', () {
    late _MockRevenueCatService mockService;
    late CheckAccessUseCase useCase;

    setUp(() {
      mockService = _MockRevenueCatService();
      useCase = CheckAccessUseCase(mockService);
    });

    test('returns true when service reports entitlement as active', () async {
      when(() => mockService.hasEntitlement('premium'))
          .thenAnswer((_) async => true);

      final result = await useCase(PremiumFeature.fullAccess);

      expect(result, isTrue);
      verify(() => mockService.hasEntitlement('premium')).called(1);
    });

    test('returns false when user lacks the required entitlement', () async {
      when(() => mockService.hasEntitlement('premium'))
          .thenAnswer((_) async => false);

      final result = await useCase(PremiumFeature.aiFeatures);

      expect(result, isFalse);
    });
  });

  group('Entitlement', () {
    test('isExpired is false for a non-expired entitlement', () {
      final ent = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_monthly',
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(ent.isExpired, isFalse);
    });

    test('isExpired is true for an expired entitlement', () {
      final ent = Entitlement(
        identifier: 'premium',
        isActive: false,
        productIdentifier: 'premium_monthly',
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(ent.isExpired, isTrue);
    });

    test('isLifetime is true when expiresAt is null', () {
      const ent = Entitlement(
        identifier: 'premium',
        isActive: true,
        productIdentifier: 'premium_lifetime',
      );
      expect(ent.isLifetime, isTrue);
    });
  });

  group('PremiumFeature', () {
    test('all features specify a non-empty requiredEntitlement', () {
      for (final feature in PremiumFeature.values) {
        expect(
          feature.requiredEntitlement,
          isNotEmpty,
          reason: '${feature.name} must have a non-empty entitlement ID',
        );
      }
    });
  });

  group('hasAccessProvider', () {
    test('returns true via provider when service grants entitlement', () async {
      final mockService = _MockRevenueCatService();
      when(() => mockService.hasEntitlement('premium'))
          .thenAnswer((_) async => true);

      final container = ProviderContainer(
        overrides: [
          revenueCatServiceProvider.overrideWithValue(mockService),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(
        hasAccessProvider(PremiumFeature.fullAccess).future,
      );
      expect(result, isTrue);
    });
  });
}
