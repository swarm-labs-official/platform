import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:swarm_core/swarm_core.dart';

/// Swarm Platform Crashlytics wiring.
///
/// Initialises Firebase Crashlytics and installs Flutter-level and Dart-level
/// error handlers that route all unhandled exceptions to Crashlytics in
/// production builds.
///
/// **Setup (call once, after `Firebase.initializeApp()`):**
/// ```dart
/// // main.dart
/// await SwarmCrashlytics.init();
/// ```
///
/// **Manual error recording:**
/// ```dart
/// SwarmCrashlytics.record(
///   error,
///   stackTrace: st,
///   reason: 'Failed to parse user response',
/// );
/// ```
abstract final class SwarmCrashlytics {
  static FirebaseCrashlytics? _instance;

  /// Initialises Crashlytics and installs error handlers.
  ///
  /// In debug builds, Crashlytics is disabled so errors surface in the console
  /// instead of being swallowed. In release/profile builds, all unhandled
  /// errors are forwarded to Crashlytics.
  static Future<void> init() async {
    final crashlytics = FirebaseCrashlytics.instance;
    _instance = crashlytics;

    // In debug mode, disable Crashlytics to keep the console clean.
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

    // Route Flutter framework errors (e.g. layout overflow, null pointer in
    // widget tree) to Crashlytics.
    FlutterError.onError = (details) {
      AppLogger.error(
        'Flutter error: ${details.exceptionAsString()}',
        name: 'SwarmCrashlytics',
        error: details.exception,
        stackTrace: details.stack,
      );
      if (!kDebugMode) {
        crashlytics.recordFlutterFatalError(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    // Route Dart isolate errors (Platform.catch-all) to Crashlytics.
    PlatformDispatcher.instance.onError = (error, stack) {
      AppLogger.error(
        'Unhandled Dart error',
        name: 'SwarmCrashlytics',
        error: error,
        stackTrace: stack,
      );
      if (!kDebugMode) {
        crashlytics.recordError(error, stack, fatal: true);
      }
      return true;
    };

    AppLogger.info(
      'SwarmCrashlytics initialised '
      '(collection: ${!kDebugMode ? "enabled" : "disabled in debug"})',
      name: 'SwarmCrashlytics',
    );
  }

  /// Visible for testing — allows injecting a mock [FirebaseCrashlytics].
  // ignore: use_setters_to_change_properties
  static void setInstance(FirebaseCrashlytics instance) {
    _instance = instance;
  }

  /// Records a non-fatal error to Crashlytics.
  ///
  /// Use for errors that are caught and handled but should still be tracked
  /// (e.g. a failed API call that was gracefully surfaced to the user).
  ///
  /// [error] — the caught exception or error object.
  /// [stackTrace] — the stack trace at the point of capture.
  /// [reason] — human-readable context explaining where/why this happened.
  /// [fatal] — set `true` for errors that represent an unrecoverable state.
  static void record(
    Object error, {
    StackTrace? stackTrace,
    String? reason,
    bool fatal = false,
  }) {
    AppLogger.error(
      'Recording to Crashlytics${reason != null ? ": $reason" : ""}',
      name: 'SwarmCrashlytics',
      error: error,
      stackTrace: stackTrace,
    );
    if (_instance == null || kDebugMode) return;
    _instance!.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  /// Sets a custom key-value pair on the current Crashlytics session.
  ///
  /// Useful for attaching app state context to crash reports.
  /// Keys must be non-empty strings ≤ 64 characters.
  static Future<void> setCustomKey(String key, Object value) async {
    if (_instance == null) return;
    try {
      await _instance!.setCustomKey(key, value);
    } catch (e) {
      AppLogger.warn(
        'Failed to set Crashlytics key "$key"',
        name: 'SwarmCrashlytics',
        error: e,
      );
    }
  }

  /// Attaches the authenticated user ID to crash reports.
  ///
  /// Call this after sign-in. Call [clearUser] on sign-out.
  static Future<void> setUser(String userId) async {
    if (_instance == null) return;
    try {
      await _instance!.setUserIdentifier(userId);
    } catch (e) {
      AppLogger.warn(
        'Failed to set Crashlytics user',
        name: 'SwarmCrashlytics',
        error: e,
      );
    }
  }

  /// Clears the user identifier from crash reports.
  static Future<void> clearUser() => setUser('');
}
