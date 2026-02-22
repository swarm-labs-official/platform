import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:swarm_analytics/swarm_analytics.dart';

class MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

void main() {
  late MockFirebaseAnalytics mockAnalytics;

  setUp(() {
    mockAnalytics = MockFirebaseAnalytics();
    SwarmAnalytics.setInstance(mockAnalytics);
  });

  // ── AnalyticsEvent taxonomy ────────────────────────────────────────────────

  group('AnalyticsEvent', () {
    test('all events have non-empty firebaseName', () {
      for (final event in AnalyticsEvent.values) {
        expect(
          event.firebaseName,
          isNotEmpty,
          reason: '${event.name}.firebaseName must not be empty',
        );
      }
    });

    test('all firebaseNames are max 40 characters', () {
      for (final event in AnalyticsEvent.values) {
        expect(
          event.firebaseName.length,
          lessThanOrEqualTo(40),
          reason:
              '${event.name}.firebaseName "${event.firebaseName}" exceeds 40 chars',
        );
      }
    });

    test('all firebaseNames are snake_case with no spaces', () {
      final snakeCasePattern = RegExp(r'^[a-z][a-z0-9_]*$');
      for (final event in AnalyticsEvent.values) {
        expect(
          snakeCasePattern.hasMatch(event.firebaseName),
          isTrue,
          reason:
              '${event.name}.firebaseName "${event.firebaseName}" is not snake_case',
        );
      }
    });

    test('all firebaseNames are unique', () {
      final names = AnalyticsEvent.values.map((e) => e.firebaseName).toList();
      final uniqueNames = names.toSet();
      expect(
        names.length,
        uniqueNames.length,
        reason: 'Duplicate firebaseNames found in AnalyticsEvent',
      );
    });

    test('key event names match expected values', () {
      expect(AnalyticsEvent.screenViewed.firebaseName, 'screen_view');
      expect(AnalyticsEvent.signUpCompleted.firebaseName, 'sign_up');
      expect(AnalyticsEvent.purchaseCompleted.firebaseName, 'purchase');
      expect(AnalyticsEvent.paywallViewed.firebaseName, 'paywall_viewed');
    });
  });

  // ── AnalyticsParam ─────────────────────────────────────────────────────────

  group('AnalyticsParam', () {
    test('screenName constant is correct', () {
      expect(AnalyticsParam.screenName, 'screen_name');
    });

    test('currency constant is correct', () {
      expect(AnalyticsParam.currency, 'currency');
    });

    test('all constants are non-empty strings', () {
      final constants = [
        AnalyticsParam.screenName,
        AnalyticsParam.screenClass,
        AnalyticsParam.method,
        AnalyticsParam.itemId,
        AnalyticsParam.currency,
        AnalyticsParam.value,
        AnalyticsParam.contentType,
        AnalyticsParam.transactionId,
        AnalyticsParam.source,
        AnalyticsParam.durationSeconds,
        AnalyticsParam.stepNumber,
        AnalyticsParam.rating,
        AnalyticsParam.errorMessage,
        AnalyticsParam.success,
      ];
      for (final c in constants) {
        expect(c, isNotEmpty);
      }
    });
  });

  // ── SwarmAnalytics.track ───────────────────────────────────────────────────

  group('SwarmAnalytics.track', () {
    setUp(() {
      when(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});
    });

    test('calls logEvent with correct firebase name', () async {
      await SwarmAnalytics.track(AnalyticsEvent.appOpened);
      verify(
        () => mockAnalytics.logEvent(
          name: 'app_opened',
          parameters: null,
        ),
      ).called(1);
    });

    test('passes parameters to logEvent', () async {
      await SwarmAnalytics.track(
        AnalyticsEvent.purchaseCompleted,
        params: {
          AnalyticsParam.itemId: 'premium_monthly',
          AnalyticsParam.currency: 'USD',
          AnalyticsParam.value: 9.99,
        },
      );
      verify(
        () => mockAnalytics.logEvent(
          name: 'purchase',
          parameters: {
            AnalyticsParam.itemId: 'premium_monthly',
            AnalyticsParam.currency: 'USD',
            AnalyticsParam.value: 9.99,
          },
        ),
      ).called(1);
    });

    test('truncates string params longer than 100 chars', () async {
      final longString = 'a' * 150;
      await SwarmAnalytics.track(
        AnalyticsEvent.errorDisplayed,
        params: {AnalyticsParam.errorMessage: longString},
      );

      final captured = verify(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: captureAny(named: 'parameters'),
        ),
      ).captured.single as Map<String, Object>?;

      final truncated = captured![AnalyticsParam.errorMessage] as String;
      expect(truncated.length, 100);
    });

    test('does not throw when logEvent fails', () async {
      when(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenThrow(Exception('Firebase unavailable'));

      // Should swallow the error
      await expectLater(
        SwarmAnalytics.track(AnalyticsEvent.appOpened),
        completes,
      );
    });
  });

  // ── SwarmAnalytics.trackScreen ─────────────────────────────────────────────

  group('SwarmAnalytics.trackScreen', () {
    setUp(() {
      when(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});
    });

    test('logs screen_view event with correct params', () async {
      await SwarmAnalytics.trackScreen(
        screenName: 'home',
        screenClass: 'HomeScreen',
      );
      verify(
        () => mockAnalytics.logEvent(
          name: 'screen_view',
          parameters: {
            AnalyticsParam.screenName: 'home',
            AnalyticsParam.screenClass: 'HomeScreen',
          },
        ),
      ).called(1);
    });

    test('omits screenClass when null', () async {
      await SwarmAnalytics.trackScreen(screenName: 'splash');
      final captured = verify(
        () => mockAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: captureAny(named: 'parameters'),
        ),
      ).captured.single as Map<String, Object>?;
      expect(captured?.containsKey(AnalyticsParam.screenClass), isFalse);
    });
  });

  // ── SwarmAnalytics.setUser / reset ─────────────────────────────────────────

  group('SwarmAnalytics.setUser and reset', () {
    test('setUser calls setUserId on analytics instance', () async {
      when(() => mockAnalytics.setUserId(id: any(named: 'id')))
          .thenAnswer((_) async {});
      await SwarmAnalytics.setUser('user-123');
      verify(() => mockAnalytics.setUserId(id: 'user-123')).called(1);
    });

    test('reset clears the user ID', () async {
      when(() => mockAnalytics.setUserId(id: any(named: 'id')))
          .thenAnswer((_) async {});
      await SwarmAnalytics.reset();
      verify(() => mockAnalytics.setUserId(id: null)).called(1);
    });
  });

  // ── SwarmAnalytics before init ─────────────────────────────────────────────

  group('SwarmAnalytics before initialisation', () {
    setUp(() {
      // Reset the internal instance to simulate a pre-init state
      SwarmAnalytics.setInstance(mockAnalytics);
    });

    test('track completes without throwing even if logEvent is not configured',
        () async {
      await expectLater(
        SwarmAnalytics.track(AnalyticsEvent.appOpened),
        completes,
      );
    });
  });
}
