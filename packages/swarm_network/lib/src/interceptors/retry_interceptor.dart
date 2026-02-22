import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:swarm_core/swarm_core.dart';

/// Dio interceptor that retries failed requests with exponential back-off.
///
/// Retries are attempted for connection errors and 5xx server responses.
/// 4xx client errors are never retried — they indicate a request problem
/// that won't resolve by trying again.
///
/// Back-off formula: `baseDelay * 2^attempt + jitter`
/// - Attempt 1: ~1 s
/// - Attempt 2: ~2 s
/// - Attempt 3: ~4 s
///
/// ```dart
/// dio.interceptors.add(
///   RetryInterceptor(dio: dio, maxRetries: 3),
/// );
/// ```
class RetryInterceptor extends Interceptor {
  /// Creates a [RetryInterceptor].
  ///
  /// [dio] — the Dio instance this interceptor is attached to.
  ///   Required to re-issue requests.
  ///
  /// [maxRetries] — maximum retry attempts. Default: 3.
  ///
  /// [baseDelay] — initial back-off delay. Default: 1 second.
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 1),
  });

  /// The Dio client used to re-issue requests.
  final Dio dio;

  /// Maximum number of retry attempts before propagating the error.
  final int maxRetries;

  /// Base delay for exponential back-off.
  final Duration baseDelay;

  static const String _retryCountKey = 'x-retry-count';
  static final math.Random _random = math.Random();

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final retryCount =
        (err.requestOptions.extra[_retryCountKey] as int?) ?? 0;

    if (!_shouldRetry(err) || retryCount >= maxRetries) {
      handler.next(err);
      return;
    }

    final attempt = retryCount + 1;
    final delay = _backOffDelay(attempt);

    AppLogger.warn(
      'RetryInterceptor: attempt $attempt/$maxRetries '
      'after ${delay.inMilliseconds}ms for '
      '${err.requestOptions.method} ${err.requestOptions.uri}',
      name: 'RetryInterceptor',
    );

    await Future<void>.delayed(delay);

    final options = err.requestOptions.copyWith(
      extra: {
        ...err.requestOptions.extra,
        _retryCountKey: attempt,
      },
    );

    try {
      final response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    }
  }

  /// Returns `true` when the error warrants a retry.
  ///
  /// Retries: connection errors, timeouts, 5xx server errors, 429 rate limits.
  /// Never retries: 4xx client errors (except 429) and cancelled requests.
  bool _shouldRetry(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout =>
        true,
      DioExceptionType.badResponse => _isRetriableStatus(
          error.response?.statusCode,
        ),
      _ => false,
    };
  }

  bool _isRetriableStatus(int? statusCode) {
    if (statusCode == null) return false;
    return statusCode == 429 || statusCode >= 500;
  }

  Duration _backOffDelay(int attempt) {
    final exponential = baseDelay * math.pow(2, attempt - 1).toInt();
    // Add up to 500 ms of jitter to avoid thundering herd
    final jitter = Duration(milliseconds: _random.nextInt(500));
    return exponential + jitter;
  }
}
