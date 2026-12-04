import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';
import '../../products/domain/product.dart';

class CartNotifier extends Notifier<Map<int, CartItem>> {
  @override
  Map<int, CartItem> build() => <int, CartItem>{};

  void addToCart(Product product, int quantity) {
    final updated = {...state};
    final existing = updated[product.id];

    updated[product.id] = CartItem(
      product: product,
      quantity: (existing?.quantity ?? 0) + quantity,
    );

    state = updated;
  }

  void increaseQuantity(int productId) {
    final item = state[productId];
    if (item == null) return;

    state = {
      ...state,
      productId: item.copyWith(quantity: item.quantity + 1),
    };
  }

  void decreaseQuantity(int productId) {
    final item = state[productId];
    if (item == null) return;

    if (item.quantity <= 1) {
      removeFromCart(productId);
      return;
    }

    state = {
      ...state,
      productId: item.copyWith(quantity: item.quantity - 1),
    };
  }

  void removeFromCart(int productId) {
    final updated = {...state}..remove(productId);
    state = updated;
  }

  void clearCart() {
    state = <int, CartItem>{};
  }
}

final cartProvider =
    NotifierProvider<CartNotifier, Map<int, CartItem>>(CartNotifier.new);

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).values.fold(
        0,
        (total, item) => total + item.quantity,
      );
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).values.fold(
        0,
        (total, item) => total + item.product.price * item.quantity,
      );
});
