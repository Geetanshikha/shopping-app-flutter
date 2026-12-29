import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/features/auth/application/auth_providers.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';
import 'package:flutter_application_1/features/auth/domain/auth_user.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSession extends Mock implements AuthSession {}

class MockUser extends Mock implements AuthUser {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockAuthRepository repository;
  late ProviderContainer container;
  final error = Exception('boom');

  AuthNotifier notifier() => container.read(authProvider.notifier);
  AuthState state() => container.read(authProvider);
  String message() => AuthRepository.toAuthException(error).message;

  Future<bool> login() =>
      notifier().login(email: 'a@b.com', password: 'secret123');
  Future<bool> signup() => notifier()
      .signup(name: 'Test', email: 'a@b.com', password: 'secret123');

  void stubLogin() {
    when(() => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => MockSession());
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = MockAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('initial state is logged out', () {
    expect(state().isAuthenticated, isFalse);
    expect(state().errorMessage, isNull);
  });

  test('login success sets the session', () async {
    stubLogin();
    expect(await login(), isTrue);
    expect(state().isAuthenticated, isTrue);
    expect(state().isLoading, isFalse);
  });

  test('login failure sets the error', () async {
    when(() => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => throw error);
    expect(await login(), isFalse);
    expect(state().errorMessage, message());
  });

  test('signup success stays logged out', () async {
    when(() => repository.signup(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => MockSession());
    expect(await signup(), isTrue);
    expect(state().isAuthenticated, isFalse);
  });

  test('signup failure sets the error', () async {
    when(() => repository.signup(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => throw error);
    expect(await signup(), isFalse);
    expect(state().errorMessage, message());
  });

  test('logout resets state even if repository fails', () async {
    stubLogin();
    await login();
    when(() => repository.logout()).thenAnswer((_) async => throw error);

    await expectLater(notifier().logout(), throwsException);
    expect(state().isAuthenticated, isFalse);
  });

  test('restoreSession with a session', () async {
    when(() => repository.restoreSession())
        .thenAnswer((_) async => MockSession());
    expect(await notifier().restoreSession(), isTrue);
    expect(state().isAuthenticated, isTrue);
  });

  test('restoreSession without a session', () async {
    when(() => repository.restoreSession()).thenAnswer((_) async => null);
    expect(await notifier().restoreSession(), isFalse);
    expect(state().isLoading, isFalse);
  });

  test('getCurrentUser success sets the profile', () async {
    final user = MockUser();
    when(() => repository.getCurrentUser()).thenAnswer((_) async => user);
    expect(await notifier().getCurrentUser(), user);
    expect(state().profile, user);
    expect(state().isProfileLoading, isFalse);
  });

  test('getCurrentUser failure sets the profile error', () async {
    when(() => repository.getCurrentUser())
        .thenAnswer((_) async => throw error);
    expect(await notifier().getCurrentUser(), isNull);
    expect(state().profileErrorMessage, message());
  });
}