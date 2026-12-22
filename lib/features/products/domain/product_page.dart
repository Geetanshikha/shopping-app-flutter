import 'product.dart';

class ProductPage {
  const ProductPage({
    required this.products,
    required this.page,
    required this.limit,
    this.total,
  });

  final List<Product> products;
  final int page;
  final int limit;
  final int? total;

  // A full page means the next page should be requested when the user reaches
  // the end. If the API provides total, use it to avoid one extra request when
  // the catalogue ends exactly on a 100-item boundary.
  bool get hasMore =>
      total != null ? page * limit < total! : products.length >= limit;

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['data'] as List<dynamic>? ?? const [];
    return ProductPage(
      products: rawProducts
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 100,
      total: (json['total'] as num?)?.toInt(),
    );
  }
}
