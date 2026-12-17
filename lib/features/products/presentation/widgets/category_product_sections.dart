import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import 'product_card.dart';

const _homePreviewProductCount = 7;

/// Displays products grouped as Category > Subcategory, with one horizontal
/// card deck per subcategory.
class CategoryProductSections extends StatelessWidget {
  const CategoryProductSections({
    super.key,
    required this.products,
    required this.topProducts,
    required this.onProductTap,
    this.onViewMore,
    this.selectedCategory = 'All',
    this.onEndReached,
    this.storageKey = 'home-product-sections',
  });

  final List<Product> products;
  final List<Product> topProducts;
  final ValueChanged<Product> onProductTap;
  final void Function(String title, String category, String subcategory)?
      onViewMore;
  final String selectedCategory;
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
        key: storageKey == null ? null : PageStorageKey<String>(storageKey!),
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
                onViewMore:
                    onViewMore != null && products.length > topProducts.length
                        ? () => onViewMore!(
                              'All Products',
                              selectedCategory,
                              'All',
                            )
                        : null,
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
                            onViewMore: onViewMore != null &&
                                    subcategoryEntry.value.length >
                                        _homePreviewProductCount
                                ? () => onViewMore!(
                                      subcategoryEntry.key,
                                      categoryEntry.key,
                                      subcategoryEntry.key,
                                    )
                                : null,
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
    this.onViewMore,
    this.title,
  });

  final String? title;
  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onViewMore;

  @override
  Widget build(BuildContext context) {
    final visibleProductCount = products.length > _homePreviewProductCount
        ? _homePreviewProductCount
        : products.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  title!,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0;
                  index < visibleProductCount + (onViewMore == null ? 0 : 1);
                  index++) ...[
                if (index > 0) const SizedBox(width: 12),
                if (onViewMore != null && index == visibleProductCount)
                  _ViewMoreTile(
                    onTap: onViewMore!,
                    // Only the Trending rail has a title, and it is mixed.
                    label: title == null
                        ? 'See all ${products.first.subcategory}'
                        : 'See all products',
                  )
                else
                  SizedBox(
                    width: 180,
                    child: ProductCard(
                      product: products[index],
                      onTap: () => onProductTap(products[index]),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ViewMoreTile extends StatelessWidget {
  const _ViewMoreTile({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  static const _accent = Color(0xFFB6A8FF);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return SizedBox(
      width: 180,
      height: 260, // match your ProductCard height
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A2540), Color(0xFF1E1E1E)],
            ),
            border: Border.all(color: _accent.withValues(alpha: 0.28)),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: _accent.withValues(alpha: 0.18),
            highlightColor: _accent.withValues(alpha: 0.08),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _accent,
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF1A1530),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'View more',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}