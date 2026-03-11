import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:swarm_core/swarm_core.dart';
import 'package:swarm_network/swarm_network.dart';

// ── Mocks ────────────────────────────────────────────────────────────────────

class MockDio extends Mock implements Dio {}

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

class MockResponseInterceptorHandler extends Mock
    implements ResponseInterceptorHandler {}

// ── Test fixtures ─────────────────────────────────────────────────────────────

class _TestUser {
  const _TestUser({required this.id, required this.name});
  final String id;
  final String name;
  factory _TestUser.fromJson(Map<String, dynamic> j) =>
      _TestUser(id: j['id'] as String, name: j['name'] as String);
}

class _TestRepository extends SwarmBaseRepository {
  _TestRepository(super.dio);

  Future<ApiResponse<_TestUser>> getUser(String id) =>
      get('/users/$id', fromJson: _TestUser.fromJson);

  Future<ApiResponse<List<_TestUser>>> listUsers() =>
      getList('/users', fromJson: _TestUser.fromJson);

  Future<ApiResponse<_TestUser>> createUser(Map<String, dynamic> body) =>
      post('/users', body: body, fromJson: _TestUser.fromJson);

  Future<ApiResponse<_TestUser>> updateUser(
    String id,
    Map<String, dynamic> body,
  ) =>
      put('/users/$id', body: body, fromJson: _TestUser.fromJson);

  Future<ApiResponse<void>> removeUser(String id) => delete('/users/$id');
}

