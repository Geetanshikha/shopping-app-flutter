import 'product.dart';

class ProductPage {
  const ProductPage({
    required this.products,
    required this.page,
    required this.limit,
  });

  final List<Product> products;
  final int page;
  final int limit;

  bool get hasMore => products.length >= limit;

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['data'] as List<dynamic>? ?? const [];
    return ProductPage(
      products: rawProducts
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}
