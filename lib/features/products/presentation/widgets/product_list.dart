import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.onProductTap,
    this.onEndReached,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onEndReached;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (onEndReached != null &&
            metrics.maxScrollExtent > 0 &&
            metrics.extentAfter < 400) {
          onEndReached!();
        }
        return false;
      },
      child: ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];

          return Card(
            color: const Color.fromARGB(34, 232, 231, 237),
            margin: const EdgeInsets.only(bottom: 12),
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
          );
        },
      ),
    );
  }
}
