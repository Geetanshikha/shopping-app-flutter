import 'package:dio/dio.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../../products/domain/product.dart';

class FavouritesRepository {
  FavouritesRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<void> addFavorite(int productId) async {
    await _client.dio.post<void>(
      ApiConfig.favoritesEndpoint,
      data: {'product_id': productId},
    );
  }

  Future<void> removeFavorite(int productId) async {
    await _client.dio.delete<void>(
      '${ApiConfig.favoritesEndpoint}/$productId',
    );
  }

  Future<List<Product>> getFavorites() async {
    final response = await _client.dio.get<dynamic>(
      ApiConfig.favoritesEndpoint,
    );
    final data = response.data;
    final rawProducts = data is List
        ? data
        : data is Map<String, dynamic>
            ? (data['data'] ??
                data['favorites'] ??
                data['products'] ??
                const [])
            : const [];

    if (rawProducts is! List) {
      throw const FavoritesApiException(
        'The server returned an invalid favourites response.',
      );
    }

    return rawProducts.whereType<Map<String, dynamic>>().map((item) {
      final product = item['product'];
      if (product is Map<String, dynamic>) {
        return Product.fromJson(product);
      }
      return Product.fromJson(item);
    }).toList();
  }

  static String errorMessage(Object error) {
    if (error is DioException) {
      return switch (error.response?.statusCode) {
        401 => 'Please sign in again to manage favourites.',
        _ => 'Unable to update favourites. Please try again.',
      };
    }
    if (error is FavoritesApiException) return error.message;
    return 'Unable to update favourites. Please try again.';
  }
}

class FavoritesApiException implements Exception {
  const FavoritesApiException(this.message);

  final String message;
}
