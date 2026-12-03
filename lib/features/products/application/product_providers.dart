import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/products.dart';
import '../domain/product.dart';

/// Provides the local product catalogue to the presentation layer.
final productsProvider = Provider<List<Product>>((ref) {
  return products;
});

enum ProductViewMode { grid, list }

final productViewModeProvider = StateProvider<ProductViewMode>((ref) {
  return ProductViewMode.grid;
});
