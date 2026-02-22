import 'package:dio/dio.dart';
import 'package:swarm_core/swarm_core.dart';

/// Dio interceptor that attaches a Bearer token to every outgoing request.
///
/// The token is fetched lazily via [tokenProvider] on each request, which
/// means a refreshed token is always used without restarting the client.
///
/// ```dart
/// dio.interceptors.add(
///   AuthInterceptor(
///     tokenProvider: () async => LocalStorage.getString('auth_token'),
///   ),
/// );
/// ```
class AuthInterceptor extends Interceptor {
  /// Creates an [AuthInterceptor].
  ///
  /// [tokenProvider] — async callback that returns the current Bearer token,
  ///   or `null` to skip the header (e.g. for unauthenticated endpoints).
  ///
  /// [onUnauthorized] — optional callback invoked when the server responds
  ///   with 401. Use to trigger token refresh or sign-out.
  const AuthInterceptor({
    required this.tokenProvider,
    this.onUnauthorized,
  });

  /// Provides the current authentication token.
  ///
  /// Return `null` to skip authentication for a specific request.
  final Future<String?> Function() tokenProvider;

  /// Called when a 401 response is received.
  ///
  /// Useful for triggering a token refresh flow or redirecting to sign-in.
  final Future<void> Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await tokenProvider();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e, st) {
      AppLogger.warn(
        'AuthInterceptor: failed to fetch token',
        name: 'AuthInterceptor',
        error: e,
        stackTrace: st,
      );
      // Continue without auth header — let the server return 401 if needed.
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && onUnauthorized != null) {
      AppLogger.warn(
        'AuthInterceptor: received 401 — invoking onUnauthorized',
        name: 'AuthInterceptor',
      );
      try {
        await onUnauthorized!();
      } catch (e, st) {
        AppLogger.error(
          'AuthInterceptor: onUnauthorized callback failed',
          name: 'AuthInterceptor',
          error: e,
          stackTrace: st,
        );
      }
    }
    handler.next(err);
  }
}
