import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';
import '../../products/domain/product.dart';

class CartNotifier extends Notifier<Map<String, CartItem>> {
  @override
  Map<String, CartItem> build() => <String, CartItem>{};

  void addToCart(Product product, int quantity) {
    final updated = {...state};
    final existing = updated[product.id];

    updated[product.id] = CartItem(
      product: product,
      quantity: (existing?.quantity ?? 0) + quantity,
    );

    state = updated;
  }

  void increaseQuantity(String productId) {
    final item = state[productId];
    if (item == null) return;

    state = {
      ...state,
      productId: item.copyWith(quantity: item.quantity + 1),
    };
  }

  void decreaseQuantity(String productId) {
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

  void removeFromCart(String productId) {
    final updated = {...state}..remove(productId);
    state = updated;
  }

  void clearCart() {
    state = <String, CartItem>{};
  }
}

final cartProvider =
    NotifierProvider<CartNotifier, Map<String, CartItem>>(CartNotifier.new);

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
