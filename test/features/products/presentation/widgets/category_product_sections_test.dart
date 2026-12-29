import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/category_product_sections.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/end_of_list_listener.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_card.dart';

List<Product> makeProducts(int count) => List.generate(
      count,
      (i) => Product(
        id: i + 1,
        name: 'Item ${i + 1}',
        category: 'Home',
        subcategory: 'Lighting',
        price: 100,
        rating: 4,
        description: 'Test product',
        image: AppAssets.productImage(null),
      ),
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> pumpSections(
    WidgetTester tester, {
    required List<Product> products,
    List<Product> topProducts = const [],
    ValueChanged<Product>? onProductTap,
    void Function(String, String, String)? onViewMore,
    String selectedCategory = 'All',
    VoidCallback? onEndReached,
  }) async {
    // Wide enough for the horizontal rail to build all of its items.
    tester.view.physicalSize = const Size(2000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: CategoryProductSections(
              products: products,
              topProducts: topProducts,
              selectedCategory: selectedCategory,
              onProductTap: onProductTap ?? (_) {},
              onViewMore: onViewMore,
              onEndReached: onEndReached,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('shows category and subcategory headings', (tester) async {
    await pumpSections(tester, products: makeProducts(2));

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Lighting'), findsWidgets);
    expect(find.byType(ProductCard), findsNWidgets(2));
    expect(find.text('Trending Now'), findsNothing);
  });

  testWidgets('shows Trending Now when there are top products', (tester) async {
    final products = makeProducts(2);

    await pumpSections(tester, products: products, topProducts: products);

    expect(find.text('Trending Now'), findsOneWidget);
  });

  testWidgets('has no View more for 7 products', (tester) async {
    await pumpSections(
      tester,
      products: makeProducts(7),
      onViewMore: (_, __, ___) {},
    );

    expect(find.byType(ProductCard), findsNWidgets(7));
    expect(find.text('View more'), findsNothing);
  });

  testWidgets('limits the rail to 7 and opens View more', (tester) async {
    final calls = <List<String>>[];
    await pumpSections(
      tester,
      products: makeProducts(9),
      onViewMore: (a, b, c) => calls.add([a, b, c]),
    );

    expect(find.byType(ProductCard), findsNWidgets(7));
    await tester.tap(find.text('See all Lighting'));
    await tester.pump();

    expect(calls, [
      ['Lighting', 'Home', 'Lighting'],
    ]);
  });

  testWidgets('Trending View more sends the selected category', (tester) async {
    final products = makeProducts(3);
    final calls = <List<String>>[];
    await pumpSections(
      tester,
      products: products,
      topProducts: [products.first],
      selectedCategory: 'Home',
      onViewMore: (a, b, c) => calls.add([a, b, c]),
    );

    await tester.tap(find.text('See all products'));
    await tester.pump();

    expect(calls, [
      ['All Products', 'Home', 'All'],
    ]);
  });

  testWidgets('reports the tapped product', (tester) async {
    Product? tapped;
    await pumpSections(
      tester,
      products: makeProducts(2),
      onProductTap: (product) => tapped = product,
    );

    await tester.tap(find.text('Item 1'));
    await tester.pump();

    expect(tapped?.id, 1);
  });

  testWidgets('passes paging details to the end listener', (tester) async {
    void loadMore() {}

    await pumpSections(
      tester,
      products: makeProducts(2),
      onEndReached: loadMore,
    );

    final listener = tester.widget<EndOfListListener>(
      find.byType(EndOfListListener),
    );
    expect(listener.itemCount, 2);
    expect(listener.onEndReached, loadMore);
  });
}
