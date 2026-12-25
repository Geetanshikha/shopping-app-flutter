import '../../domain/product.dart';

class CatalogGroup {
  const CatalogGroup({
    required this.category,
    required this.subcategory,
    required this.products,
    required this.showCategoryHeader,
  });

  final String category;
  final String subcategory;
  final List<Product> products;
  final bool showCategoryHeader;
}

/// Groups products in their existing order: category, then subcategory.
List<CatalogGroup> groupProducts(List<Product> products) {
  final grouped = <String, Map<String, List<Product>>>{};
  for (final product in products) {
    grouped.putIfAbsent(product.category, () => <String, List<Product>>{});
    grouped[product.category]!
        .putIfAbsent(product.subcategory, () => <Product>[])
        .add(product);
  }

  final rows = <CatalogGroup>[];
  for (final categoryEntry in grouped.entries) {
    var first = true;
    for (final subcategoryEntry in categoryEntry.value.entries) {
      rows.add(
        CatalogGroup(
          category: categoryEntry.key,
          subcategory: subcategoryEntry.key,
          products: subcategoryEntry.value,
          showCategoryHeader: first,
        ),
      );
      first = false;
    }
  }
  return rows;
}
