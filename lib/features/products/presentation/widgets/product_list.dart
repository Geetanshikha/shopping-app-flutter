import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.onProductTap,
    this.topProducts = const [],
    this.onEndReached,
    this.storageKey,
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
          .putIfAbsent(product.subcategory, () => <Product>[])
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
            _Section(
              title: 'Trending Now',
              products: topProducts,
              onProductTap: onProductTap,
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
                    _Section(
                      title: subcategoryEntry.key,
                      products: subcategoryEntry.value,
                      onProductTap: onProductTap,
                      titleStyle: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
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

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.products,
    required this.onProductTap,
    this.titleStyle,
  });

  final String title;
  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: titleStyle ??
                const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 102,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                return SizedBox(
                  width: 290,
                  child: Card(
                    color: const Color.fromARGB(34, 232, 231, 237),
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      onTap: () => onProductTap(product),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: ShimmerAssetImage(
                          assetPath: product.image,
                          height: 72,
                          width: 72,
                        ),
                      ),
                      title: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${product.category}\n₹${product.price.toStringAsFixed(0)}',
                        maxLines: 2,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Color(0xFF8B80F9),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
