import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/router/routes.dart';
import 'package:flutter_application_1/features/checkout/application/checkout_providers.dart';
import 'package:flutter_application_1/features/checkout/data/checkout_repository.dart';
import 'package:flutter_application_1/features/checkout/presentation/screen/checkout_screen.dart';

class MockCheckoutRepository extends Mock implements CheckoutRepository {}

void main() {
  late MockCheckoutRepository repository;

  setUp(() => repository = MockCheckoutRepository());

  void stubOrder(Future<dynamic> Function() answer) {
    when(() => repository.placeOrder(
          shippingAddress: any(named: 'shippingAddress'),
          paymentMethod: any(named: 'paymentMethod'),
        ),).thenAnswer((_) => answer());
  }

  Future<void> pumpCheckout(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CheckoutScreen()),
        GoRoute(
          path: AppRoutes.cart,
          builder: (_, __) => const Text('cart page'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [checkoutRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester, {
    String phone = '9876543210',
    String postalCode = '302001',
  }) async {
    final values = ['Test', phone, 'MI Road', 'Jaipur', 'Rajasthan', postalCode];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
    await tester.tap(find.text('Place order'));
    await tester.pump();
  }

  testWidgets('shows required field errors', (tester) async {
    await pumpCheckout(tester);
    await tester.tap(find.text('Place order'));
    await tester.pump();

    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Postal code is required'), findsOneWidget);
    verifyZeroInteractions(repository);
  });

  testWidgets('rejects bad phone and postal code', (tester) async {
    await pumpCheckout(tester);
    await submit(tester, phone: '123', postalCode: '12');

    expect(find.text('Enter a valid 10-digit phone number'), findsOneWidget);
    expect(find.text('Enter a valid 6-digit postal code'), findsOneWidget);
  });

  testWidgets('disables the button while submitting', (tester) async {
    final pending = Completer<dynamic>();
    stubOrder(() => pending.future);
    await pumpCheckout(tester);
    await submit(tester);

    final button =
        tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error message', (tester) async {
    stubOrder(() async => throw Exception('boom'));
    await pumpCheckout(tester);
    await submit(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to place the order. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('success shows dialog, then opens cart', (tester) async {
    stubOrder(() async => <String, dynamic>{'order_id': 7});
    await pumpCheckout(tester);
    await submit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Order Confirmed!'), findsOneWidget);
    verify(() => repository.placeOrder(
          shippingAddress: 'MI Road, Jaipur, Rajasthan, 302001',
          paymentMethod: 'cod',
        ),).called(1);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('cart page'), findsOneWidget);
  });
}