import 'package:dio/dio.dart';
import 'package:swarm_core/swarm_core.dart';

/// Maps Dio exceptions and HTTP status codes to typed [AppException] subtypes.
///
/// This is the single place in the codebase that knows about Dio. All other
/// layers deal only with [AppException] and its subtypes.
///
/// ```dart
/// try {
///   final response = await dio.get('/endpoint');
///   return Ok(parse(response.data));
/// } on DioException catch (e, st) {
///   return Err(NetworkExceptionMapper.fromDioException(e, st));
/// }
/// ```
abstract final class NetworkExceptionMapper {
  /// Maps a [DioException] to the most specific [AppException] subtype.
  static AppException fromDioException(
    DioException error, [
    StackTrace? stackTrace,
  ]) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        NetworkException(
          'Request timed out. Please check your connection and try again.',
          cause: error,
          statusCode: null,
        ),
      DioExceptionType.connectionError => NetworkException(
          'Could not connect to the server. Please check your internet connection.',
          cause: error,
          statusCode: null,
        ),
      DioExceptionType.badResponse => _fromStatusCode(
          error.response?.statusCode,
          error.response?.data,
          error,
        ),
      DioExceptionType.cancel => NetworkException(
          'Request was cancelled.',
          cause: error,
          statusCode: null,
        ),
      _ => NetworkException(
          'An unexpected network error occurred.',
          cause: error,
          statusCode: null,
        ),
    };
  }

  /// Maps an HTTP status code to a typed [AppException].
  ///
  /// Covers the most common HTTP error semantics:
  /// - 400 → [ValidationException]
  /// - 401 → [UnauthorizedException]
  /// - 403 → [UnauthorizedException] (forbidden)
  /// - 404 → [NotFoundException]
  /// - 422 → [ValidationException] (unprocessable entity)
  /// - 4xx → [NetworkException]
  /// - 5xx → [NetworkException] (server error)
  static AppException fromStatusCode(
    int statusCode, {
    Object? responseBody,
    Object? cause,
  }) =>
      _fromStatusCode(statusCode, responseBody, cause);

  static AppException _fromStatusCode(
    int? statusCode,
    Object? body,
    Object? cause,
  ) {
    final message = _extractMessage(body);
    return switch (statusCode) {
      400 => ValidationException(
          message ?? 'Invalid request.',
          cause: cause,
        ),
      401 => UnauthorizedException(
          message ?? 'Authentication required. Please sign in.',
          cause: cause,
        ),
      403 => UnauthorizedException(
          message ?? 'You do not have permission to perform this action.',
          cause: cause,
        ),
      404 => NotFoundException(
          message ?? 'The requested resource was not found.',
          cause: cause,
        ),
      408 => NetworkException(
          'Request timed out.',
          cause: cause,
          statusCode: 408,
        ),
      422 => ValidationException(
          message ?? 'The submitted data is invalid.',
          cause: cause,
        ),
      429 => NetworkException(
          'Too many requests. Please slow down.',
          cause: cause,
          statusCode: 429,
        ),
      _ when (statusCode ?? 0) >= 500 => NetworkException(
          'A server error occurred. Please try again later.',
          cause: cause,
          statusCode: statusCode,
        ),
      _ => NetworkException(
          message ?? 'An unexpected error occurred (HTTP $statusCode).',
          cause: cause,
          statusCode: statusCode,
        ),
    };
  }

  /// Attempts to extract a human-readable message from a response body.
  ///
  /// Checks common API response shapes:
  /// `{ "message": "..." }`, `{ "error": "..." }`, `{ "detail": "..." }`
  static String? _extractMessage(Object? body) {
    if (body == null) return null;
    if (body is String && body.isNotEmpty) return body;
    if (body is Map) {
      for (final key in ['message', 'error', 'detail', 'description']) {
        final value = body[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }
}
