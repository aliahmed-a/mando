import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_api.dart';
import 'models/current_user.dart';
import 'models/login_request.dart';

class AuthRepository {
  const AuthRepository(this._api, this._tokenStorage);

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  Future<CurrentUser> login({required String email, required String password}) async {
    final response = await _api.login(LoginRequest(email: email, password: password));
    final user = CurrentUser.fromLoginResponse(response);

    if (!user.isSalesRep) {
      await _tokenStorage.clear();
      throw const ApiException(
        code: 'unsupported_role',
        message: 'This app is for Sales Reps only.',
      );
    }

    await _tokenStorage.saveToken(token: response.token, expiresAtUtc: response.expiresAtUtc);
    return user;
  }

  /// Returns the current user if a still-valid token is stored, otherwise
  /// clears any stale token and returns null.
  Future<CurrentUser?> restoreSession() async {
    if (!await _tokenStorage.hasValidToken()) {
      await _tokenStorage.clear();
      return null;
    }

    try {
      final user = await _api.getCurrentUser();
      if (!user.isSalesRep) {
        await _tokenStorage.clear();
        return null;
      }
      return user;
    } on ApiException {
      await _tokenStorage.clear();
      return null;
    }
  }

  Future<void> logout() => _tokenStorage.clear();
}
