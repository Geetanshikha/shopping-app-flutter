import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/product_providers.dart';
import '../../data/products_repository.dart';
import '../../domain/product.dart';
import '../widgets/product_grid.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/top_image_background.dart';

class SectionProductsScreen extends ConsumerStatefulWidget {
  const SectionProductsScreen({
    required this.title,
    required this.category,
    required this.subcategory,
    super.key,
  });

  final String title;
  final String category;
  final String subcategory;

  @override
  ConsumerState<SectionProductsScreen> createState() =>
      _SectionProductsScreenState();
}

class _SectionProductsScreenState extends ConsumerState<SectionProductsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<Product> _products = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  String _sort = 'Relevance';
  int _requestId = 0;
  Future<void>? _nextPageTask;
  List<Product>? _visibleCache;
  List<Product>? _visibleSource;
  String? _visibleSort;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadFirstPage);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    final requestId = ++_requestId;
    _nextPageTask = null;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _products = [];
      _page = 0;
      _hasMore = true;
    });
    try {
      final result =
          await ref.read(productsRepositoryProvider).fetchSectionProducts(
                search: _searchController.text,
                category: widget.category,
                subcategory: widget.subcategory,
                page: 1,
                limit: 20,
              );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _products = _onlyThisSubcategory(result.products);
        _page = result.page;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loading = false;
        _error = _messageFor(error);
      });
    }
  }

  Future<void> _loadNextPage() {
    final inFlight = _nextPageTask;
    if (inFlight != null) return inFlight;
    if (_loading || _loadingMore || !_hasMore) return Future<void>.value();

    _loadingMore = true;
    final requestId = _requestId;
    final task = _fetchNextPage(requestId);
    _nextPageTask = task;
    return task.whenComplete(() {
      if (identical(_nextPageTask, task)) _nextPageTask = null;
    });
  }

  Future<void> _fetchNextPage(int requestId) async {
    try {
      // The scroll listener can fire during layout. Wait until this frame
      // finishes before publishing the next page.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || requestId != _requestId) return;

      final result =
          await ref.read(productsRepositoryProvider).fetchSectionProducts(
                search: _searchController.text,
                category: widget.category,
                subcategory: widget.subcategory,
                page: _page + 1,
                limit: 20,
              );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _products = [..._products, ..._onlyThisSubcategory(result.products)];
        _page = result.page;
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _loadingMore = false;
        _error = _messageFor(error);
      });
    } finally {
      if (requestId == _requestId && _loadingMore) _loadingMore = false;
    }
  }

  List<Product> get _visibleProducts {
    if (identical(_visibleSource, _products) &&
        _visibleSort == _sort &&
        _visibleCache != null) {
      return _visibleCache!;
    }

    final result = [..._products];
    switch (_sort) {
      case 'Price: low to high':
        result.sort((a, b) => a.price.compareTo(b.price));
      case 'Price: high to low':
        result.sort((a, b) => b.price.compareTo(a.price));
      case 'Rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    _visibleSource = _products;
    _visibleSort = _sort;
    _visibleCache = result;
    return result;
  }

  List<Product> _onlyThisSubcategory(List<Product> products) {
    if (widget.subcategory == 'All') return products;
    final requested = widget.subcategory.trim().toLowerCase();
    return products
        .where(
          (product) => product.subcategory.trim().toLowerCase() == requested,
        )
        .toList();
  }

  String _messageFor(Object error) => error is ProductApiException
      ? error.message
      : 'Unable to load products. Please try again.';

  void _selectSort(String value) {
    if (!mounted) return;
    setState(() => _sort = value);
    _loadFirstPage();
  }

  void _openProduct(Product product) {
    ref.read(productsStateProvider.notifier).recordProductAccess(product);
    context.push(AppRoutes.homeProductFor(product.id));
  }

  @override
  Widget build(BuildContext context) {
    final products = _visibleProducts;
    return TopImageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          scrolledUnderElevation: 0,
          title: Text(widget.title),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) {
                        _debounce?.cancel();
                        _debounce = Timer(
                          const Duration(milliseconds: 350),
                          _loadFirstPage,
                        );
                      },
                      decoration: InputDecoration(
                        hintText: 'Search this section...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFF8065E8),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _FilterButton(
                    selectedFilter: _sort,
                    onSelected: _selectSort,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildContent(products)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<Product> products) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null && products.isEmpty) {
      return _MessageState(message: _error!, onRetry: _loadFirstPage);
    }
    if (products.isEmpty) {
      return const Center(child: Text('No products found'));
    }
    return ProductGrid(
      products: products,
      onProductTap: _openProduct,
      onEndReached: _hasMore ? _loadNextPage : null,
      storageKey: 'section-${widget.category}-${widget.subcategory}',
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.selectedFilter,
    required this.onSelected,
  });

  final String selectedFilter;
  final ValueChanged<String> onSelected;

  static const _filters = [
    'Relevance',
    'Price: low to high',
    'Price: high to low',
    'Rating',
  ];

  Future<void> _open(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter products',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final filter in _filters)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    filter == selectedFilter
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: filter == selectedFilter
                        ? const Color(0xFF8065E8)
                        : Colors.grey,
                  ),
                  title: Text(filter),
                  onTap: () => Navigator.of(context).pop(filter),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && selected != selectedFilter) {
      // Let the bottom-sheet closing animation finish before rebuilding the
      // products screen. Updating the parent during that animation can cause
      // Flutter's "Build scheduled during frame" error.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!context.mounted) return;
      onSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF8065E8),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(context),
        child: const SizedBox(
          width: 54,
          height: 54,
          child: Icon(Icons.tune, color: Colors.white),
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
}