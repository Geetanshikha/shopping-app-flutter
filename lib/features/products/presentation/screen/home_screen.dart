import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/search_utils.dart';
import '../../application/product_providers.dart';
import '../../domain/product.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_list.dart';
import '../widgets/category_filter.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<Product> get _visibleProducts {
    final searchedProducts = filterBySearch(
      ref.watch(productsProvider),
      _searchQuery,
      (product) => '${product.name} ${product.category} ${product.description}',
    );

    if (_selectedCategory == 'All') return searchedProducts;

    return searchedProducts
        .where((product) => product.category == _selectedCategory)
        .toList();
  }

  List<String> get _categories => [
        'All',
        ...ref
            .watch(productsProvider)
            .map((product) => product.category)
            .toSet(),
      ];

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(productViewModeProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: const Text(
          'Kart',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/favourites'),
            tooltip: 'Favourites',
            icon: const Icon(
              Icons.favorite_border,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: () {
              ref.read(productViewModeProvider.notifier).state =
                  viewMode == ProductViewMode.grid
                      ? ProductViewMode.list
                      : ProductViewMode.grid;
            },
            tooltip: viewMode == ProductViewMode.grid
                ? 'Show list view'
                : 'Show grid view',
            icon: Icon(
              viewMode == ProductViewMode.grid
                  ? Icons.view_list_outlined
                  : Icons.grid_view_outlined,
              color: Colors.white,
            ),
          ),
          IconButton(
            onPressed: () => context.push('/cart'),
            icon: const Icon(
              Icons.shopping_cart_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Find your favourite products',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            AppSearchField(
              hintText: 'Search products...',
              onChanged: (query) {
                setState(() => _searchQuery = query);
              },
            ),
            const SizedBox(height: 24),
            CategoryFilter(
              categories: _categories,
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                FocusScope.of(context).unfocus();
                setState(() => _selectedCategory = category);
              },
            ),
            
            const SizedBox(height: 20),
            const Text(
              'Featured Products',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _visibleProducts.isEmpty
                  ? const Center(child: Text('No products found'))
                  : viewMode == ProductViewMode.grid
                      ? ProductGrid(
                          products: _visibleProducts,
                          onProductTap: (product) {
                            context.push('/product/${product.id}');
                          },
                        )
                      : ProductList(
                          products: _visibleProducts,
                          onProductTap: (product) {
                            context.push('/product/${product.id}');
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
