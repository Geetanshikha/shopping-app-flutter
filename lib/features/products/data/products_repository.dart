import '../../../core/network/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/product.dart';
import '../domain/product_page.dart';

abstract interface class ProductsDataSource {
  Future<Product> fetchProduct(int productId);

  Future<ProductPage> fetchProducts({
    String? search,
    String? category,
    int page,
    int limit,
  });

  Future<ProductPage> fetchSectionProducts({
    String? search,
    required String category,
    required String subcategory,
    int page,
    int limit,
  });
}

class ProductsRepository implements ProductsDataSource {
  ProductsRepository({DioClient? client}) : _client = client ?? DioClient();

  final DioClient _client;

  @override
  Future<Product> fetchProduct(int productId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '${ApiConfig.productsEndpoint}/$productId',
    );

    if (response.data == null) {
      throw const ProductApiException('The server returned no product.');
    }

    return Product.fromJson(response.data!);
  }

  @override
  Future<ProductPage> fetchProducts({
    String? search,
    String? category,
    int page = 1,
    int limit = 20,
  }) {
    return _fetchPage({
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (category != null && category != 'All') 'category': category,
      'page': page,
      'limit': limit,
    });
  }

  @override
  Future<ProductPage> fetchSectionProducts({
    String? search,
    required String category,
    required String subcategory,
    int page = 1,
    int limit = 20,
  }) {
    return _fetchPage({
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (category != 'All') 'category': category,
      if (subcategory != 'All') 'subCategory': subcategory,
      'page': page,
      'limit': limit,
    });
  }

  Future<ProductPage> _fetchPage(Map<String, dynamic> query) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      ApiConfig.productsEndpoint,
      queryParameters: query,
    );

    if (response.data == null) {
      throw const ProductApiException('The server returned no products.');
    }

    return ProductPage.fromJson(_flatten(response.data!));
  }

  // category -> subcategory -> products  becomes one flat product list
  Map<String, dynamic> _flatten(Map<String, dynamic> json) {
    final groups = json['data'] as List<dynamic>? ?? [];

    return {
      ...json,
      'data': [
        for (final group in groups)
          for (final sub in group['subcategories'] as List<dynamic>)
            ...sub['products'] as List<dynamic>,
      ],
    };
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;
}
