import 'package:dio/dio.dart';

import 'package:swarm_network/src/interceptors/auth_interceptor.dart';
import 'package:swarm_network/src/interceptors/logging_interceptor.dart';
import 'package:swarm_network/src/interceptors/retry_interceptor.dart';

/// Configuration for a [SwarmDioFactory]-created Dio client.
class SwarmDioConfig {
  /// Creates a [SwarmDioConfig].
  const SwarmDioConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
    this.tokenProvider,
    this.onUnauthorized,
    this.maxRetries = 3,
    this.logRequestBody = false,
    this.logResponseBody = false,
    this.additionalInterceptors = const [],
    this.defaultHeaders = const {},
  });

  /// Base URL for all requests (e.g. `https://api.example.com/v1`).
  final String baseUrl;

  /// Maximum time to wait while establishing a connection.
  final Duration connectTimeout;

  /// Maximum time to wait for the response body after the connection is made.
  final Duration receiveTimeout;

  /// Maximum time to wait while sending the request body.
  final Duration sendTimeout;

  /// Provides the Bearer token for [AuthInterceptor]. Pass `null` to skip
  /// authentication entirely.
  final Future<String?> Function()? tokenProvider;

  /// Called when a 401 response is received. Typically triggers sign-out or
  /// token refresh.
  final Future<void> Function()? onUnauthorized;

  /// Maximum retry attempts via [RetryInterceptor]. Set to 0 to disable.
  final int maxRetries;

  /// Whether to log request bodies. **Disable in production** to avoid PII.
  final bool logRequestBody;

  /// Whether to log response bodies. **Disable in production**.
  final bool logResponseBody;

  /// Additional interceptors appended after the standard set.
  final List<Interceptor> additionalInterceptors;

  /// Default headers added to every request (e.g. `X-App-Version`).
  final Map<String, String> defaultHeaders;
}

/// Factory that produces a fully configured [Dio] client.
///
/// Sets up standard interceptors in the correct order:
/// 1. [LoggingInterceptor] — log before any mutation
/// 2. [AuthInterceptor] — attach auth header
/// 3. [RetryInterceptor] — retry on failure
/// 4. User-supplied interceptors
///
/// ```dart
/// final dio = SwarmDioFactory.create(
///   config: SwarmDioConfig(
///     baseUrl: 'https://api.example.com/v1',
///     tokenProvider: () async => LocalStorage.getString('auth_token'),
///     onUnauthorized: authService.signOut,
///   ),
/// );
/// ```
abstract final class SwarmDioFactory {
  /// Creates a [Dio] instance configured for production use.
  static Dio create({required SwarmDioConfig config}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          ...config.defaultHeaders,
        },
      ),
    );

    // Order matters: log first so we see the raw request, then auth, then retry.
    dio.interceptors.addAll([
      LoggingInterceptor(
        logRequestBody: config.logRequestBody,
        logResponseBody: config.logResponseBody,
      ),
      if (config.tokenProvider != null)
        AuthInterceptor(
          tokenProvider: config.tokenProvider!,
          onUnauthorized: config.onUnauthorized,
        ),
      if (config.maxRetries > 0)
        RetryInterceptor(dio: dio, maxRetries: config.maxRetries),
      ...config.additionalInterceptors,
    ]);

    return dio;
  }
}
