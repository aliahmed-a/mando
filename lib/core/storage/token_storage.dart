import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  const TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _expiryKey = 'auth_token_expiry_utc';

  Future<void> saveToken({required String token, required DateTime expiresAtUtc}) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _expiryKey, value: expiresAtUtc.toIso8601String());
  }

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<DateTime?> readExpiryUtc() async {
    final value = await _storage.read(key: _expiryKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<bool> hasValidToken() async {
    final token = await readToken();
    if (token == null) return false;

    final expiry = await readExpiryUtc();
    return expiry != null && expiry.isAfter(DateTime.now().toUtc());
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _expiryKey);
  }
}
