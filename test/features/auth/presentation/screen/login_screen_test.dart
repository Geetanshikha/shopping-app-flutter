import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/core/router/routes.dart';
import 'package:flutter_application_1/features/auth/application/auth_providers.dart';
import 'package:flutter_application_1/features/auth/data/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';
import 'package:flutter_application_1/features/auth/domain/auth_user.dart';
import 'package:flutter_application_1/features/auth/presentation/screen/login_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const session = AuthSession(
  user: AuthUser(id: 1, name: 'Test', email: 'a@b.com'),
  token: 'abc',
);

void main() {
  late MockAuthRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = MockAuthRepository();
    when(() => repository.restoreSession()).thenAnswer((_) async => null);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpLogin(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(
          path: AppRoutes.home,
          builder: (_, __) => const Text('home page'),
        ),
        GoRoute(
          path: AppRoutes.signup,
          builder: (_, __) => const Text('signup page'),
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
    String email = 'a@b.com',
    String password = 'secret123',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.tap(find.text('Sign in'));
    await settle(tester);
  }

  testWidgets('shows required field errors', (tester) async {
    await pumpLogin(tester);
    await submit(tester, email: '', password: '');
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('rejects bad email and short password', (tester) async {
    await pumpLogin(tester);
    await submit(tester, email: 'abc', password: '123');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
  });

  testWidgets('toggles password visibility', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('shows the login error', (tester) async {
    when(() => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => throw const AuthException('Bad login'));
    await pumpLogin(tester);
    await submit(tester);
    expect(find.text('Bad login'), findsOneWidget);
  });

  testWidgets('successful login opens home', (tester) async {
    when(() => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),).thenAnswer((_) async => session);
    await pumpLogin(tester);
    await submit(tester);
    expect(find.text('home page'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('restored session opens home', (tester) async {
    when(() => repository.restoreSession()).thenAnswer((_) async => session);
    await pumpLogin(tester);
    await settle(tester);
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('Create one opens signup', (tester) async {
    await pumpLogin(tester);
    await tester.tap(find.text('Create one'));
    await settle(tester);
    expect(find.text('signup page'), findsOneWidget);
  });
}