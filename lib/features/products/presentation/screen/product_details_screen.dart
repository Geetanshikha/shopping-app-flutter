import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/product_providers.dart';
import '../../../favourites/application/favourites_providers.dart';
import '../../../cart/application/cart_providers.dart';
import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';
import '../../../../shared/widgets/app_notification.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../../shared/widgets/top_image_background.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int quantity = 1;
  late Future<Product> _productFuture;

  @override
  void initState() {
    super.initState();
    _productFuture =
        ref.read(productsRepositoryProvider).fetchProduct(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _productFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: context.pop,
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            body: const Center(child: Text('Product not found')),
          );
        }

        return _buildProductView(context, snapshot.data!);
      },
    );
  }

  void _showLoginDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Login required'),
        content: const Text('Please log in to add items to your cart or favourites.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push('/login'); // check your route path
            },
            child: const Text('Log in'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductView(BuildContext context, Product product) {
    final isFavourite = ref.watch(
      favouritesProvider.select(
        (state) => state.favouriteIds.contains(product.id),
      ),
    );
    final isAuthenticated = ref.watch(
      authProvider.select((state) => state.isAuthenticated),
    );

    return TopImageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          leading: IconButton(
            onPressed: () {
              context.pop();
            },
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text('Product Details'),
          actions: [
            IconButton(
              onPressed: !isAuthenticated
                  ? null
                  : () async {
                final updated = await ref
                    .read(favouritesProvider.notifier)
                    .toggleFavorite(product.id);
                if (!context.mounted) return;
                AppNotification.show(
                  context,
                  message: updated
                      ? isFavourite
                          ? 'Removed from favourites'
                          : 'Added to favourites'
                      : 'Could not update favourites',
                  isError: !updated,
                );
              },
              color: Colors.white,
              disabledColor: Colors.grey,
              tooltip:
                  isFavourite ? 'Remove from favourites' : 'Add to favourites',
              icon: Icon(
                isFavourite ? Icons.favorite : Icons.favorite_border,
                color: isAuthenticated && isFavourite ? Colors.redAccent : null,
              ),
            ),
          ],
        ),
        body: ScrollConfiguration(
          behavior: const MaterialScrollBehavior().copyWith(overscroll: false),
          child: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                32 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ShimmerAssetImage(
                      assetPath: product.image,
                      height: 280,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Product Category
                  Text(
                    product.category,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Product Name
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Product Rating
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        product.rating.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Product Price
                  Text(
                    '₹${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Description Heading
                  const Text(
                    'Description',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Product Description
                  Text(
                    product.description,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quantity Selector
                  Row(
                    children: [
                      const Text(
                        'Quantity',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: isAuthenticated && quantity > 1
                            ? () => setState(() => quantity--)
                            : null,
                        color: Colors.white,
                        disabledColor: Colors.grey,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        onPressed: isAuthenticated
                            ? () => setState(() => quantity++)
                            : null,
                        color: Colors.white,
                        disabledColor: Colors.grey,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Add To Cart Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8065E8),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF2C2C2C),
                        disabledForegroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isAuthenticated
                          ? () async {
                              final added = await ref
                                  .read(cartProvider.notifier)
                                  .addToCart(product, quantity);
                              if (!context.mounted) return;
                              AppNotification.show(
                                context,
                                message: added
                                    ? 'Added successfully'
                                    : 'Could not add product to cart',
                                isError: !added,
                              );
                            }
                          : null,
                      child: const Text(
                        'Add to Cart',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  if (!isAuthenticated) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => _showLoginDialog(context),
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: const Text('Please log in to shop and save favourites'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}