import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/router/routes.dart';
import 'package:flutter_application_1/features/auth/application/auth_providers.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';
import 'package:flutter_application_1/features/auth/domain/auth_user.dart';
import 'package:flutter_application_1/features/auth/presentation/screen/signup_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const session = AuthSession(
  user: AuthUser(id: 1, name: 'Test', email: 'a@b.com'),
  token: 'abc',
);

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpSignup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: AppRoutes.signup,
      routes: [
        GoRoute(
          path: AppRoutes.signup,
          builder: (_, __) => const SignupScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const Text('login page'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
  }

  Future<void> submit(
    WidgetTester tester, {
    String name = 'Test',
    String email = 'a@b.com',
    String password = 'secret123',
    String confirm = 'secret123',
  }) async {
    final values = [name, email, password, confirm];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
    await tester.tap(find.text('Create account'));
    await settle(tester);
  }

  void stubSignup(Future<AuthSession> Function() answer) {
    when(() => repository.signup(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) => answer());
  }

  testWidgets('shows required field errors', (tester) async {
    await pumpSignup(tester);
    await submit(tester, name: '', email: '', password: '', confirm: '');
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
  });

  testWidgets('rejects mismatched passwords', (tester) async {
    await pumpSignup(tester);
    await submit(tester, confirm: 'different');
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('shows the signup error', (tester) async {
    stubSignup(() async => throw const AuthException('Already registered'));
    await pumpSignup(tester);
    await submit(tester);
    expect(find.text('Already registered'), findsOneWidget);
  });

  testWidgets('successful signup opens login', (tester) async {
    stubSignup(() async => session);
    await pumpSignup(tester);
    await submit(tester);
    expect(find.text('login page'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Sign in link opens login', (tester) async {
    await pumpSignup(tester);
    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.text('login page'), findsOneWidget);
  });
}