RequestOptions _opts(String path) =>
    RequestOptions(path: path, baseUrl: 'https://api.test');

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  late MockDio mockDio;
  late _TestRepository repo;

  setUp(() {
    mockDio = MockDio();
    repo = _TestRepository(mockDio);
    when(() => mockDio.options).thenReturn(
      BaseOptions(baseUrl: 'https://api.test'),
    );
  });

  // ── ApiResponse / types ────────────────────────────────────────────────────

  group('ApiResponse types', () {
    test('ApiSuccess is Ok<T, AppException>', () {
      final res = ApiSuccess<int>(42);
      expect(res, isA<Ok<int, AppException>>());
      expect(res.value, 42);
    });

    test('ApiFailure is Err<T, AppException>', () {
      const err = NetworkException('timeout');
      final res = ApiFailure<int>(err);
      expect(res, isA<Err<int, AppException>>());
      expect(res.error, err);
    });

    test('ApiMetadata holds status code and headers', () {
      const meta = ApiMetadata(
        statusCode: 200,
        headers: {'x-request-id': 'abc123'},
        requestId: 'abc123',
      );
      expect(meta.statusCode, 200);
      expect(meta.headers['x-request-id'], 'abc123');
      expect(meta.requestId, 'abc123');
    });

    test('ApiMetadata toString is descriptive', () {
      const meta = ApiMetadata(statusCode: 404, requestId: 'xyz');
      expect(meta.toString(), contains('404'));
      expect(meta.toString(), contains('xyz'));
    });
  });

  // ── NetworkExceptionMapper ─────────────────────────────────────────────────

  group('NetworkExceptionMapper', () {
    DioException makeDioError(
      DioExceptionType type, {
      int? statusCode,
      dynamic responseBody,
    }) {
      final opts = _opts('/test');
      return DioException(
        requestOptions: opts,
        type: type,
        response: statusCode != null
            ? Response<dynamic>(
                requestOptions: opts,
                statusCode: statusCode,
                data: responseBody,
              )
            : null,
      );
    }

    test('connection timeout → NetworkException', () {
      final err = makeDioError(DioExceptionType.connectionTimeout);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<NetworkException>());
      expect(result.message, contains('timed out'));
    });

    test('receiveTimeout → NetworkException', () {
      final err = makeDioError(DioExceptionType.receiveTimeout);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<NetworkException>());
    });

    test('connectionError → NetworkException', () {
      final err = makeDioError(DioExceptionType.connectionError);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<NetworkException>());
      expect(result.message, contains('connect'));
    });

    test('400 → ValidationException', () {
      final err = makeDioError(
        DioExceptionType.badResponse,
        statusCode: 400,
        responseBody: {'message': 'Bad input'},
      );
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<ValidationException>());
      expect(result.message, 'Bad input');
    });

    test('401 → UnauthorizedException', () {
      final err = makeDioError(DioExceptionType.badResponse, statusCode: 401);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<UnauthorizedException>());
    });

    test('403 → UnauthorizedException', () {
      final err = makeDioError(DioExceptionType.badResponse, statusCode: 403);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<UnauthorizedException>());
    });

    test('404 → NotFoundException', () {
      final err = makeDioError(DioExceptionType.badResponse, statusCode: 404);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<NotFoundException>());
    });

    test('422 → ValidationException', () {
      final err = makeDioError(
        DioExceptionType.badResponse,
        statusCode: 422,
        responseBody: {'error': 'Email already in use'},
      );
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<ValidationException>());
      expect(result.message, 'Email already in use');
    });

    test('500 → NetworkException with server error message', () {
      final err = makeDioError(DioExceptionType.badResponse, statusCode: 500);
      final result = NetworkExceptionMapper.fromDioException(err);
      expect(result, isA<NetworkException>());
      expect(result.message, contains('server error'));
    });

    test('503 → NetworkException (5xx range)', () {
      final err = makeDioError(DioExceptionType.badResponse, statusCode: 503);
      expect(
        NetworkExceptionMapper.fromDioException(err),
        isA<NetworkException>(),
      );
    });

    test('fromStatusCode 401 → UnauthorizedException', () {
      final result = NetworkExceptionMapper.fromStatusCode(401);
      expect(result, isA<UnauthorizedException>());
    });

    test('fromStatusCode 404 → NotFoundException', () {
      final result = NetworkExceptionMapper.fromStatusCode(404);
      expect(result, isA<NotFoundException>());
    });

    test('extracts message from { "detail": "..." } shape', () {
      final err = makeDioError(
        DioExceptionType.badResponse,
        statusCode: 400,
        responseBody: {'detail': 'Invalid payload'},
      );
      expect(
        NetworkExceptionMapper.fromDioException(err).message,
        'Invalid payload',
      );
    });

    test('falls back gracefully when body has no known keys', () {
      final err = makeDioError(
        DioExceptionType.badResponse,
        statusCode: 400,
        responseBody: {'code': 'ERR001'},
      );
      final result = NetworkExceptionMapper.fromDioException(err);
      // Should still return a ValidationException, not throw
      expect(result, isA<ValidationException>());
    });

    test('cancelled request → NetworkException', () {
      final err = makeDioError(DioExceptionType.cancel);
      expect(
        NetworkExceptionMapper.fromDioException(err),
        isA<NetworkException>(),
      );
    });
  });

  // ── SwarmBaseRepository ────────────────────────────────────────────────────

  group('SwarmBaseRepository.get', () {
    test('returns Ok with parsed entity on 200', () async {
      when(() => mockDio.get<dynamic>(
            '/users/1',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users/1'),
          statusCode: 200,
          data: {'id': '1', 'name': 'Vera'},
        ),
      );
      final result = await repo.getUser('1');
      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.name, 'Vera');
    });

    test('returns Err on DioException', () async {
      when(() => mockDio.get<dynamic>(
            '/users/1',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: _opts('/users/1'),
          type: DioExceptionType.connectionError,
        ),
      );
      final result = await repo.getUser('1');
      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<NetworkException>());
    });

    test('returns Err when response is not a JSON object', () async {
      when(() => mockDio.get<dynamic>(
            '/users/1',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users/1'),
          statusCode: 200,
          data: 'unexpected string',
        ),
      );
      final result = await repo.getUser('1');
      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppException>());
    });
  });

  group('SwarmBaseRepository.getList', () {
    test('returns Ok with list on 200', () async {
      when(() => mockDio.get<dynamic>(
            '/users',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users'),
          statusCode: 200,
          data: [
            {'id': '1', 'name': 'Vera'},
            {'id': '2', 'name': 'Cole'},
          ],
        ),
      );
      final result = await repo.listUsers();
      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.length, 2);
      expect(result.valueOrNull?.first.name, 'Vera');
    });

    test('returns Err when body is not a list', () async {
      when(() => mockDio.get<dynamic>(
            '/users',
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users'),
          statusCode: 200,
          data: {'items': []},
        ),
      );
      expect((await repo.listUsers()).isErr, isTrue);
    });
  });

  group('SwarmBaseRepository.post', () {
    test('returns Ok with created entity', () async {
      when(() => mockDio.post<dynamic>(
            '/users',
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users'),
          statusCode: 201,
          data: {'id': '3', 'name': 'Finn'},
        ),
      );
      final result = await repo.createUser({'name': 'Finn'});
      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.id, '3');
    });
  });

  group('SwarmBaseRepository.put', () {
    test('returns Ok with updated entity', () async {
      when(() => mockDio.put<dynamic>(
            '/users/1',
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users/1'),
          statusCode: 200,
          data: {'id': '1', 'name': 'Vera Updated'},
        ),
      );
      final result = await repo.updateUser('1', {'name': 'Vera Updated'});
      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.name, 'Vera Updated');
    });
  });

  group('SwarmBaseRepository.delete', () {
    test('returns Ok(null) on successful delete', () async {
      when(() => mockDio.delete<dynamic>(
            '/users/1',
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: _opts('/users/1'),
          statusCode: 204,
        ),
      );
      final result = await repo.removeUser('1');
      expect(result.isOk, isTrue);
    });

    test('returns Err on delete DioException', () async {
      when(() => mockDio.delete<dynamic>(
            '/users/1',
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: _opts('/users/1'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: _opts('/users/1'),
            statusCode: 404,
          ),
        ),
      );
      final result = await repo.removeUser('1');
      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<NotFoundException>());
    });
  });

  // ── AuthInterceptor ────────────────────────────────────────────────────────

  group('AuthInterceptor', () {
    test('attaches Bearer token when tokenProvider returns a value', () async {
      final handler = MockRequestInterceptorHandler();
      final interceptor = AuthInterceptor(
        tokenProvider: () async => 'test-token-123',
      );
      final opts = RequestOptions(path: '/test');
      await interceptor.onRequest(opts, handler);
      expect(opts.headers['Authorization'], 'Bearer test-token-123');
      verify(() => handler.next(opts)).called(1);
    });

    test('skips auth header when tokenProvider returns null', () async {
      final handler = MockRequestInterceptorHandler();
      final interceptor = AuthInterceptor(
        tokenProvider: () async => null,
      );
      final opts = RequestOptions(path: '/test');
      await interceptor.onRequest(opts, handler);
      expect(opts.headers.containsKey('Authorization'), isFalse);
    });

    test('calls onUnauthorized when 401 response is received', () async {
      var called = false;
      final handler = MockErrorInterceptorHandler();
      final interceptor = AuthInterceptor(
        tokenProvider: () async => 'token',
        onUnauthorized: () async => called = true,
      );
      final err = DioException(
        requestOptions: _opts('/secure'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: _opts('/secure'),
          statusCode: 401,
        ),
      );
      await interceptor.onError(err, handler);
      expect(called, isTrue);
    });

    test('does not call onUnauthorized for non-401 errors', () async {
      var called = false;
      final handler = MockErrorInterceptorHandler();
      final interceptor = AuthInterceptor(
        tokenProvider: () async => 'token',
        onUnauthorized: () async => called = true,
      );
      final err = DioException(
        requestOptions: _opts('/endpoint'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: _opts('/endpoint'),
          statusCode: 500,
        ),
      );
      await interceptor.onError(err, handler);
      expect(called, isFalse);
    });

    test('continues without auth header when tokenProvider throws', () async {
      final handler = MockRequestInterceptorHandler();
      final interceptor = AuthInterceptor(
        tokenProvider: () async => throw Exception('storage error'),
      );
      final opts = RequestOptions(path: '/test');
      await interceptor.onRequest(opts, handler);
      // Should not throw; handler.next must still be called
      verify(() => handler.next(opts)).called(1);
    });
  });

  // ── LoggingInterceptor ─────────────────────────────────────────────────────

  group('LoggingInterceptor', () {
    test('calls handler.next on request', () {
      final handler = MockRequestInterceptorHandler();
      const interceptor = LoggingInterceptor();
      final opts = RequestOptions(path: '/test');
      interceptor.onRequest(opts, handler);
      verify(() => handler.next(opts)).called(1);
    });

    test('calls handler.next on response', () {
      final handler = MockResponseInterceptorHandler();
      const interceptor = LoggingInterceptor();
      final response = Response<dynamic>(
        requestOptions: _opts('/test'),
        statusCode: 200,
      );
      interceptor.onResponse(response, handler);
      verify(() => handler.next(response)).called(1);
    });

    test('calls handler.next on error', () {
      final handler = MockErrorInterceptorHandler();
      const interceptor = LoggingInterceptor();
      final err = DioException(
        requestOptions: _opts('/test'),
        type: DioExceptionType.connectionError,
      );
      interceptor.onError(err, handler);
      verify(() => handler.next(err)).called(1);
    });
  });

  // ── SwarmDioFactory ────────────────────────────────────────────────────────

  group('SwarmDioFactory', () {
    test('creates Dio with correct base URL', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(baseUrl: 'https://api.example.com/v1'),
      );
      expect(dio.options.baseUrl, 'https://api.example.com/v1');
    });

    test('includes auth interceptor when tokenProvider is provided', () {
      final dio = SwarmDioFactory.create(
        config: SwarmDioConfig(
          baseUrl: 'https://api.example.com',
          tokenProvider: () async => 'token',
        ),
      );
      expect(
        dio.interceptors.whereType<AuthInterceptor>(),
        isNotEmpty,
      );
    });

    test('omits auth interceptor when tokenProvider is null', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(baseUrl: 'https://api.example.com'),
      );
      expect(
        dio.interceptors.whereType<AuthInterceptor>(),
        isEmpty,
      );
    });

    test('includes retry interceptor by default', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(baseUrl: 'https://api.example.com'),
      );
      expect(
        dio.interceptors.whereType<RetryInterceptor>(),
        isNotEmpty,
      );
    });

    test('omits retry interceptor when maxRetries is 0', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(
          baseUrl: 'https://api.example.com',
          maxRetries: 0,
        ),
      );
      expect(
        dio.interceptors.whereType<RetryInterceptor>(),
        isEmpty,
      );
    });

    test('includes default Content-Type header', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(baseUrl: 'https://api.example.com'),
      );
      expect(dio.options.headers['Content-Type'], 'application/json');
    });

    test('includes custom headers from config', () {
      final dio = SwarmDioFactory.create(
        config: const SwarmDioConfig(
          baseUrl: 'https://api.example.com',
          defaultHeaders: {'X-App-Version': '1.0.0'},
        ),
      );
      expect(dio.options.headers['X-App-Version'], '1.0.0');
    });
  });
}
