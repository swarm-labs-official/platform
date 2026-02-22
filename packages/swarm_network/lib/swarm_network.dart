/// Swarm Platform networking layer.
///
/// Provides a production-ready Dio client with standard interceptors,
/// typed responses, automatic error mapping, and a base repository class
/// for App Teams to extend.
///
/// ```dart
/// import 'package:swarm_network/swarm_network.dart';
///
/// // In your DI setup
/// final dio = SwarmDioFactory.create(
///   baseUrl: AppConfig.apiBaseUrl,
///   tokenProvider: () async => storage.getString('auth_token'),
/// );
///
/// // In your repository
/// class UserRepository extends SwarmBaseRepository {
///   UserRepository(super.dio);
///
///   Future<ApiResponse<User>> getUser(String id) async {
///     return get('/users/$id', fromJson: User.fromJson);
///   }
/// }
/// ```
library swarm_network;

export 'src/api_response.dart';
export 'src/interceptors/auth_interceptor.dart';
export 'src/interceptors/logging_interceptor.dart';
export 'src/interceptors/retry_interceptor.dart';
export 'src/network_exception_mapper.dart';
export 'src/swarm_base_repository.dart';
export 'src/swarm_dio_factory.dart';
