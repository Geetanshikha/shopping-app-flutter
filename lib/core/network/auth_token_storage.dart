import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokenStorage {
  const AuthTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> read() => _storage.read(key: tokenKey);

  Future<void> write(String token) => _storage.write(
        key: tokenKey,
        value: token,
      );

  Future<void> clear() => _storage.delete(key: tokenKey);
}
