import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/product_providers.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../widgets/product_list.dart';
import '../widgets/category_filter.dart';
import '../widgets/category_product_sections.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/app_notification.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({this.initialViewMode, super.key});

  final ProductViewMode? initialViewMode;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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

  Future<void> _refreshProducts() {
    return ref.read(productsStateProvider.notifier).loadFirstPage(
          search: _searchQuery,
          category: _selectedCategory,
        );
  }

  Future<void> _logout() async {
    Navigator.of(context).pop();
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    AppNotification.show(context, message: 'Logged out successfully');
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;
    final productState = ref.watch(productsStateProvider);
    final products = productState.products;
    final viewMode =
        widget.initialViewMode ?? ref.watch(productViewModeProvider);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: const Color(0xFF1A1A1A),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Text(
                  'Kart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long, color: Colors.white70),
                title: const Text('Orders'),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.profileOrders);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.settings_outlined, color: Colors.white70),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.profileSettings);
                },
              ),
              const Spacer(),
              if (isAuthenticated)
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white70),
                  title: const Text('Logout'),
                  onTap: _logout,
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: GestureDetector(
          onTap: () => context.go(AppRoutes.home),
          child: const Text(
            'Kart',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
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
              storageKey: 'home-category-filter',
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
              child: RefreshIndicator(
                onRefresh: _refreshProducts,
                child: productState.isLoading
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 240),
                          Center(child: CircularProgressIndicator()),
                        ],
                      )
                    : productState.errorMessage != null && products.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 240),
                              Center(child: Text(productState.errorMessage!)),
                            ],
                          )
                        : products.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: const [
                                  SizedBox(height: 240),
                                  Center(child: Text('No products found')),
                                ],
                              )
                            : viewMode == ProductViewMode.grid
                                ? CategoryProductSections(
                                    products: products,
                                    topProducts:
                                        productState.topAccessedProducts,
                                    selectedCategory: _selectedCategory,
                                    onViewMore: (title, category, subcategory) {
                                      context.push(AppRoutes.homeSectionFor(
                                        title: title,
                                        category: category,
                                        subcategory: subcategory,
                                      ));
                                    },
                                    onEndReached: productState.isLoadingMore ||
                                            !productState.hasMore
                                        ? null
                                        : () => ref
                                            .read(
                                                productsStateProvider.notifier)
                                            .loadNextPage(),
                                    onProductTap: (product) {
                                      ref
                                          .read(productsStateProvider.notifier)
                                          .recordProductAccess(product);
                                      context.push(
                                        widget.initialViewMode ==
                                                ProductViewMode.list
                                            ? AppRoutes.homeListProductFor(
                                                product.id)
                                            : AppRoutes.homeProductFor(
                                                product.id),
                                      );
                                    },
                                  )
                                : ProductList(
                                    storageKey: 'home-product-list',
                                    products: products,
                                    topProducts:
                                        productState.topAccessedProducts,
                                    selectedCategory: _selectedCategory,
                                    onViewMore: (title, category, subcategory) {
                                      context.push(AppRoutes.homeSectionFor(
                                        title: title,
                                        category: category,
                                        subcategory: subcategory,
                                      ));
                                    },
                                    onEndReached: productState.isLoadingMore ||
                                            !productState.hasMore
                                        ? null
                                        : () => ref
                                            .read(
                                                productsStateProvider.notifier)
                                            .loadNextPage(),
                                    onProductTap: (product) {
                                      ref
                                          .read(productsStateProvider.notifier)
                                          .recordProductAccess(product);
                                      context.push(
                                        widget.initialViewMode ==
                                                ProductViewMode.list
                                            ? AppRoutes.homeListProductFor(
                                                product.id)
                                            : AppRoutes.homeProductFor(
                                                product.id),
                                      );
                                    },
                                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
