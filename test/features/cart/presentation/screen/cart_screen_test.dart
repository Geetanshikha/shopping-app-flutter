import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/router/routes.dart';
import 'package:flutter_application_1/features/auth/application/auth_providers.dart';
import 'package:flutter_application_1/features/auth/domain/auth_session.dart';
import 'package:flutter_application_1/features/cart/application/cart_providers.dart';
import 'package:flutter_application_1/features/cart/data/cart_repository.dart';
import 'package:flutter_application_1/features/cart/domain/cart_item.dart';
import 'package:flutter_application_1/features/cart/presentation/screen/cart_screen.dart';

class MockCartRepository extends Mock implements CartRepository {}

class MockSession extends Mock implements AuthSession {}

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(this.loggedIn);
  final bool loggedIn;

  @override
  AuthState build() => AuthState(session: loggedIn ? MockSession() : null);
}

final filledCart = CartResponse(
  items: [
    CartItem.fromJson(
        {'product_id': 1, 'name': 'Lamp', 'price': 100, 'quantity': 2},),
  ],
  itemCount: 2,
  subtotal: 200,
);

void main() {
  late MockCartRepository repository;

  setUp(() {
    repository = MockCartRepository();
    when(() => repository.getCart()).thenAnswer((_) async => filledCart);
    when(() => repository.setQuantity(
          productId: any(named: 'productId'),
          quantity: any(named: 'quantity'),
        ),).thenAnswer((_) async {});
    when(() => repository.removeProduct(any())).thenAnswer((_) async {});
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpCart(WidgetTester tester, {bool loggedIn = true}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CartScreen()),
        GoRoute(path: '/login', builder: (_, __) => const Text('login page')),
        GoRoute(
          path: AppRoutes.cartCheckout,
          builder: (_, __) => const Text('checkout page'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(repository),
          authProvider.overrideWith(() => FakeAuthNotifier(loggedIn)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  testWidgets('logged out: checkout is disabled', (tester) async {
    await pumpCart(tester, loggedIn: false);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Proceed to Checkout'),
    );
    expect(button.onPressed, isNull);
    verifyNever(() => repository.getCart());
  });

  testWidgets('logged out: Log in opens login', (tester) async {
    await pumpCart(tester, loggedIn: false);
    await tester.tap(find.text('Log in'));
    await settle(tester);
    expect(find.text('login page'), findsOneWidget);
  });

  testWidgets('shows a loader', (tester) async {
    final pending = Completer<CartResponse>();
    when(() => repository.getCart()).thenAnswer((_) => pending.future);
    await pumpCart(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the empty message', (tester) async {
    when(() => repository.getCart()).thenAnswer((_) async =>
        const CartResponse(items: [], itemCount: 0, subtotal: 0),);
    await pumpCart(tester);
    await settle(tester);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('shows the error message', (tester) async {
    when(() => repository.getCart())
        .thenAnswer((_) async => throw const CartApiException('Bad'));
    await pumpCart(tester);
    await settle(tester);
    expect(find.text('Bad'), findsOneWidget);
  });

  testWidgets('shows item and total', (tester) async {
    await pumpCart(tester);
    await settle(tester);
    expect(find.text('Lamp'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('₹200'), findsOneWidget);
  });

  for (final entry in {Icons.add: 3, Icons.remove: 1}.entries) {
    testWidgets('quantity button sets ${entry.value}', (tester) async {
      await pumpCart(tester);
      await settle(tester);
      await tester.tap(find.byIcon(entry.key));
      await settle(tester);
      verify(() => repository.setQuantity(productId: 1, quantity: entry.value))
          .called(1);
    });
  }

  testWidgets('delete removes the item', (tester) async {
    await pumpCart(tester);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await settle(tester);
    verify(() => repository.removeProduct(1)).called(1);
  });

  testWidgets('checkout button opens checkout', (tester) async {
    await pumpCart(tester);
    await settle(tester);
    await tester.tap(find.text('Proceed to Checkout'));
    await settle(tester);
    expect(find.text('checkout page'), findsOneWidget);
  });
}