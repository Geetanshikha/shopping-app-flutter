import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';
import 'end_of_list_listener.dart';
import 'product_grouping.dart';

const _listPreviewProductCount = 7;
const _rowHeight = 100.0;
const _rowWidth = 290.0;
const _rowGap = 12.0;

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.onProductTap,
    this.topProducts = const [],
    this.onViewMore,
    this.selectedCategory = 'All',
    this.onEndReached,
    this.storageKey,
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
            return _Section(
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
            );
          }

          final groupIndex = index - leading;
          final group = groups[groupIndex];
          final nextStartsCategory = groupIndex + 1 < groups.length &&
              groups[groupIndex + 1].showCategoryHeader;
          return Padding(
            padding: EdgeInsets.only(
              bottom: nextStartsCategory || groupIndex == groups.length - 1
                  ? 24
                  : 0,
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
                _Section(
                  title: group.subcategory,
                  products: group.products,
                  onProductTap: onProductTap,
                  onViewMore: onViewMore != null &&
                          group.products.length > _listPreviewProductCount
                      ? () => onViewMore!(
                            group.subcategory,
                            group.category,
                            group.subcategory,
                          )
                      : null,
                  titleStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.products,
    required this.onProductTap,
    this.onViewMore,
    this.titleStyle,
  });

  final String title;
  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onViewMore;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final visibleProductCount = products.length > _listPreviewProductCount
        ? _listPreviewProductCount
        : products.length;
    final itemCount = visibleProductCount + (onViewMore == null ? 0 : 1);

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
            height: _rowHeight,
            child: ListView.builder(
              key: PageStorageKey<String>('rail-$title'),
              scrollDirection: Axis.horizontal,
              primary: false,
              addAutomaticKeepAlives: false,
              scrollCacheExtent: const ScrollCacheExtent.pixels(180),
              itemExtent: _rowWidth + _rowGap,
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (onViewMore != null && index == visibleProductCount) {
                  return Padding(
                    padding: const EdgeInsets.only(right: _rowGap),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _ListViewMoreTile(
                        onTap: onViewMore!,
                        label: title == 'Trending Now'
                            ? 'See all products'
                            : 'See all $title',
                      ),
                    ),
                  );
                }

                final product = products[index];
                return Padding(
                  padding: const EdgeInsets.only(right: _rowGap),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _ListProductTile(
                      key: ValueKey(product.id),
                      product: product,
                      onTap: () => onProductTap(product),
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

class _ListProductTile extends StatelessWidget {
  const _ListProductTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: _rowWidth,
        child: Card(
          color: const Color.fromARGB(34, 232, 231, 237),
          elevation: 3,
          shadowColor: Colors.black54,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(
              color: Color.fromARGB(45, 255, 255, 255),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            onTap: onTap,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ShimmerAssetImage(
                assetPath: product.image,
                height: 72,
                width: 72,
              ),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(70, 31, 157, 85),
                    border: Border.all(
                      color: const Color.fromARGB(150, 86, 190, 130),
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.star,
                        size: 11,
                        color: Color(0xFFFFC107),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              product.description,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: Chip(
              avatar: const Icon(
                Icons.sell_outlined,
                size: 13,
                color: Colors.white,
              ),
              label: Text(
                '₹${product.price.toStringAsFixed(0)}',
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: const Color.fromARGB(45, 128, 101, 232),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              labelPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              side: const BorderSide(color: Color(0xFF8065E8)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListViewMoreTile extends StatelessWidget {
  const _ListViewMoreTile({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  static const _accent = Color(0xFFB6A8FF);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);

    return SizedBox(
      width: 180,
      height: 84,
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
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accent,
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Color(0xFF1A1530),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'View more',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
