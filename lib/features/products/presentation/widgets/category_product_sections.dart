import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import 'product_card.dart';

/// Displays products grouped as Category > Subcategory, with one horizontal
/// card deck per subcategory.
class CategoryProductSections extends StatelessWidget {
  const CategoryProductSections({
    super.key,
    required this.products,
    required this.topProducts,
    required this.onProductTap,
    this.onEndReached,
    this.storageKey = 'home-product-sections',
  });

  final List<Product> products;
  final List<Product> topProducts;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onEndReached;
  final String? storageKey;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, Map<String, List<Product>>>{};
    for (final product in products) {
      grouped.putIfAbsent(product.category, () => <String, List<Product>>{});
      grouped[product.category]!
          .putIfAbsent(product.subcategory, () => [])
          .add(product);
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            onEndReached != null &&
            notification.metrics.extentAfter < 400) {
          onEndReached!();
        }
        return false;
      },
      child: ListView(
        key: storageKey == null
            ? null
            : PageStorageKey<String>(storageKey!),
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (topProducts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _ProductRail(
                title: 'Trending Now',
                products: topProducts,
                onProductTap: onProductTap,
              ),
            ),
          for (final categoryEntry in grouped.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoryEntry.key,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final subcategoryEntry in categoryEntry.value.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subcategoryEntry.key,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ProductRail(
                            products: subcategoryEntry.value,
                            onProductTap: onProductTap,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductRail extends StatelessWidget {
  const _ProductRail({
    required this.products,
    required this.onProductTap,
    this.title,
  });

  final String? title;
  final List<Product> products;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 255,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 180,
                child: ProductCard(
                  product: product,
                  onTap: () => onProductTap(product),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
