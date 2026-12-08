import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../products/application/product_providers.dart';
import '../../../products/presentation/widgets/product_grid.dart';
import '../../../products/presentation/widgets/product_list.dart';
import '../../../products/presentation/widgets/category_filter.dart';
import '../../application/favourites_providers.dart';

class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key});

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(favouritesProvider.notifier).loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favouritesState = ref.watch(favouritesProvider);
    final allFavouriteProducts = favouritesState.products;
    final favouriteProducts = _selectedCategory == 'All'
        ? allFavouriteProducts
        : allFavouriteProducts
            .where((product) => product.category == _selectedCategory)
            .toList();
    final viewMode = ref.watch(productViewModeProvider);
    final categories = <String>[
      'All',
      ...allFavouriteProducts.map((product) => product.category).toSet(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        leading: IconButton(
          onPressed: context.pop,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: favouritesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : favouritesState.errorMessage != null
              ? Center(child: Text(favouritesState.errorMessage!))
              : allFavouriteProducts.isEmpty
                  ? const Center(child: Text('No favourite products yet'))
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          CategoryFilter(
                            categories: categories,
                            selectedCategory: _selectedCategory,
                            onCategorySelected: (category) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: favouriteProducts.isEmpty
                                ? const Center(
                                    child:
                                        Text('No favourites in this category'))
                                : viewMode == ProductViewMode.grid
                                    ? ProductGrid(
                                        products: favouriteProducts,
                                        onProductTap: (product) {
                                          context
                                              .push('/product/${product.id}');
                                        },
                                      )
                                    : ProductList(
                                        products: favouriteProducts,
                                        onProductTap: (product) {
                                          context
                                              .push('/product/${product.id}');
                                        },
                                      ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
