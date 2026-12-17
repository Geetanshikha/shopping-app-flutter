import 'package:material_ui/material_ui.dart';

import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';

const _listPreviewProductCount = 7;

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
        key: storageKey == null ? null : PageStorageKey<String>(storageKey!),
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (topProducts.isNotEmpty)
            _Section(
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
                      onViewMore: onViewMore != null &&
                              subcategoryEntry.value.length >
                                  _listPreviewProductCount
                          ? () => onViewMore!(
                                subcategoryEntry.key,
                                categoryEntry.key,
                                subcategoryEntry.key,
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
                    _ListViewMoreTile(
                      onTap: onViewMore!,
                      label: title == 'Trending Now'
                          ? 'See all products'
                          : 'See all $title',
                    )
                  else
                    SizedBox(
                      width: 290,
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
                          onTap: () => onProductTap(products[index]),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: ShimmerAssetImage(
                              assetPath: products[index].image,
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
                                    color:
                                        const Color.fromARGB(150, 86, 190, 130),
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      products[index].rating.toStringAsFixed(1),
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
                                  products[index].name,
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
                            products[index].description,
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
                              '₹${products[index].price.toStringAsFixed(0)}',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            backgroundColor:
                                const Color.fromARGB(45, 128, 101, 232),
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
                ],
              ],
            ),
          ),
        ],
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
      height: 84, // match your list card height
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