import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../products/presentation/widgets/category_filter.dart';
import '../../../products/presentation/widgets/category_product_sections.dart';
import '../../application/favourites_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/top_image_background.dart';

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

  Future<void> _refreshFavorites() {
    return ref.read(favouritesProvider.notifier).loadFavorites();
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
    final categories = <String>[
      'All',
      ...allFavouriteProducts.map((product) => product.category).toSet(),
    ];

    return TopImageBackground(
      child: Scaffold (
        backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Favourites'),
        scrolledUnderElevation: 0,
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
                            storageKey: 'favourites-category-filter',
                            categories: categories,
                            selectedCategory: _selectedCategory,
                            onCategorySelected: (category) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: _refreshFavorites,
                              child: favouriteProducts.isEmpty
                                  ? ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        SizedBox(height: 240),
                                        Center(
                                          child: Text(
                                            'No favourites in this category',
                                          ),
                                        ),
                                      ],
                                    )
                                  : CategoryProductSections(
                                      storageKey: 'favourites-product-sections',
                                      products: favouriteProducts,
                                      topProducts: const [],
                                      onProductTap: (product) {
                                        context.push(
                                          AppRoutes.favouritesProductFor(
                                            product.id,
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
      ),
    );
  }
}
