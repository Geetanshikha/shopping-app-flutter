import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;

import '../data/products_repository.dart';
import '../domain/product.dart';
import '../domain/product_page.dart';

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepository();
});

final productsStateProvider = NotifierProvider<ProductsNotifier, ProductsState>(
  ProductsNotifier.new,
);

final productsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productsStateProvider).products;
});

enum ProductViewMode { grid, list }

final productViewModeProvider = StateProvider<ProductViewMode>((ref) {
  return ProductViewMode.grid;
});

class ProductsState {
  const ProductsState({
    this.products = const [],
    this.categories = const ['All'],
    this.page = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.search = '',
    this.category = 'All',
    this.accessCounts = const {},
  });

  final List<Product> products;
  final List<String> categories;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final String search;
  final String category;
  final Map<int, int> accessCounts;

  List<Product> get topAccessedProducts {
    if (accessCounts.isEmpty) return const [];

    final sorted = [...products]..sort((a, b) {
        final accessDifference =
            (accessCounts[b.id] ?? 0).compareTo(accessCounts[a.id] ?? 0);
        return accessDifference != 0
            ? accessDifference
            : b.rating.compareTo(a.rating);
      });
    return sorted.take(7).toList();
  }

  ProductsState copyWith({
    List<Product>? products,
    List<String>? categories,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    String? search,
    String? category,
    Map<int, int>? accessCounts,
    bool clearError = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      search: search ?? this.search,
      category: category ?? this.category,
      accessCounts: accessCounts ?? this.accessCounts,
    );
  }
}

class ProductsNotifier extends Notifier<ProductsState> {
  int _requestId = 0;

  @override
  ProductsState build() => const ProductsState();

  void recordProductAccess(Product product) {
    final accessCounts = {...state.accessCounts};
    accessCounts.update(product.id, (count) => count + 1, ifAbsent: () => 1);
    state = state.copyWith(accessCounts: accessCounts);
  }

  List<Product> _moveFashionToEnd(List<Product> products) {
    final nonFashionProducts = products
        .where((product) => product.category.toLowerCase() != 'fashion')
        .toList();
    final fashionProducts = products
        .where((product) => product.category.toLowerCase() == 'fashion')
        .toList();

    return [...nonFashionProducts, ...fashionProducts];
  }

  Future<ProductPage> _fetchAllProducts({
    required String search,
    required String category,
  }) async {
    var page = await ref.read(productsRepositoryProvider).fetchProducts(
          search: search,
          category: category,
          page: 1,
          limit: 100,
        );
    final products = [...page.products];

    while (page.hasMore) {
      page = await ref.read(productsRepositoryProvider).fetchProducts(
            search: search,
            category: category,
            page: page.page + 1,
            limit: 100,
          );
      products.addAll(page.products);
    }

    return ProductPage(
      products: products,
      page: page.page,
      limit: page.limit,
      total: page.total,
    );
  }

  Future<void> loadFirstPage({
    String search = '',
    String category = 'All',
  }) async {
    final requestId = ++_requestId;
    final knownCategories = state.categories;
    final knownAccessCounts = state.accessCounts;
    state = ProductsState(
      isLoading: true,
      categories: knownCategories,
      search: search,
      category: category,
      accessCounts: knownAccessCounts,
    );

    try {
      final result = category == 'All'
          ? await _fetchAllProducts(search: search, category: category)
          : await ref.read(productsRepositoryProvider).fetchProducts(
                search: search,
                category: category,
                page: 1,
                limit: 100,
              );
      if (requestId != _requestId) return;
      final categories = {
        ...knownCategories,
        ...result.products.map((product) => product.category),
      }.toList();
      final fashionIndex = categories
          .indexWhere((category) => category.toLowerCase() == 'fashion');
      if (fashionIndex != -1) {
        final fashionCategory = categories.removeAt(fashionIndex);
        categories.add(fashionCategory);
      }
      state = ProductsState(
        products: _moveFashionToEnd(result.products),
        categories: categories,
        page: result.page,
        hasMore: result.hasMore,
        search: search,
        category: category,
        accessCounts: knownAccessCounts,
      );
    } catch (error) {
      if (requestId != _requestId) return;
      state = ProductsState(
        search: search,
        category: category,
        errorMessage: _messageFor(error),
        accessCounts: knownAccessCounts,
      );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final requestId = _requestId;
    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final result = await ref.read(productsRepositoryProvider).fetchProducts(
            search: state.search,
            category: state.category,
            page: state.page + 1,
            limit: 100,
          );
      if (requestId != _requestId) return;
      state = state.copyWith(
        products: _moveFashionToEnd([...state.products, ...result.products]),
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
      );
    } catch (error) {
      if (requestId != _requestId) return;
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: _messageFor(error),
      );
    }
  }

  String _messageFor(Object error) {
    if (error is ProductApiException) return error.message;
    return 'Unable to load products. Please try again.';
  }
}
