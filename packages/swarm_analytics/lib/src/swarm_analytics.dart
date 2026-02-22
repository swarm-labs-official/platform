import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:swarm_core/swarm_core.dart';

import 'analytics_event.dart';
import 'analytics_param.dart';

/// Swarm Platform Firebase Analytics wrapper.
///
/// Provides a typed, org-wide API for event tracking built on top of
/// [FirebaseAnalytics]. All event names and parameter keys come from
/// [AnalyticsEvent] and [AnalyticsParam] to ensure consistency.
///
/// **Initialisation (call once, after `Firebase.initializeApp()`):**
/// ```dart
/// SwarmAnalytics.init(userId: authenticatedUser.id);
/// ```
///
/// **Tracking events:**
/// ```dart
/// SwarmAnalytics.track(AnalyticsEvent.screenViewed, params: {
///   AnalyticsParam.screenName: 'home',
///   AnalyticsParam.screenClass: 'HomeScreen',
/// });
/// ```
///
/// **Resetting on sign-out:**
/// ```dart
/// await SwarmAnalytics.reset();
/// ```
abstract final class SwarmAnalytics {
  static FirebaseAnalytics? _instance;

  /// Initialises [SwarmAnalytics] with the default [FirebaseAnalytics] instance.
  ///
  /// [userId] — the authenticated user's ID. Pass `null` for anonymous users.
  ///
  /// **Must be called after `Firebase.initializeApp()`.**
  static Future<void> init({String? userId}) async {
    _instance = FirebaseAnalytics.instance;
    if (userId != null) {
      await _instance!.setUserId(id: userId);
    }
    AppLogger.info(
      'SwarmAnalytics initialised${userId != null ? ' (user: $userId)' : ' (anonymous)'}',
      name: 'SwarmAnalytics',
    );
  }

  /// Visible for testing — allows injecting a mock [FirebaseAnalytics].
  // ignore: use_setters_to_change_properties
  static void setInstance(FirebaseAnalytics instance) {
    _instance = instance;
  }

  /// Tracks an [AnalyticsEvent] with optional [params].
  ///
  /// Swallows and logs failures so a tracking error never propagates to the
  /// caller — analytics must never be a crash vector.
  ///
  /// [event] — one of the org-wide [AnalyticsEvent] values.
  /// [params] — optional parameter map using [AnalyticsParam] keys.
  static Future<void> track(
    AnalyticsEvent event, {
    Map<String, Object>? params,
  }) async {
    if (_instance == null) {
      AppLogger.warn(
        'SwarmAnalytics.track called before init(). Event "${event.firebaseName}" dropped.',
        name: 'SwarmAnalytics',
      );
      return;
    }
    try {
      await _instance!.logEvent(
        name: event.firebaseName,
        parameters: params != null ? _sanitize(params) : null,
      );
      AppLogger.debug(
        'track: ${event.firebaseName} ${params ?? ''}',
        name: 'SwarmAnalytics',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to track event "${event.firebaseName}"',
        name: 'SwarmAnalytics',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Records a screen view. Equivalent to [track] with [AnalyticsEvent.screenViewed].
  ///
  /// [screenName] — the route or screen name.
  /// [screenClass] — the widget class name.
  static Future<void> trackScreen({
    required String screenName,
    String? screenClass,
  }) =>
      track(
        AnalyticsEvent.screenViewed,
        params: {
          AnalyticsParam.screenName: screenName,
          if (screenClass != null)
            AnalyticsParam.screenClass: screenClass,
        },
      );

  /// Sets the authenticated user ID for all subsequent events.
  ///
  /// Call this when the user signs in. Call [reset] on sign-out.
  static Future<void> setUser(String userId) async {
    if (_instance == null) return;
    try {
      await _instance!.setUserId(id: userId);
    } catch (e, st) {
      AppLogger.error(
        'Failed to set analytics user',
        name: 'SwarmAnalytics',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Clears the user ID. Call this when the user signs out.
  static Future<void> reset() async {
    if (_instance == null) return;
    try {
      await _instance!.setUserId(id: null);
    } catch (e, st) {
      AppLogger.error(
        'Failed to reset analytics user',
        name: 'SwarmAnalytics',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Sanitises parameter values for Firebase.
  ///
  /// Firebase accepts: String, int, double, bool.
  /// Truncates strings to 100 characters to avoid Firebase's 100-char limit.
  static Map<String, Object> _sanitize(Map<String, Object> params) {
    const maxStringLength = 100;
    return params.map((key, value) {
      if (value is String && value.length > maxStringLength) {
        return MapEntry(key, value.substring(0, maxStringLength));
      }
      return MapEntry(key, value);
    });
  }
}
