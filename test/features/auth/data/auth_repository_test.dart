import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/network/auth_token_storage.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';

class MockDio extends Mock implements Dio {}

class MockDioClient extends Mock implements DioClient {}

const userJson = <String, dynamic>{
  'id': 1,
  'name': 'Test',
  'email': 'a@b.com',
};

Response<Map<String, dynamic>> response([Map<String, dynamic>? data]) =>
    Response(requestOptions: RequestOptions(), data: data);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockDio publicDio;
  late MockDio authDio;
  late AuthRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    publicDio = MockDio();
    authDio = MockDio();
    final publicClient = MockDioClient();
    final authClient = MockDioClient();
    when(() => publicClient.dio).thenReturn(publicDio);
    when(() => authClient.dio).thenReturn(authDio);
    repository = AuthRepository(
      client: publicClient,
      authenticatedClient: authClient,
    );
  });

  void stubPost(Map<String, dynamic>? data) {
    when(() => publicDio.post<Map<String, dynamic>>(any(),
        data: any(named: 'data'),),).thenAnswer((_) async => response(data));
  }

  void stubProfile(Map<String, dynamic>? data) {
    when(() => authDio.get<Map<String, dynamic>>(any()))
        .thenAnswer((_) async => response(data));
  }

  test('login saves the token', () async {
    stubPost({'token': 'abc', 'user': userJson});
    final session =
        await repository.login(email: ' a@b.com ', password: 'secret123');
    expect(session.token, 'abc');
    expect(await const AuthTokenStorage().read(), 'abc');
  });

  test('login throws on empty response', () async {
    stubPost(null);
    await expectLater(
      repository.login(email: 'a@b.com', password: 'x'),
      throwsA(isA<AuthException>()),
    );
  });

  test('signup does not save a token', () async {
    stubPost({'token': 'abc', 'user': userJson});
    await repository.signup(
        name: 'Test', email: 'a@b.com', password: 'secret123',);
    expect(await const AuthTokenStorage().read(), isNull);
  });

  test('logout clears the token even if the server fails', () async {
    await const AuthTokenStorage().write('abc');
    when(() => authDio.post<void>(any())).thenThrow(Exception());
    await expectLater(repository.logout(), throwsException);
    expect(await const AuthTokenStorage().read(), isNull);
  });

  test('restoreSession without a token returns null', () async {
    expect(await repository.restoreSession(), isNull);
    verifyZeroInteractions(authDio);
  });

  test('restoreSession with a valid token', () async {
    await const AuthTokenStorage().write('abc');
    stubProfile(userJson);
    final session = await repository.restoreSession();
    expect(session?.token, 'abc');
  });

  test('restoreSession clears a bad token', () async {
    await const AuthTokenStorage().write('abc');
    stubProfile(null);
    expect(await repository.restoreSession(), isNull);
    expect(await const AuthTokenStorage().read(), isNull);
  });

  test('maps status codes to messages', () {
    final error = DioException(
      requestOptions: RequestOptions(),
      response: Response(requestOptions: RequestOptions(), statusCode: 409),
    );
    expect(AuthRepository.toAuthException(error).message,
        'This email is already registered.',);
  });
}