import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';

void main() {
  const userJson = <String, dynamic>{
    'id': 1,
    'name': 'Test',
    'email': 'a@b.com',
  };

  test('reads token and user', () {
    final session = AuthSession.fromJson({'token': 'abc', 'user': userJson});
    expect(session.token, 'abc');
    expect(session.user.email, 'a@b.com');
  });

  test('throws when token is missing', () {
    expect(
      () => AuthSession.fromJson({'user': userJson}),
      throwsA(isA<TypeError>()),
    );
  });
}