import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/auth/domain/auth_user.dart';

void main() {
  const json = <String, dynamic>{
    'id': 1,
    'name': 'Test',
    'email': 'a@b.com',
  };

  test('reads all fields', () {
    final user = AuthUser.fromJson({...json, 'created_at': '2026-01-15'});
    expect(user.id, 1);
    expect(user.name, 'Test');
    expect(user.email, 'a@b.com');
    expect(user.createdAt, DateTime(2026, 1, 15));
  });

  test('createdAt is null when missing or invalid', () {
    expect(AuthUser.fromJson(json).createdAt, isNull);
    expect(
      AuthUser.fromJson({...json, 'created_at': 'abc'}).createdAt,
      isNull,
    );
  });

  test('throws when name is missing', () {
    expect(
      () => AuthUser.fromJson({'id': 1, 'email': 'a@b.com'}),
      throwsA(isA<TypeError>()),
    );
  });
}