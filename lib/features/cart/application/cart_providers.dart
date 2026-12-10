import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cart_repository.dart';
import '../domain/cart_item.dart';
import '../../products/domain/product.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).itemCount;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).subtotal;
});

class CartState {
  const CartState({
    this.items = const {},
    this.itemCount = 0,
    this.subtotal = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  final Map<int, CartItem> items;
  final int itemCount;
  final double subtotal;
  final bool isLoading;
  final String? errorMessage;

  CartState copyWith({
    Map<int, CartItem>? items,
    int? itemCount,
    double? subtotal,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      itemCount: itemCount ?? this.itemCount,
      subtotal: subtotal ?? this.subtotal,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final cart = await ref.read(cartRepositoryProvider).getCart();
      state = CartState(
        items: {for (final item in cart.items) item.product.id: item},
        itemCount: cart.itemCount,
        subtotal: cart.subtotal,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: CartRepository.errorMessage(error),
      );
    }
  }

  Future<bool> addToCart(Product product, int quantity) async {
    try {
      final existing = state.items[product.id];
      if (existing == null) {
        await ref.read(cartRepositoryProvider).addProduct(
              productId: product.id,
              quantity: quantity,
            );
      } else {
        await ref.read(cartRepositoryProvider).setQuantity(
              productId: product.id,
              quantity: existing.quantity + quantity,
            );
      }
      await loadCart();
      return true;
    } catch (error) {
      state = state.copyWith(errorMessage: CartRepository.errorMessage(error));
      return false;
    }
  }

  Future<void> increaseQuantity(int productId) async {
    final item = state.items[productId];
    if (item == null) return;
    await _setQuantity(productId, item.quantity + 1);
  }

  Future<void> decreaseQuantity(int productId) async {
    final item = state.items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      await removeFromCart(productId);
      return;
    }
    await _setQuantity(productId, item.quantity - 1);
  }

  Future<void> _setQuantity(int productId, int quantity) async {
    try {
      await ref.read(cartRepositoryProvider).setQuantity(
            productId: productId,
            quantity: quantity,
          );
      await loadCart();
    } catch (error) {
      state = state.copyWith(errorMessage: CartRepository.errorMessage(error));
    }
  }

  Future<void> removeFromCart(int productId) async {
    try {
      await ref.read(cartRepositoryProvider).removeProduct(productId);
      await loadCart();
    } catch (error) {
      state = state.copyWith(errorMessage: CartRepository.errorMessage(error));
    }
  }

  void clearCart() {
    state = const CartState();
  }
}
