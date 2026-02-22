import 'package:swarm_core/swarm_core.dart';

/// A typed API response wrapping [Result].
///
/// [ApiResponse] is an alias for `Result<T, AppException>` that carries the
/// HTTP status code alongside the result, enabling callers to inspect the raw
/// status when needed without breaking the [Result] abstraction.
///
/// ```dart
/// final ApiResponse<List<User>> response = await repo.getUsers();
/// switch (response) {
///   case Ok(:final value):
///     // value is List<User>
///   case Err(:final error):
///     // error is AppException (NetworkException, etc.)
/// }
/// ```
typedef ApiResponse<T> = Result<T, AppException>;

/// Convenience factory for successful [ApiResponse] values.
///
/// ```dart
/// return ApiSuccess(parsedUser);
/// ```
typedef ApiSuccess<T> = Ok<T, AppException>;

/// Convenience factory for failed [ApiResponse] values.
///
/// ```dart
/// return ApiFailure(NetworkException('Timeout', statusCode: 408));
/// ```
typedef ApiFailure<T> = Err<T, AppException>;

/// HTTP metadata attached to a network response.
///
/// Repository implementations may return [ApiMetadata] alongside the typed
/// result when callers need to inspect headers, pagination cursors, or the
/// raw status code.
class ApiMetadata {
  /// Creates [ApiMetadata].
  const ApiMetadata({
    required this.statusCode,
    this.headers = const {},
    this.requestId,
  });

  /// HTTP status code returned by the server.
  final int statusCode;

  /// Response headers. Empty map when not available.
  final Map<String, String> headers;

  /// Server-provided request/trace ID for debugging, if present.
  final String? requestId;

  @override
  String toString() =>
      'ApiMetadata(statusCode: $statusCode, requestId: $requestId)';
}
