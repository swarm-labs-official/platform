import 'package:dio/dio.dart';
import 'package:swarm_core/swarm_core.dart';

import 'package:swarm_network/src/api_response.dart';
import 'package:swarm_network/src/network_exception_mapper.dart';

/// Base class for all repository implementations that perform HTTP requests.
///
/// Provides typed `get`, `post`, `put`, `patch`, and `delete` helpers that
/// automatically map Dio responses to [ApiResponse] and translate exceptions
/// into [AppException] subtypes via [NetworkExceptionMapper].
///
/// **Usage:**
/// ```dart
/// class UserRepository extends SwarmBaseRepository {
///   UserRepository(super.dio);
///
///   Future<ApiResponse<User>> getUser(String id) =>
///       get('/users/$id', fromJson: User.fromJson);
///
///   Future<ApiResponse<User>> updateUser(String id, Map<String, dynamic> body) =>
///       put('/users/$id', body: body, fromJson: User.fromJson);
///
///   Future<ApiResponse<List<User>>> listUsers() =>
///       getList('/users', fromJson: User.fromJson);
/// }
/// ```
///
/// **Extension:**
/// Add domain-specific helpers by extending this class further. For example,
/// a `PaginatedRepository` could add `getPaginated` that handles cursor-based
/// pagination using the same `fromJson` pattern.
abstract class SwarmBaseRepository {
  /// Creates a [SwarmBaseRepository] backed by [dio].
  const SwarmBaseRepository(this.dio);

  /// The Dio client. Produced by [SwarmDioFactory].
  final Dio dio;

  // ── GET ────────────────────────────────────────────────────────────────────

  /// Performs a GET request and maps the response body to [T].
  ///
  /// [path] — path relative to the Dio base URL.
  /// [fromJson] — factory that deserializes the JSON map to [T].
  /// [queryParameters] — optional query string parameters.
  Future<ApiResponse<T>> get<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _request(
        () => dio.get<dynamic>(
          path,
          queryParameters: queryParameters,
          options: options,
        ),
        fromJson: fromJson,
      );

  /// Performs a GET request and maps the response body to `List<T>`.
  ///
  /// Expects the root-level response to be a JSON array.
  Future<ApiResponse<List<T>>> getList<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _requestList(
        () => dio.get<dynamic>(
          path,
          queryParameters: queryParameters,
          options: options,
        ),
        fromJson: fromJson,
      );

  // ── POST ───────────────────────────────────────────────────────────────────

  /// Performs a POST request and maps the response body to [T].
  Future<ApiResponse<T>> post<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Object? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _request(
        () => dio.post<dynamic>(
          path,
          data: body,
          queryParameters: queryParameters,
          options: options,
        ),
        fromJson: fromJson,
      );

  // ── PUT ────────────────────────────────────────────────────────────────────

  /// Performs a PUT request and maps the response body to [T].
  Future<ApiResponse<T>> put<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Object? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _request(
        () => dio.put<dynamic>(
          path,
          data: body,
          queryParameters: queryParameters,
          options: options,
        ),
        fromJson: fromJson,
      );

  // ── PATCH ──────────────────────────────────────────────────────────────────

  /// Performs a PATCH request and maps the response body to [T].
  Future<ApiResponse<T>> patch<T>(
    String path, {
    required T Function(Map<String, dynamic> json) fromJson,
    Object? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _request(
        () => dio.patch<dynamic>(
          path,
          data: body,
          queryParameters: queryParameters,
          options: options,
        ),
        fromJson: fromJson,
      );

  // ── DELETE ─────────────────────────────────────────────────────────────────

  /// Performs a DELETE request. Returns `Ok(null)` on success.
  Future<ApiResponse<void>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      await dio.delete<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(NetworkExceptionMapper.fromDioException(e));
    } catch (e) {
      return Err(
        AppException('Unexpected error during DELETE $path', cause: e),
      );
    }
  }

  // ── Internal helpers ───────────────────────────────────────────────────────

  Future<ApiResponse<T>> _request<T>(
    Future<Response<dynamic>> Function() request, {
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    try {
      final response = await request();
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return Ok(fromJson(data));
      }
      return Err(
        AppException(
          'Unexpected response shape: expected JSON object, got ${data.runtimeType}',
        ),
      );
    } on DioException catch (e) {
      return Err(NetworkExceptionMapper.fromDioException(e));
    } catch (e) {
      return Err(AppException('Unexpected error during request', cause: e));
    }
  }

  Future<ApiResponse<List<T>>> _requestList<T>(
    Future<Response<dynamic>> Function() request, {
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    try {
      final response = await request();
      final data = response.data;
      if (data is List) {
        return Ok(
          data.whereType<Map<String, dynamic>>().map(fromJson).toList(),
        );
      }
      return Err(
        AppException(
          'Unexpected response shape: expected JSON array, got ${data.runtimeType}',
        ),
      );
    } on DioException catch (e) {
      return Err(NetworkExceptionMapper.fromDioException(e));
    } catch (e) {
      return Err(
        AppException('Unexpected error during list request', cause: e),
      );
    }
  }
}
