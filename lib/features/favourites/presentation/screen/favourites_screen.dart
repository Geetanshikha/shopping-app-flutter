import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../products/application/product_providers.dart';
import '../../../products/presentation/widgets/product_grid.dart';
import '../../../products/presentation/widgets/product_list.dart';
import '../../application/favourites_providers.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final favouriteIds = ref.watch(favouritesProvider);
    final favouriteProducts =
        products.where((product) => favouriteIds.contains(product.id)).toList();
    final viewMode = ref.watch(productViewModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        leading: IconButton(
          onPressed: context.pop,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: favouriteProducts.isEmpty
          ? const Center(child: Text('No favourite products yet'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: viewMode == ProductViewMode.grid
                  ? ProductGrid(
                      products: favouriteProducts,
                      onProductTap: (product) {
                        context.push('/product/${product.id}');
                      },
                    )
                  : ProductList(
                      products: favouriteProducts,
                      onProductTap: (product) {
                        context.push('/product/${product.id}');
                      },
                    ),
            ),
    );
  }
}
