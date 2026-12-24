import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Replace `kart` with the `name:` in your pubspec.yaml.
import 'package:flutter_application_1/features/products/application/product_providers.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_page.dart';

class MockDataSource extends Mock implements ProductsDataSource {}

class MockProduct extends Mock implements Product {}

class MockPage extends Mock implements ProductPage {}

class MockApiException extends Mock implements ProductApiException {}

Product product(int id, {String category = 'Home', double rating = 4}) {
  final p = MockProduct();
  when(() => p.id).thenReturn(id);
  when(() => p.category).thenReturn(category);
  when(() => p.rating).thenReturn(rating);
  return p;
}

ProductPage pageOf(
  List<Product> products, {
  int page = 1,
  bool hasMore = false,
}) {
  final result = MockPage();
  when(() => result.products).thenReturn(products);
  when(() => result.page).thenReturn(page);
  when(() => result.limit).thenReturn(100);
  when(() => result.total).thenReturn(products.length);
  when(() => result.hasMore).thenReturn(hasMore);
  return result;
}

void main() {
  late MockDataSource repository;
  late ProviderContainer container;

  ProductsNotifier notifier() => container.read(productsStateProvider.notifier);
  ProductsState state() => container.read(productsStateProvider);

  Future<ProductPage> fetch({String? search, String? category, int? page}) {
    return repository.fetchProducts(
      search: search ?? any(named: 'search'),
      category: category ?? any(named: 'category'),
      page: page ?? any(named: 'page'),
      limit: any(named: 'limit'),
    );
  }

  setUp(() {
    repository = MockDataSource();
    container = ProviderContainer.test(
      overrides: [productsRepositoryProvider.overrideWithValue(repository)],
    );
  });

  test('starts empty', () {
    expect(state().products, isEmpty);
    expect(state().categories, ['All']);
    expect(state().isLoading, isFalse);
    expect(container.read(productViewModeProvider), ProductViewMode.grid);
  });

  group('loadFirstPage', () {
    test('fetches every page for All and moves fashion to the end', () async {
      final first = pageOf(
        [product(1, category: 'Fashion'), product(2)],
        hasMore: true,
      );
      final second = pageOf(
        [product(3, category: 'Electronics')],
        page: 2,
      );
      when(() => fetch(page: 1)).thenAnswer((_) async => first);
      when(() => fetch(page: 2)).thenAnswer((_) async => second);

      await notifier().loadFirstPage();

      expect(container.read(productsProvider).map((p) => p.id), [2, 3, 1]);
      expect(state().categories, ['All', 'Home', 'Electronics', 'Fashion']);
      expect(state().page, 2);
      expect(state().hasMore, isFalse);
      expect(state().isLoading, isFalse);
    });

    test('fetches only one page for a single category', () async {
      final first = pageOf([product(1)], hasMore: true);
      when(() => fetch()).thenAnswer((_) async => first);

      await notifier().loadFirstPage(category: 'Home');

      expect(state().hasMore, isTrue);
      verify(() => fetch()).called(1);
    });

    test('shows the API error message', () async {
      final error = MockApiException();
      when(() => error.message).thenReturn('Server down');
      when(() => fetch()).thenThrow(error);

      await notifier().loadFirstPage();

      expect(state().errorMessage, 'Server down');
      expect(state().isLoading, isFalse);
    });

    test('shows a generic message for other errors', () async {
      when(() => fetch()).thenThrow(Exception('boom'));

      await notifier().loadFirstPage();

      expect(
        state().errorMessage,
        'Unable to load products. Please try again.',
      );
    });

    test('ignores a stale response', () async {
      final oldRequest = Completer<ProductPage>();
      final newPage = pageOf([product(2)]);
      final oldPage = pageOf([product(1)]);
      when(() => fetch(search: 'old')).thenAnswer((_) => oldRequest.future);
      when(() => fetch(search: 'new')).thenAnswer((_) async => newPage);

      final first = notifier().loadFirstPage(search: 'old');
      await notifier().loadFirstPage(search: 'new');
      oldRequest.complete(oldPage);
      await first;

      expect(state().search, 'new');
      expect(state().products.single.id, 2);
    });
  });

  group('loadNextPage', () {
    setUp(() async {
      final first = pageOf([product(1)], hasMore: true);
      when(() => fetch(page: 1)).thenAnswer((_) async => first);
      await notifier().loadFirstPage(category: 'Home');
    });

    test('appends the next page', () async {
      final second = pageOf([product(2)], page: 2);
      when(() => fetch(page: 2)).thenAnswer((_) async => second);

      await notifier().loadNextPage();

      expect(state().products.map((p) => p.id), [1, 2]);
      expect(state().hasMore, isFalse);
      expect(state().isLoadingMore, isFalse);
    });

    test('does not send a duplicate request', () async {
      final pending = Completer<ProductPage>();
      final second = pageOf([product(2)], page: 2);
      when(() => fetch(page: 2)).thenAnswer((_) => pending.future);

      final a = notifier().loadNextPage();
      final b = notifier().loadNextPage();
      pending.complete(second);
      await Future.wait([a, b]);

      verify(() => fetch(page: 2)).called(1);
    });

    test('keeps products on failure and allows a retry', () async {
      when(() => fetch(page: 2)).thenThrow(Exception('boom'));
      await notifier().loadNextPage();

      expect(state().products, hasLength(1));
      expect(state().errorMessage, isNotNull);

      final second = pageOf([product(2)], page: 2);
      when(() => fetch(page: 2)).thenAnswer((_) async => second);
      await notifier().loadNextPage();

      expect(state().errorMessage, isNull);
      expect(state().products, hasLength(2));
    });
  });

  group('top accessed products', () {
    test('sorts by access count, then rating', () async {
      final items = [
        product(1, rating: 3),
        product(2, rating: 5),
        product(3, rating: 1),
      ];
      final first = pageOf(items);
      when(() => fetch()).thenAnswer((_) async => first);
      await notifier().loadFirstPage();

      notifier().recordProductAccess(items[2]);

      expect(state().accessCounts, {3: 1});
      expect(state().topAccessedProducts.map((p) => p.id), [3, 2, 1]);
    });

    test('returns at most 7', () {
      final items = List.generate(9, (i) => product(i));
      final result = ProductsState(products: items, accessCounts: {0: 1});

      expect(result.topAccessedProducts, hasLength(7));
    });
  });
}
