import 'dart:developer' as dev;

/// Log severity level.
enum LogLevel {
  /// Verbose diagnostic information — debug builds only.
  debug,

  /// Informational messages about normal application flow.
  info,

  /// Something unexpected happened but the app can continue.
  warn,

  /// A serious error that may require attention.
  error,
}

/// Swarm Platform structured logger.
///
/// Wraps [dart:developer.log] for structured, filterable output.
/// Use the static convenience methods instead of [print] throughout the app.
///
/// ```dart
/// AppLogger.info('User logged in', name: 'AuthService');
/// AppLogger.error('Failed to load data', error: e, name: 'DataRepo');
/// ```
abstract final class AppLogger {
  /// The minimum level that will be emitted. Defaults to [LogLevel.debug].
  ///
  /// Override in production builds to suppress debug/info noise:
  /// ```dart
  /// AppLogger.minimumLevel = LogLevel.warn;
  /// ```
  static LogLevel minimumLevel = LogLevel.debug;

  static bool _shouldLog(LogLevel level) => level.index >= minimumLevel.index;

  static String _prefix(LogLevel level) => switch (level) {
        LogLevel.debug => '🔍 DEBUG',
        LogLevel.info => 'ℹ️  INFO',
        LogLevel.warn => '⚠️  WARN',
        LogLevel.error => '🔴 ERROR',
      };

  /// Logs a debug-level message.
  ///
  /// [message] — the log message.
  /// [name] — optional tag to identify the source (e.g. class name).
  /// [error] — optional associated error or exception.
  /// [stackTrace] — optional stack trace.
  static void debug(
    String message, {
    String name = 'App',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _log(
        LogLevel.debug,
        message,
        name: name,
        error: error,
        stackTrace: stackTrace,
      );

  /// Logs an info-level message.
  static void info(
    String message, {
    String name = 'App',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _log(
        LogLevel.info,
        message,
        name: name,
        error: error,
        stackTrace: stackTrace,
      );

  /// Logs a warning-level message.
  static void warn(
    String message, {
    String name = 'App',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _log(
        LogLevel.warn,
        message,
        name: name,
        error: error,
        stackTrace: stackTrace,
      );

  /// Logs an error-level message.
  static void error(
    String message, {
    String name = 'App',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _log(
        LogLevel.error,
        message,
        name: name,
        error: error,
        stackTrace: stackTrace,
      );

  static void _log(
    LogLevel level,
    String message, {
    required String name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_shouldLog(level)) return;
    dev.log(
      '${_prefix(level)} $message',
      name: name,
      error: error,
      stackTrace: stackTrace,
      level: _dartLevel(level),
      time: DateTime.now(),
    );
  }

  static int _dartLevel(LogLevel level) => switch (level) {
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warn => 900,
        LogLevel.error => 1000,
      };
}
