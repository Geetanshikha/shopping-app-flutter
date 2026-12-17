import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/product.dart';
import '../domain/product_page.dart';

class ProductsRepository {
  ProductsRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  Future<Product> fetchProduct(int productId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '${ApiConfig.productsEndpoint}/$productId',
    );

    if (response.data == null) {
      throw const ProductApiException('The server returned no product.');
    }

    return Product.fromJson(response.data!);
  }

  Future<ProductPage> fetchProducts({
    String? search,
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      ApiConfig.productsEndpoint,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != null && category != 'All') 'category': category,
        'page': page,
        'limit': limit,
      },
    );

    if (response.data == null) {
      throw const ProductApiException('The server returned no products.');
    }

    return ProductPage.fromJson(response.data!);
  }

  Future<ProductPage> fetchSectionProducts({
    String? search,
    required String category,
    required String subcategory,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      ApiConfig.productsEndpoint,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != 'All') 'category': category,
        if (subcategory != 'All') 'subCategory': subcategory,
        'page': page,
        'limit': limit,
      },
    );
    if (response.data == null) {
      throw const ProductApiException('The server returned no products.');
    }
    return ProductPage.fromJson(response.data!);
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;
}
