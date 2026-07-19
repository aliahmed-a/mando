import '../../../core/network/api_client.dart';
import 'models/current_user.dart';
import 'models/login_request.dart';
import 'models/login_response.dart';

/// Raw calls against `Mando.Api`'s `/api/auth` endpoints.
class AuthApi {
  const AuthApi(this._client);

  final ApiClient _client;

  Future<LoginResponse> login(LoginRequest request) => runApiCall(() async {
        final response = await _client.dio.post('/auth/login', data: request.toJson());
        final envelope = response.data as Map<String, dynamic>;
        return LoginResponse.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<CurrentUser> getCurrentUser() => runApiCall(() async {
        final response = await _client.dio.get('/auth/me');
        final envelope = response.data as Map<String, dynamic>;
        return CurrentUser.fromJson(envelope['data'] as Map<String, dynamic>);
      });
}
