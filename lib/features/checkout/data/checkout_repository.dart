import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';

class CheckoutRepository {
  CheckoutRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<dynamic> placeOrder({
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    final response = await _client.dio.post<dynamic>(
      ApiConfig.checkoutEndpoint,
      data: {
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
      },
    );
    return response.data;
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic> && data['message'] is String) {
        return data['message'] as String;
      }
      return 'Unable to place the order. Please try again.';
    }
    return 'Unable to place the order. Please try again.';
  }

  static String successMessage(dynamic response) {
    if (response is Map<String, dynamic>) {
      final message = response['message'];
      if (message is String && message.isNotEmpty) return message;
      final orderId = response['order_id'] ?? response['id'];
      if (orderId != null) return 'Order placed successfully. Order #$orderId';
    }
    return 'Order placed successfully';
  }
}
