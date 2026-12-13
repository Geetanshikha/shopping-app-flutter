import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../../shared/widgets/app_notification.dart';
import '../../application/product_providers.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../widgets/product_list.dart';
import '../widgets/category_filter.dart';
import '../widgets/category_product_sections.dart';
import 'package:go_router/go_router.dart';
import '../../../cart/application/cart_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productsStateProvider.notifier).loadFirstPage();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _searchProducts(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(productsStateProvider.notifier).loadFirstPage(
            search: query,
            category: _selectedCategory,
          );
    });
  }

  void _openProfile() {
    _scaffoldKey.currentState?.openEndDrawer();
    ref.read(authProvider.notifier).getCurrentUser();
  }

  Future<void> _logout() async {
    Navigator.of(context).pop();
    await ref.read(authProvider.notifier).logout();
    ref.read(cartProvider.notifier).clearCart();
    if (!mounted) return;
    AppNotification.show(context, message: 'Logged out successfully');
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productsStateProvider);
    final products = productState.products;
    final viewMode = ref.watch(productViewModeProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: authState.isProfileLoading
                ? const Center(child: CircularProgressIndicator())
                : authState.profileErrorMessage != null
                    ? Center(child: Text(authState.profileErrorMessage!))
                    : authState.profile == null
                        ? const Center(child: Text('Profile unavailable'))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.account_circle,
                                size: 72,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                authState.profile!.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                authState.profile!.email,
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _logout,
                                  icon: const Icon(Icons.logout),
                                  label: const Text('Log out'),
                                ),
                              ),
                            ],
                          ),
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: GestureDetector(
          onTap: () => context.go('/'),
          child: const Text(
            'Kart',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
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
          IconButton(
            onPressed: _openProfile,
            tooltip: 'Profile',
            icon: const Icon(
              Icons.account_circle_outlined,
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
                _searchProducts(query);
              },
            ),
            const SizedBox(height: 24),
            CategoryFilter(
              categories: productState.categories,
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                FocusScope.of(context).unfocus();
                setState(() => _selectedCategory = category);
                ref.read(productsStateProvider.notifier).loadFirstPage(
                      search: _searchQuery,
                      category: category,
                    );
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: productState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : productState.errorMessage != null && products.isEmpty
                      ? Center(child: Text(productState.errorMessage!))
                      : products.isEmpty
                          ? const Center(child: Text('No products found'))
                          : viewMode == ProductViewMode.grid
                              ? CategoryProductSections(
                                  products: products,
                                  topProducts: productState.topAccessedProducts,
                                  onEndReached: productState.isLoadingMore ||
                                          !productState.hasMore
                                      ? null
                                      : () => ref
                                          .read(productsStateProvider.notifier)
                                          .loadNextPage(),
                                  onProductTap: (product) {
                                    ref
                                        .read(productsStateProvider.notifier)
                                        .recordProductAccess(product);
                                    context.push('/product/${product.id}');
                                  },
                                )
                              : ProductList(
                                  products: products,
                                  topProducts: productState.topAccessedProducts,
                                  onEndReached: productState.isLoadingMore ||
                                          !productState.hasMore
                                      ? null
                                      : () => ref
                                          .read(productsStateProvider.notifier)
                                          .loadNextPage(),
                                  onProductTap: (product) {
                                    ref
                                        .read(productsStateProvider.notifier)
                                        .recordProductAccess(product);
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
