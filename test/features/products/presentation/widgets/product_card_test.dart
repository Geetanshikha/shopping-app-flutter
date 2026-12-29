import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_card.dart';
import 'package:flutter_application_1/shared/widgets/shimmer_asset_image.dart';

Product makeProduct({
  int id = 1,
  String name = 'Test Product',
  String description = 'This is a test product description.',
  double price = 999,
  double rating = 4.5,
  String image = 'assets/images/product.png',
}) {
  return Product(
    id: id,
    name: name,
    category: 'Electronics',
    subcategory: 'Accessories',
    price: price,
    rating: rating,
    description: description,
    image: image,
  );
}

void main() {
  Future<void> pumpProductCard(
    WidgetTester tester, {
    required Product product,
    VoidCallback? onTap,
  }) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: ProductCard(
                product: product,
                onTap: onTap ?? () {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
  }

  testWidgets('renders product name', (tester) async {
    final product = makeProduct(name: 'Wireless Headphones');

    await pumpProductCard(tester, product: product);

    expect(find.text('Wireless Headphones'), findsOneWidget);
  });

  testWidgets('displays product rating', (tester) async {
    final product = makeProduct(rating: 4.5);

    await pumpProductCard(tester, product: product);

    expect(find.text('4.5'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  testWidgets('displays product price', (tester) async {
    final product = makeProduct(price: 1499);

    await pumpProductCard(tester, product: product);

    expect(find.text('₹1499'), findsOneWidget);
    expect(find.byIcon(Icons.sell_outlined), findsOneWidget);
  });

  testWidgets('displays product description', (tester) async {
    final product = makeProduct(
      description: 'Premium quality wireless headphones.',
    );

    await pumpProductCard(tester, product: product);

    expect(
      find.text('Premium quality wireless headphones.'),
      findsOneWidget,
    );
  });

  testWidgets('renders ShimmerAssetImage for product image', (tester) async {
    final product = makeProduct();

    await pumpProductCard(tester, product: product);

    expect(find.byType(ShimmerAssetImage), findsOneWidget);
  });

  testWidgets('calls onTap when product card is tapped', (tester) async {
    var tapped = false;

    await pumpProductCard(
      tester,
      product: makeProduct(),
      onTap: () => tapped = true,
    );

    await tester.tap(find.byType(ProductCard));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('renders inside RepaintBoundary', (tester) async {
    await pumpProductCard(
      tester,
      product: makeProduct(),
    );

    expect(
      find.descendant(
        of: find.byType(ProductCard),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
  });

  testWidgets('product name uses ellipsis for long text', (tester) async {
    final product = makeProduct(
      name: 'This is a very long product name that should be truncated',
    );

    await pumpProductCard(tester, product: product);

    final nameFinder = find.text(product.name);
    final textWidget = tester.widget<Text>(nameFinder);

    expect(textWidget.maxLines, 1);
    expect(textWidget.overflow, TextOverflow.ellipsis);
  });

  testWidgets('description is limited to two lines', (tester) async {
    final product = makeProduct(
      description: 'This is a very long description of the product. '
          'It contains additional details about product features, '
          'quality, specifications and other information.',
    );

    await pumpProductCard(tester, product: product);

    final descriptionFinder = find.text(product.description);
    final textWidget = tester.widget<Text>(descriptionFinder);

    expect(textWidget.maxLines, 2);
    expect(textWidget.overflow, TextOverflow.clip);
  });

  testWidgets('displays correct product information together', (tester) async {
    final product = makeProduct(
      name: 'Smart Watch',
      description: 'Premium AMOLED smartwatch.',
      price: 2499,
      rating: 4.8,
    );

    await pumpProductCard(tester, product: product);

    expect(find.text('Smart Watch'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('₹2499'), findsOneWidget);
    expect(
      find.text('Premium AMOLED smartwatch.'),
      findsOneWidget,
    );
  });
}
