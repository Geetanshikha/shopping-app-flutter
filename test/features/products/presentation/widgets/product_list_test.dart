import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/end_of_list_listener.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_list.dart';
import 'package:flutter_application_1/shared/widgets/shimmer_asset_image.dart';

List<Product> makeProducts(
  int count, {
  String category = 'Electronics',
  String subcategory = 'Mobiles',
}) {
  return List.generate(
    count,
    (i) => Product(
      id: i + 1,
      name: 'Product ${i + 1}',
      category: category,
      subcategory: subcategory,
      price: 999 + i * 100,
      rating: 4.5,
      description: 'Test product description ${i + 1}',
      image: 'assets/images/product.png',
    ),
  );
}

void main() {
  Future<void> pumpProductList(
    WidgetTester tester, {
    required List<Product> products,
    List<Product> topProducts = const [],
    ValueChanged<Product>? onProductTap,
    void Function(String, String, String)? onViewMore,
    String selectedCategory = 'All',
    VoidCallback? onEndReached,
    String? storageKey,
  }) async {
  tester.view.physicalSize = const Size(2600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductList(
            products: products,
            topProducts: topProducts,
            onProductTap: onProductTap ?? (_) {},
            onViewMore: onViewMore,
            selectedCategory: selectedCategory,
            onEndReached: onEndReached,
            storageKey: storageKey,
          ),
        ),
      ),
    );

    await tester.pump();
  }

  testWidgets('renders ProductList widget', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(find.byType(ProductList), findsOneWidget);
    expect(find.byType(EndOfListListener), findsOneWidget);
  });

  testWidgets('displays category heading', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(find.text('Electronics'), findsOneWidget);
  });

  testWidgets('displays subcategory heading', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(find.text('Mobiles'), findsOneWidget);
  });

  testWidgets('displays product names', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    for (var i = 1; i <= 3; i++) {
      expect(find.text('Product $i'), findsOneWidget);
    }
  });

  testWidgets('displays product rating', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(2),
    );

    expect(find.text('4.5'), findsNWidgets(2));
    expect(find.byIcon(Icons.star), findsNWidgets(2));
  });

  testWidgets('displays product price', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(2),
    );

    expect(find.text('₹999'), findsOneWidget);
    expect(find.text('₹1099'), findsOneWidget);
  });

  testWidgets('renders ShimmerAssetImage for product images', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(
      find.byType(ShimmerAssetImage),
      findsNWidgets(3),
    );
  });

  testWidgets('shows Trending Now when topProducts are available',
      (tester) async {
    final products = makeProducts(3);

    await pumpProductList(
      tester,
      products: products,
      topProducts: products,
    );

    expect(find.text('Trending Now'), findsOneWidget);
  });

  testWidgets('does not show Trending Now when topProducts are empty',
      (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(find.text('Trending Now'), findsNothing);
  });

  testWidgets('displays trending products', (tester) async {
    final products = makeProducts(5);
    final trendingProducts = [
      const Product(
        id: 101,
        name: 'Trending Product 1',
        category: 'Electronics',
        subcategory: 'Mobiles',
        price: 999,
        rating: 4.5,
        description: 'Trending product',
        image: 'assets/images/product.png',
      ),
      const Product(
        id: 102,
        name: 'Trending Product 2',
        category: 'Electronics',
        subcategory: 'Mobiles',
        price: 1499,
        rating: 4.8,
        description: 'Trending product',
        image: 'assets/images/product.png',
      ),
    ];

    await pumpProductList(
      tester,
      products: products,
      topProducts: trendingProducts,
    );

    expect(find.text('Trending Now'), findsOneWidget);
    expect(find.text('Trending Product 1'), findsOneWidget);
    expect(find.text('Trending Product 2'), findsOneWidget);
  });

  testWidgets('does not show View more for 7 products', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(7),
      onViewMore: (_, __, ___) {},
    );

    expect(find.text('See all Mobiles'), findsNothing);
    expect(find.text('View more'), findsNothing);
  });

  testWidgets('shows View more when subcategory has more than 7 products',
      (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(9),
      onViewMore: (_, __, ___) {},
    );

    expect(find.text('See all Mobiles'), findsOneWidget);
    expect(find.text('View more'), findsOneWidget);
  });

  testWidgets('limits subcategory preview to 7 products', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(10),
    );

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 7'), findsOneWidget);
    expect(find.text('Product 8'), findsNothing);
    expect(find.text('Product 9'), findsNothing);
  });

  testWidgets('calls onViewMore with correct subcategory details',
      (tester) async {
    final calls = <List<String>>[];

    await pumpProductList(
      tester,
      products: makeProducts(9),
      onViewMore: (title, category, subcategory) {
        calls.add([title, category, subcategory]);
      },
    );

    await tester.tap(find.text('See all Mobiles'));
    await tester.pump();

    expect(calls, [
      ['Mobiles', 'Electronics', 'Mobiles'],
    ]);
  });

  testWidgets('shows Trending View more when products exceed topProducts',
      (tester) async {
    final products = makeProducts(5);
    final topProducts = products.take(2).toList();

    await pumpProductList(
      tester,
      products: products,
      topProducts: topProducts,
      selectedCategory: 'Electronics',
      onViewMore: (_, __, ___) {},
    );

    expect(find.text('See all products'), findsOneWidget);
  });

  testWidgets('does not show Trending View more when counts are equal',
      (tester) async {
    final products = makeProducts(3);

    await pumpProductList(
      tester,
      products: products,
      topProducts: products,
      onViewMore: (_, __, ___) {},
    );

    expect(find.text('See all products'), findsNothing);
  });

  testWidgets('calls Trending View more with selected category',
      (tester) async {
    final products = makeProducts(5);
    final calls = <List<String>>[];

    await pumpProductList(
      tester,
      products: products,
      topProducts: products.take(2).toList(),
      selectedCategory: 'Electronics',
      onViewMore: (title, category, subcategory) {
        calls.add([title, category, subcategory]);
      },
    );

    await tester.tap(find.text('See all products'));
    await tester.pump();

    expect(calls, [
      ['All Products', 'Electronics', 'All'],
    ]);
  });

  testWidgets('calls onProductTap with correct product', (tester) async {
    final products = makeProducts(3);
    Product? tappedProduct;

    await pumpProductList(
      tester,
      products: products,
      onProductTap: (product) {
        tappedProduct = product;
      },
    );

    await tester.tap(find.text('Product 1'));
    await tester.pump();

    expect(tappedProduct, isNotNull);
    expect(tappedProduct?.id, 1);
    expect(tappedProduct?.name, 'Product 1');
  });

  testWidgets('uses ValueKey based on product ID', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    expect(
      find.byKey(const ValueKey(1)),
      findsOneWidget,
    );

    expect(
      find.byKey(const ValueKey(2)),
      findsOneWidget,
    );
  });

  testWidgets('passes product count to EndOfListListener', (tester) async {
    await pumpProductList(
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

    await pumpProductList(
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
    await pumpProductList(
      tester,
      products: makeProducts(3),
      storageKey: 'product_list',
    );

    final list = tester.widget<ListView>(
      find.byType(ListView).first,
    );

    expect(list.key, isA<PageStorageKey<String>>());
    expect(
      (list.key as PageStorageKey<String>).value,
      'product_list',
    );
  });

  testWidgets('does not use PageStorageKey when storageKey is null',
      (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    final list = tester.widget<ListView>(
      find.byType(ListView).first,
    );

    expect(list.key, isNull);
  });

  testWidgets('uses AlwaysScrollableScrollPhysics', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    final list = tester.widget<ListView>(
      find.byType(ListView).first,
    );

    expect(
      list.physics,
      isA<AlwaysScrollableScrollPhysics>(),
    );
  });

  testWidgets('uses keyboard dismiss on drag', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    final list = tester.widget<ListView>(
      find.byType(ListView).first,
    );

    expect(
      list.keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );
  });

  testWidgets('disables automatic keep alives on main list', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(3),
    );

    final listFinder = find.byType(ListView).first;

    final delegate = tester.widget<ListView>(listFinder).childrenDelegate;

    expect(delegate, isA<SliverChildBuilderDelegate>());

    final builderDelegate = delegate as SliverChildBuilderDelegate;

    expect(builderDelegate.addAutomaticKeepAlives, isFalse);
  });

  testWidgets('supports an empty product list', (tester) async {
    await pumpProductList(
      tester,
      products: [],
    );

    expect(find.byType(ProductList), findsOneWidget);
    expect(find.text('Trending Now'), findsNothing);
    expect(find.byType(EndOfListListener), findsOneWidget);
  });

  testWidgets('groups products by category and subcategory', (tester) async {
    final products = [
      ...makeProducts(
        2,
        category: 'Electronics',
        subcategory: 'Mobiles',
      ),
      ...makeProducts(
        2,
        category: 'Home',
        subcategory: 'Furniture',
      ),
    ];

    await pumpProductList(
      tester,
      products: products,
    );

    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Mobiles'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Furniture'), findsOneWidget);
  });

  testWidgets('shows category heading only once for multiple subcategories',
      (tester) async {
    final products = [
      ...makeProducts(
        2,
        category: 'Electronics',
        subcategory: 'Mobiles',
      ),
      ...makeProducts(
        2,
        category: 'Electronics',
        subcategory: 'Laptops',
      ),
    ];

    await pumpProductList(
      tester,
      products: products,
    );

    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Mobiles'), findsOneWidget);
    expect(find.text('Laptops'), findsOneWidget);
  });

  testWidgets('supports horizontal product rails', (tester) async {
    await pumpProductList(
      tester,
      products: makeProducts(5),
    );

    final horizontalLists = tester.widgetList<ListView>(
      find.byType(ListView),
    );

    expect(
      horizontalLists.any(
        (list) => list.scrollDirection == Axis.horizontal,
      ),
      isTrue,
    );
  });

  testWidgets('renders empty list without errors', (tester) async {
    await pumpProductList(
      tester,
      products: [],
    );

    expect(tester.takeException(), isNull);
  });
}
