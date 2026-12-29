import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/cart_item.dart';

class CartResponse {
  const CartResponse({
    required this.items,
    required this.itemCount,
    required this.subtotal,
  });

  final List<CartItem> items;
  final int itemCount;
  final double subtotal;

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return CartResponse(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList(),
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      subtotal: double.tryParse('${json['subtotal']}') ?? 0,
    );
  }
}

class CartRepository {
  CartRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<void> addProduct({
    required int productId,
    required int quantity,
  }) async {
    await _client.dio.post<void>(
      ApiConfig.cartEndpoint,
      data: {
        'product_id': productId,
        'quantity': quantity,
      },
    );
  }

  Future<CartResponse> getCart() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      ApiConfig.cartEndpoint,
    );
    if (response.data == null) {
      throw const CartApiException('The server returned an empty cart.');
    }
    return CartResponse.fromJson(response.data!);
  }

  Future<void> setQuantity({
    required int productId,
    required int quantity,
  }) async {
    await _client.dio.patch<void>(
      '${ApiConfig.cartEndpoint}/$productId',
      data: {'quantity': quantity},
    );
  }

  Future<void> removeProduct(int productId) async {
    await _client.dio.delete<void>(
      '${ApiConfig.cartEndpoint}/$productId',
    );
  }

  static String errorMessage(Object error) {
    if (error is DioException && error.response?.statusCode == 401) {
      return 'Please sign in again to manage your cart.';
    }
    if (error is CartApiException) return error.message;
    return 'Unable to update your cart. Please try again.';
  }
}

class CartApiException implements Exception {
  const CartApiException(this.message);

  final String message;
}
