import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/orders_repository.dart';
import '../domain/order.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository();
});

final ordersProvider =
    NotifierProvider<OrdersNotifier, OrdersState>(OrdersNotifier.new);

class OrdersState {
  const OrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Order> orders;
  final bool isLoading;
  final String? errorMessage;

  OrdersState copyWith({
    List<Order>? orders,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class OrdersNotifier extends Notifier<OrdersState> {
  @override
  OrdersState build() => const OrdersState();

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final orders = await ref.read(ordersRepositoryProvider).getOrders();
      state = OrdersState(orders: orders);
    } catch (error) {
      state = OrdersState(errorMessage: OrdersRepository.errorMessage(error));
    }
  }
}
