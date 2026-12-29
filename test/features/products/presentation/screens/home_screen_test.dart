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
import 'package:flutter_application_1/features/products/presentation/screen/home_screen.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/category_filter.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/category_product_sections.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_list.dart';

class MockDataSource extends Mock implements ProductsDataSource {}

Product product() => Product(
      id: 1,
      name: 'Ceramic Lamp',
      category: 'Home',
      price: 1899,
      rating: 4,
      description: 'Table lamp',
      image: AppAssets.productImage(null),
    );

ProductPage pageOf(List<Product> products) => ProductPage(
      products: products,
      page: 1,
      limit: 100,
      total: products.length,
    );

void main() {
  late MockDataSource repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    repository = MockDataSource();
  });

  Future<ProductPage> fetch({String? search, String? category}) =>
      repository.fetchProducts(
        search: search ?? any(named: 'search'),
        category: category ?? any(named: 'category'),
        page: any(named: 'page'),
        limit: any(named: 'limit'),
      );

  void respondWith(List<Product> products) {
    when(() => fetch()).thenAnswer((_) async => pageOf(products));
  }

  Future<void> pumpHome(
    WidgetTester tester, {
    ProductViewMode mode = ProductViewMode.list,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(home: HomeScreen(initialViewMode: mode)),
      ),
    );
    await tester.pump();
  }

testWidgets('shows a loader while products load', (tester) async {
  final pending = Completer<ProductPage>();
  when(() => fetch()).thenAnswer((_) => pending.future);

  await pumpHome(tester);
  await tester.pump();

  expect(find.byType(CircularProgressIndicator), findsOneWidget);

  expect(
    find.text('What are you shopping for today?'),
    findsOneWidget,
  );
});

  testWidgets('shows an empty message', (tester) async {
    respondWith([]);

    await pumpHome(tester);
    await tester.pumpAndSettle();

    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('shows an error message', (tester) async {
    when(() => fetch()).thenThrow(Exception('boom'));

    await pumpHome(tester);
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to load products. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('shows the list view', (tester) async {
    respondWith([product()]);

    await pumpHome(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ProductList), findsOneWidget);
    expect(find.byType(CategoryProductSections), findsNothing);
  });

  testWidgets('shows the grid view', (tester) async {
    respondWith([product()]);

    await pumpHome(tester, mode: ProductViewMode.grid);
    await tester.pumpAndSettle();

    expect(find.byType(CategoryProductSections), findsOneWidget);
    expect(find.byType(ProductList), findsNothing);
  });

  testWidgets('waits before searching', (tester) async {
    respondWith([]);
    await pumpHome(tester);
    await tester.pumpAndSettle();
    clearInteractions(repository);

    await tester.enterText(find.byType(EditableText), 'lamp');
    await tester.pump(const Duration(milliseconds: 200));
    verifyNever(() => fetch());

    await tester.pump(const Duration(milliseconds: 200));
    verify(() => fetch(search: 'lamp')).called(greaterThan(0));
  });

  testWidgets('loads the selected category', (tester) async {
    respondWith([product()]);
    await pumpHome(tester);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(CategoryFilter),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => fetch(category: 'Home')).called(1);
  });

  testWidgets('drawer hides Logout for a guest', (tester) async {
    respondWith([]);
    await pumpHome(tester);
    await tester.pumpAndSettle();

    tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Logout'), findsNothing);
  });
}
