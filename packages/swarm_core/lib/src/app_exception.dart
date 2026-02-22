/// Base exception class for all Swarm Platform errors.
///
/// Extend this class to create domain-specific exceptions:
/// ```dart
/// class NetworkException extends AppException {
///   const NetworkException(super.message, {super.cause, this.statusCode});
///   final int? statusCode;
/// }
/// ```
class AppException implements Exception {
  /// Creates an [AppException] with a human-readable [message].
  ///
  /// Optionally pass the original [cause] (another exception or error) to
  /// preserve the root cause for logging.
  const AppException(this.message, {this.cause});

  /// Human-readable description of the error.
  final String message;

  /// The underlying cause, if any (e.g. a caught [Exception] or [Error]).
  final Object? cause;

  @override
  String toString() => cause != null
      ? 'AppException($message, cause: $cause)'
      : 'AppException($message)';
}

/// Thrown when a network operation fails.
class NetworkException extends AppException {
  /// Creates a [NetworkException].
  const NetworkException(super.message, {super.cause, this.statusCode});

  /// HTTP status code, if available.
  final int? statusCode;
}

/// Thrown when a validation rule is violated.
class ValidationException extends AppException {
  /// Creates a [ValidationException].
  const ValidationException(super.message, {super.cause, this.field});

  /// The field that failed validation, if applicable.
  final String? field;
}

/// Thrown when an operation is not permitted for the current user/state.
class UnauthorizedException extends AppException {
  /// Creates an [UnauthorizedException].
  const UnauthorizedException(super.message, {super.cause});
}

/// Thrown when a requested resource does not exist.
class NotFoundException extends AppException {
  /// Creates a [NotFoundException].
  const NotFoundException(super.message, {super.cause});
}
