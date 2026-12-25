import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/order.dart';

class OrdersRepository {
  OrdersRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<List<Order>> getOrders() async {
    final response = await _client.dio.get<dynamic>(ApiConfig.ordersEndpoint);
    final data = response.data;
    final rawOrders = data is List
        ? data
        : data is Map<String, dynamic>
            ? (data['data'] ?? data['orders'] ?? const [])
            : const [];

    if (rawOrders is! List) {
      throw const OrdersApiException('The server returned invalid orders.');
    }

    return rawOrders
        .whereType<Map>()
        .map((item) => Order.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      if (error.response?.statusCode == 401) {
        return 'Please sign in again to view your orders.';
      }
      return 'Unable to load orders. Please try again.';
    }
    if (error is OrdersApiException) return error.message;
    return 'Unable to load orders. Please try again.';
  }
}

class OrdersApiException implements Exception {
  const OrdersApiException(this.message);

  final String message;
}
