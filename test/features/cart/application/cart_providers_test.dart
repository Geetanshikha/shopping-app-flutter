import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_application_1/features/cart/application/cart_providers.dart';
import 'package:flutter_application_1/features/cart/data/cart_repository.dart';
import 'package:flutter_application_1/features/cart/domain/cart_item.dart';

class MockCartRepository extends Mock implements CartRepository {}

CartItem item(int quantity) =>
    CartItem.fromJson({'product_id': 1, 'price': 100, 'quantity': quantity});

CartResponse cart([int quantity = 0]) => CartResponse(
      items: quantity == 0 ? [] : [item(quantity)],
      itemCount: quantity,
      subtotal: quantity * 100,
    );

void main() {
  late MockCartRepository repository;
  late ProviderContainer container;

  CartNotifier notifier() => container.read(cartProvider.notifier);
  CartState state() => container.read(cartProvider);

  Future<void> loadWith(int quantity) async {
    when(() => repository.getCart()).thenAnswer((_) async => cart(quantity));
    await notifier().loadCart();
  }

  setUp(() {
    repository = MockCartRepository();
    container = ProviderContainer(
      overrides: [cartRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    when(() => repository.getCart()).thenAnswer((_) async => cart());
    when(() => repository.addProduct(
          productId: any(named: 'productId'),
          quantity: any(named: 'quantity'),
        ),).thenAnswer((_) async {});
    when(() => repository.setQuantity(
          productId: any(named: 'productId'),
          quantity: any(named: 'quantity'),
        ),).thenAnswer((_) async {});
    when(() => repository.removeProduct(any())).thenAnswer((_) async {});
  });

  test('initial state is empty', () {
    expect(state().items, isEmpty);
    expect(state().itemCount, 0);
    expect(state().subtotal, 0);
  });

  test('loadCart shows loading, then data', () async {
    final pending = Completer<CartResponse>();
    when(() => repository.getCart()).thenAnswer((_) => pending.future);
    final future = notifier().loadCart();
    expect(state().isLoading, isTrue);
    pending.complete(cart(2));
    await future;
    expect(state().isLoading, isFalse);
    expect(container.read(cartItemCountProvider), 2);
    expect(container.read(cartTotalProvider), 200);
  });

  test('loadCart failure sets error', () async {
    when(() => repository.getCart())
        .thenAnswer((_) async => throw const CartApiException('Bad'));
    await notifier().loadCart();
    expect(state().isLoading, isFalse);
    expect(state().errorMessage, 'Bad');
  });

  test('addToCart adds a new product', () async {
    expect(await notifier().addToCart(item(1).product, 2), isTrue);
    verify(() => repository.addProduct(productId: 1, quantity: 2)).called(1);
  });

  test('addToCart increases an existing product', () async {
    await loadWith(2);
    await notifier().addToCart(item(1).product, 3);
    verify(() => repository.setQuantity(productId: 1, quantity: 5)).called(1);
  });

  test('addToCart failure returns false', () async {
    when(() => repository.addProduct(productId: 1, quantity: 1))
        .thenAnswer((_) async => throw const CartApiException('Bad'));
    expect(await notifier().addToCart(item(1).product, 1), isFalse);
    expect(state().errorMessage, 'Bad');
  });

  test('increaseQuantity adds one', () async {
    await loadWith(2);
    await notifier().increaseQuantity(1);
    verify(() => repository.setQuantity(productId: 1, quantity: 3)).called(1);
  });

  test('decreaseQuantity subtracts one', () async {
    await loadWith(2);
    await notifier().decreaseQuantity(1);
    verify(() => repository.setQuantity(productId: 1, quantity: 1)).called(1);
  });

  test('decreaseQuantity removes the last one', () async {
    await loadWith(1);
    await notifier().decreaseQuantity(1);
    verify(() => repository.removeProduct(1)).called(1);
  });

  test('unknown id does nothing', () async {
    await notifier().increaseQuantity(99);
    await notifier().decreaseQuantity(99);
    verifyZeroInteractions(repository);
  });

  test('removeFromCart failure sets error', () async {
    when(() => repository.removeProduct(1))
        .thenAnswer((_) async => throw const CartApiException('Bad'));
    await notifier().removeFromCart(1);
    expect(state().errorMessage, 'Bad');
  });

  test('clearCart resets state', () async {
    await loadWith(2);
    notifier().clearCart();
    expect(state().items, isEmpty);
    expect(state().itemCount, 0);
  });
}