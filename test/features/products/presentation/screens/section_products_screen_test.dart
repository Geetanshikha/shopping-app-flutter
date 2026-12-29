import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/products/application/product_providers.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_page.dart';
import 'package:flutter_application_1/features/products/presentation/screen/section_products_screen.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_grid.dart';

class MockDataSource extends Mock implements ProductsDataSource {}

Product product(
  int id, {
  double price = 100,
  double rating = 4,
  String subcategory = 'Bags',
}) =>
    Product(
      id: id,
      name: 'Product $id',
      category: 'Fashion',
      subcategory: subcategory,
      price: price,
      rating: rating,
      description: 'Test product',
      image: AppAssets.productImage(null),
    );

ProductPage pageOf(List<Product> products, {int page = 1, int? total}) =>
    ProductPage(
      products: products,
      page: page,
      limit: 20,
      total: total ?? products.length,
    );

void main() {
  late MockDataSource repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = MockDataSource();
  });

  Future<ProductPage> fetch({String? search, int? page}) =>
      repository.fetchSectionProducts(
        search: search ?? any(named: 'search'),
        category: 'Fashion',
        subcategory: 'Bags',
        page: page ?? any(named: 'page'),
        limit: 20,
      );

  void respondWith(List<Product> products) {
    when(() => fetch()).thenAnswer((_) async => pageOf(products));
  }

  // pumpAndSettle is avoided because shimmer images may animate forever.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          home: SectionProductsScreen(
            title: 'Bags & Luggage',
            category: 'Fashion',
            subcategory: 'Bags',
          ),
        ),
      ),
    );
    await settle(tester);
  }

  ProductGrid grid(WidgetTester tester) =>
      tester.widget<ProductGrid>(find.byType(ProductGrid));

  List<int> shownIds(WidgetTester tester) =>
      grid(tester).products.map((p) => p.id).toList();

  testWidgets('shows the title and a loader', (tester) async {
    final pending = Completer<ProductPage>();
    when(() => fetch()).thenAnswer((_) => pending.future);

    await pumpScreen(tester);

    expect(find.text('Bags & Luggage'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an empty message', (tester) async {
    respondWith([]);

    await pumpScreen(tester);

    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('shows the API error and retries', (tester) async {
    when(() => fetch()).thenAnswer(
      (_) async => throw const ProductApiException('Server down'),
    );
    await pumpScreen(tester);
    expect(find.text('Server down'), findsOneWidget);

    respondWith([]);
    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('shows only the requested subcategory', (tester) async {
    respondWith([product(1), product(2, subcategory: 'Eyewear')]);

    await pumpScreen(tester);

    expect(shownIds(tester), [1]);
  });

  testWidgets('loads the next page', (tester) async {
    when(() => fetch(page: 1))
        .thenAnswer((_) async => pageOf([product(1)], total: 40));
    when(() => fetch(page: 2))
        .thenAnswer((_) async => pageOf([product(2)], page: 2, total: 40));
    await pumpScreen(tester);

    grid(tester).onEndReached?.call();
    await settle(tester);

    expect(shownIds(tester), [1, 2]);
  });

  testWidgets('waits before searching', (tester) async {
    respondWith([]);
    await pumpScreen(tester);
    clearInteractions(repository);

    await tester.enterText(find.byType(TextField), 'tote');
    await tester.pump(const Duration(milliseconds: 200));
    verifyNever(() => fetch());

    await tester.pump(const Duration(milliseconds: 200));
    verify(() => fetch(search: 'tote')).called(1);
  });

  final sortCases = <String, List<int>>{
    'Price: low to high': [2, 3, 1],
    'Price: high to low': [1, 3, 2],
    'Rating': [3, 1, 2],
  };

  for (final entry in sortCases.entries) {
    testWidgets('sorts by ${entry.key}', (tester) async {
      respondWith([
        product(1, price: 300, rating: 4),
        product(2, price: 100, rating: 3),
        product(3, price: 200, rating: 5),
      ]);
      await pumpScreen(tester);

      await tester.tap(find.byIcon(Icons.tune));
      await settle(tester);
      await tester.tap(find.text(entry.key));
      await settle(tester);
      await settle(tester);

      expect(shownIds(tester), entry.value);
    });
  }
}
