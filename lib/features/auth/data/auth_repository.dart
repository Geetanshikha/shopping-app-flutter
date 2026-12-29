import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/auth_token_storage.dart';
import '../../../core/network/dio_client.dart';
import '../domain/auth_session.dart';
import '../domain/auth_user.dart';

class AuthRepository {
AuthRepository({
  DioClient? client,
  DioClient? authenticatedClient,
  FlutterSecureStorage? storage,
})  : _client = client ?? DioClient(attachAuthToken: false),
      _authenticatedClient = authenticatedClient ?? DioClient(),
      _storage = AuthTokenStorage(storage: storage);

  final DioClient _client;
  final DioClient _authenticatedClient;
  final AuthTokenStorage _storage;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      ApiConfig.loginEndpoint,
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    return _saveSession(response.data);
  }

  Future<AuthSession> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      ApiConfig.signupEndpoint,
      data: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );

    if (response.data == null) {
      throw const AuthException('The server returned an empty response.');
    }
    return AuthSession.fromJson(response.data!);
  }

  Future<void> logout() async {
    try {
      await _authenticatedClient.dio.post<void>(ApiConfig.logoutEndpoint);
    } finally {
      await _storage.clear();
    }
  }

  Future<AuthSession?> restoreSession() async {
    final token = await _storage.read();
    if (token == null || token.isEmpty) return null;

    try {
      final user = await getCurrentUser();
      return AuthSession(user: user, token: token);
    } catch (_) {
      await _storage.clear();
      return null;
    }
  }

  Future<AuthUser> getCurrentUser() async {
    final response = await _authenticatedClient.dio
        .get<Map<String, dynamic>>(ApiConfig.currentUserEndpoint);

    if (response.data == null) {
      throw const AuthException('The server returned an empty profile.');
    }

    return AuthUser.fromJson(response.data!);
  }

  Future<AuthSession> _saveSession(Map<String, dynamic>? data) async {
    if (data == null) {
      throw const AuthException('The server returned an empty response.');
    }

    final session = AuthSession.fromJson(data);
    await _storage.write(session.token);
    return session;
  }

  static AuthException toAuthException(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final message = switch (statusCode) {
        400 => 'Please check the submitted details.',
        401 => 'Invalid email or password.',
        409 => 'This email is already registered.',
        _ => 'Unable to connect to the server. Please try again.',
      };
      return AuthException(message);
    }

    if (error is AuthException) return error;
    return const AuthException('Something went wrong. Please try again.');
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
