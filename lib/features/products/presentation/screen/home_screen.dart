import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/product_providers.dart';
import '../../domain/product.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../widgets/product_list.dart';
import '../widgets/category_filter.dart';
import '../widgets/category_product_sections.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/app_notification.dart';
import '../../../../shared/widgets/top_image_background.dart';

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
    final isAuthenticated =
        ref.watch(authProvider.select((auth) => auth.isAuthenticated));
    final categories =
        ref.watch(productsStateProvider.select((state) => state.categories));

    return TopImageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
                  leading:
                      const Icon(Icons.receipt_long, color: Colors.white70),
                  title: const Text('Orders'),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.profileOrders);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.settings_outlined,
                    color: Colors.white70,
                  ),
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
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          scrolledUnderElevation: 0,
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
                'What are you shopping for today?',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              AppSearchField(
                hintText: 'Search products...',
                onChanged: (query) {
                  _searchQuery = query;
                  _searchProducts(query);
                },
              ),
              const SizedBox(height: 24),
              CategoryFilter(
                storageKey: 'home-category-filter',
                categories: categories,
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
                child: _HomeCatalog(
                  selectedCategory: _selectedCategory,
                  initialViewMode: widget.initialViewMode,
                  onRefresh: _refreshProducts,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCatalog extends ConsumerWidget {
  const _HomeCatalog({
    required this.selectedCategory,
    required this.initialViewMode,
    required this.onRefresh,
  });

  final String selectedCategory;
  final ProductViewMode? initialViewMode;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading =
        ref.watch(productsStateProvider.select((state) => state.isLoading));
    final errorMessage =
        ref.watch(productsStateProvider.select((state) => state.errorMessage));
    final products =
        ref.watch(productsStateProvider.select((state) => state.products));
    final topProducts = ref.watch(
      productsStateProvider.select((state) => state.topAccessedProducts),
    );
    final hasMore =
        ref.watch(productsStateProvider.select((state) => state.hasMore));
    final isLoadingMore =
        ref.watch(productsStateProvider.select((state) => state.isLoadingMore));
    final viewMode = initialViewMode ?? ref.watch(productViewModeProvider);

    void openSection(String title, String category, String subcategory) {
      context.push(
        AppRoutes.homeSectionFor(
          title: title,
          category: category,
          subcategory: subcategory,
        ),
      );
    }

    void openProduct(Product product) {
      ref.read(productsStateProvider.notifier).recordProductAccess(product);
      context.push(
        initialViewMode == ProductViewMode.list
            ? AppRoutes.homeListProductFor(product.id)
            : AppRoutes.homeProductFor(product.id),
      );
    }

    final onEndReached = isLoadingMore || !hasMore
        ? null
        : () => ref.read(productsStateProvider.notifier).loadNextPage();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: isLoading
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 240),
                Center(child: CircularProgressIndicator()),
              ],
            )
          : errorMessage != null && products.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 240),
                    Center(child: Text(errorMessage)),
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
                          topProducts: topProducts,
                          selectedCategory: selectedCategory,
                          onViewMore: openSection,
                          onEndReached: onEndReached,
                          onProductTap: openProduct,
                        )
                      : ProductList(
                          storageKey: 'home-product-list',
                          products: products,
                          topProducts: topProducts,
                          selectedCategory: selectedCategory,
                          onViewMore: openSection,
                          onEndReached: onEndReached,
                          onProductTap: openProduct,
                        ),
    );
  }
}