import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/end_of_list_listener.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_card.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_grid.dart';

List<Product> makeProducts(int count) {
  return List.generate(
    count,
    (i) => Product(
      id: i + 1,
      name: 'Product ${i + 1}',
      category: 'Electronics',
      subcategory: 'Accessories',
      price: 100 + i * 100,
      rating: 4.5,
      description: 'Test product description ${i + 1}',
      image: 'assets/images/product.png',
    ),
  );
}

void main() {
  Future<void> pumpProductGrid(
    WidgetTester tester, {
    required List<Product> products,
    ValueChanged<Product>? onProductTap,
    VoidCallback? onEndReached,
    String? storageKey,
  }) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductGrid(
            products: products,
            onProductTap: onProductTap ?? (_) {},
            onEndReached: onEndReached,
            storageKey: storageKey,
          ),
        ),
      ),
    );

    await tester.pump();
  }

  testWidgets('displays all products in the grid', (tester) async {
    final products = makeProducts(4);

    await pumpProductGrid(
      tester,
      products: products,
    );

    expect(find.byType(ProductGrid), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(4));

    for (final product in products) {
      expect(find.text(product.name), findsOneWidget);
    }
  });

  testWidgets('uses a two-column grid layout', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(4),
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

    expect(delegate.crossAxisCount, 2);
    expect(delegate.crossAxisSpacing, 12);
    expect(delegate.mainAxisSpacing, 12);
    expect(delegate.childAspectRatio, 0.58);
  });

  testWidgets('calls onProductTap with the correct product', (tester) async {
    final products = makeProducts(3);
    Product? selectedProduct;

    await pumpProductGrid(
      tester,
      products: products,
      onProductTap: (product) {
        selectedProduct = product;
      },
    );

    await tester.tap(find.text('Product 1'));
    await tester.pump();

    expect(selectedProduct, isNotNull);
    expect(selectedProduct?.id, 1);
    expect(selectedProduct?.name, 'Product 1');
  });

  testWidgets('assigns ValueKey using product ID', (tester) async {
    final products = makeProducts(3);

    await pumpProductGrid(
      tester,
      products: products,
    );

    final firstCard = tester.widget<ProductCard>(
      find.byKey(const ValueKey(1)),
    );

    expect(firstCard.product.id, 1);
  });

  testWidgets('passes product count to EndOfListListener', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(5),
    );

    final listener = tester.widget<EndOfListListener>(
      find.byType(EndOfListListener),
    );

    expect(listener.itemCount, 5);
  });

  testWidgets('passes onEndReached callback to EndOfListListener',
      (tester) async {
    void loadMore() {}

    await pumpProductGrid(
      tester,
      products: makeProducts(5),
      onEndReached: loadMore,
    );

    final listener = tester.widget<EndOfListListener>(
      find.byType(EndOfListListener),
    );

    expect(listener.onEndReached, loadMore);
  });

  testWidgets('uses PageStorageKey when storageKey is provided',
      (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(3),
      storageKey: 'products_grid',
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    expect(grid.key, isA<PageStorageKey<String>>());
    expect((grid.key as PageStorageKey<String>).value, 'products_grid');
  });

  testWidgets('does not use PageStorageKey when storageKey is null',
      (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(3),
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    expect(grid.key, isNull);
  });

  testWidgets('supports an empty product list', (tester) async {
    await pumpProductGrid(
      tester,
      products: [],
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    final delegate = grid.childrenDelegate as SliverChildBuilderDelegate;

    expect(delegate.childCount, 0);
    expect(find.byType(ProductCard), findsNothing);
  });

  testWidgets('uses AlwaysScrollableScrollPhysics', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(2),
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    expect(
      grid.physics,
      isA<AlwaysScrollableScrollPhysics>(),
    );
  });

  testWidgets('disables automatic keep alives', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(3),
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    final delegate = grid.childrenDelegate as SliverChildBuilderDelegate;

    expect(delegate.addAutomaticKeepAlives, isFalse);
  });

  testWidgets('uses keyboard dismiss on drag', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(5),
    );

    final grid = tester.widget<GridView>(
      find.byType(GridView),
    );

    expect(
      grid.keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );
  });

  testWidgets('renders inside EndOfListListener', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(3),
    );

    expect(
      find.descendant(
        of: find.byType(EndOfListListener),
        matching: find.byType(GridView),
      ),
      findsOneWidget,
    );
  });

    testWidgets('supports scrolling through products', (tester) async {
    await pumpProductGrid(
      tester,
      products: makeProducts(20),
    );

    expect(find.text('Product 1'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Product 20'),
      500,
      scrollable: find
          .descendant(
            of: find.byType(GridView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.text('Product 20'), findsOneWidget);
  });
}
