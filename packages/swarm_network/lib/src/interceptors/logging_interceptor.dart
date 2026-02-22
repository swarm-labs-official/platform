import 'package:dio/dio.dart';
import 'package:swarm_core/swarm_core.dart';

/// Dio interceptor that logs requests, responses, and errors via [AppLogger].
///
/// In production builds, set [AppLogger.minimumLevel] to [LogLevel.warn] to
/// suppress verbose request/response logs without removing the interceptor.
///
/// ```dart
/// dio.interceptors.add(const LoggingInterceptor());
/// ```
class LoggingInterceptor extends Interceptor {
  /// Creates a [LoggingInterceptor].
  ///
  /// [logRequestBody] — whether to include the request body in logs.
  ///   Disable in production to avoid logging PII. Default: `false`.
  ///
  /// [logResponseBody] — whether to include the response body in logs.
  ///   Disable in production to reduce log volume. Default: `false`.
  const LoggingInterceptor({
    this.logRequestBody = false,
    this.logResponseBody = false,
  });

  /// Whether to log the request body. Disable in production to avoid PII.
  final bool logRequestBody;

  /// Whether to log the response body. Disable in production.
  final bool logResponseBody;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final buffer = StringBuffer()
      ..write('→ ${options.method} ${options.uri}');
    if (logRequestBody && options.data != null) {
      buffer.write('\n  body: ${options.data}');
    }
    AppLogger.debug(buffer.toString(), name: 'HTTP');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final buffer = StringBuffer()
      ..write(
        '← ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}',
      );
    if (logResponseBody && response.data != null) {
      buffer.write('\n  body: ${response.data}');
    }
    AppLogger.debug(buffer.toString(), name: 'HTTP');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.warn(
      '✗ ${err.requestOptions.method} ${err.requestOptions.uri} '
      '— ${err.type.name}: ${err.message}',
      name: 'HTTP',
      error: err,
    );
    handler.next(err);
  }
}
