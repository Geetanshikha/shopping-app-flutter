import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import 'end_of_list_listener.dart';
import 'product_card.dart';
import 'product_grouping.dart';

const _homePreviewProductCount = 7;
const _railHeight = 292.0;
const _cardWidth = 180.0;
const _cardGap = 12.0;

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
    final groups = groupProducts(products);
    final leading = topProducts.isNotEmpty ? 1 : 0;

    return EndOfListListener(
      itemCount: products.length,
      onEndReached: onEndReached,
      child: ListView.builder(
        key: storageKey == null ? null : PageStorageKey<String>(storageKey!),
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        addAutomaticKeepAlives: false,
        scrollCacheExtent: const ScrollCacheExtent.pixels(400),
        itemCount: groups.length + leading,
        itemBuilder: (context, index) {
          if (leading == 1 && index == 0) {
            return Padding(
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
            );
          }

          final groupIndex = index - leading;
          final group = groups[groupIndex];
          final nextStartsCategory = groupIndex + 1 < groups.length &&
              groups[groupIndex + 1].showCategoryHeader;
          return Padding(
            padding: EdgeInsets.only(
              bottom: nextStartsCategory || groupIndex == groups.length - 1
                  ? 42
                  : 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (group.showCategoryHeader) ...[
                  Text(
                    group.category,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  group.subcategory,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _ProductRail(
                  products: group.products,
                  onProductTap: onProductTap,
                  onViewMore: onViewMore != null &&
                          group.products.length > _homePreviewProductCount
                      ? () => onViewMore!(
                            group.subcategory,
                            group.category,
                            group.subcategory,
                          )
                      : null,
                ),
              ],
            ),
          );
        },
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
    final itemCount = visibleProductCount + (onViewMore == null ? 0 : 1);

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
          height: _railHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            primary: false,
            addAutomaticKeepAlives: false,
            scrollCacheExtent: const ScrollCacheExtent.pixels(180),
            itemExtent: _cardWidth + _cardGap,
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (onViewMore != null && index == visibleProductCount) {
                return Padding(
                  padding: const EdgeInsets.only(right: _cardGap),
                  child: _ViewMoreTile(
                    onTap: onViewMore!,
                    label: title == null
                        ? 'See all ${products.first.subcategory}'
                        : 'See all products',
                  ),
                );
              }

              final product = products[index];
              return Padding(
                padding: const EdgeInsets.only(right: _cardGap),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: _cardWidth,
                    child: ProductCard(
                      key: ValueKey(product.id),
                      product: product,
                      onTap: () => onProductTap(product),
                    ),
                  ),
                ),
              );
            },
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
      width: _cardWidth,
      height: 260,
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
