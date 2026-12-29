import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/features/auth/application/auth_providers.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';
import 'package:flutter_application_1/features/auth/domain/auth_user.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/products/application/product_providers.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/screen/product_details_screen.dart';

class MockDataSource extends Mock implements ProductsDataSource {}

Product product() => Product(
      id: 1,
      name: 'Ceramic Lamp',
      category: 'Home',
      price: 1899,
      rating: 4.5,
      description: 'A warm table lamp',
      image: AppAssets.productImage(null),
    );

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(this.initial);
  final AuthState initial;

  @override
  AuthState build() => initial;
}

void main() {
  late MockDataSource repository;
    const authenticatedState = AuthState(
    session: AuthSession(
      user: AuthUser(
        id: 1,
        name: 'Test User',
        email: 'test@example.com',
      ),
      token: 'test-token',
    ),
  );
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = MockDataSource();
    when(() => repository.fetchProduct(1)).thenAnswer((_) async => product());
  });

  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
Widget scope(Widget app) => ProviderScope(
      overrides: [
        productsRepositoryProvider.overrideWithValue(repository),
        authProvider.overrideWith(() => FakeAuthNotifier(authenticatedState)), 
      ],
      child: app,
    );

  // pumpAndSettle is avoided because the shimmer image may animate forever.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pumpDetails(WidgetTester tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(
      scope(const MaterialApp(home: ProductDetailsScreen(productId: 1))),
    );
    await settle(tester);
  }

  testWidgets('shows a loader while waiting', (tester) async {
    final pending = Completer<Product>();
    when(() => repository.fetchProduct(1)).thenAnswer((_) => pending.future);

    await pumpDetails(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows Product not found on error', (tester) async {
    when(() => repository.fetchProduct(1))
        .thenAnswer((_) async => throw Exception('boom'));

    await pumpDetails(tester);

    expect(find.text('Product not found'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
  });

  testWidgets('shows the product details', (tester) async {
    await pumpDetails(tester);

    expect(find.text('Ceramic Lamp'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('₹1899'), findsOneWidget);
    expect(find.text('A warm table lamp'), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    verify(() => repository.fetchProduct(1)).called(1);
  });

  testWidgets('changes quantity but not below 1', (tester) async {
    await pumpDetails(tester);

    await tester.tap(find.byIcon(Icons.remove_circle_outline));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    final plus = find.byIcon(Icons.add_circle_outline);

    expect(plus, findsOneWidget);

    await tester.ensureVisible(plus);
    await tester.pump();

    await tester.tap(plus);
    await tester.pump();

    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove_circle_outline));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('back button returns to the previous page', (tester) async {
    useTallScreen(tester);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('Previous page')),
        ),
        GoRoute(
          path: '/product',
          builder: (_, __) => const ProductDetailsScreen(productId: 1),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(scope(MaterialApp.router(routerConfig: router)));
    router.push('/product');
    await settle(tester);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await settle(tester);

    expect(find.text('Previous page'), findsOneWidget);
    expect(find.byType(ProductDetailsScreen), findsNothing);
  });
}
