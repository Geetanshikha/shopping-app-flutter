import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import 'end_of_list_listener.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    this.onEndReached,
    this.storageKey,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onEndReached;
  final String? storageKey;

  @override
  Widget build(BuildContext context) {
    return EndOfListListener(
      itemCount: products.length,
      onEndReached: onEndReached,
      child: ScrollConfiguration(
        behavior: const MaterialScrollBehavior().copyWith(overscroll: false),
        child: GridView.builder(
          key: storageKey == null ? null : PageStorageKey<String>(storageKey!),
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          addAutomaticKeepAlives: false,
          scrollCacheExtent: const ScrollCacheExtent.pixels(500),
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            // The card includes a rating badge, description, and price chip.
            // Give it enough vertical room to prevent bottom overflow.
            childAspectRatio: 0.58,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              key: ValueKey(product.id),
              product: product,
              onTap: () => onProductTap(product),
            );
          },
        ),
      ),
    );
  }
}
