import 'package:flutter/painting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_card.dart';

Product testProduct() => const Product(
      id: 1,
      name: 'Test product',
      image: AppAssets.linenOvershirt,
      category: 'Test',
      price: 1,
      rating: 5,
      description: 'Test product',
    );

void main() {
  testWidgets('each product card displays its product image',
      (WidgetTester tester) async {
    final product = testProduct();
    for (final product in [product]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductCard(product: product, onTap: () {}),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      final provider = image.image;
      final asset = provider is ResizeImage ? provider.imageProvider : provider;
      expect(
        asset,
        isA<AssetImage>().having(
          (provider) => provider.assetName,
          'assetName',
          product.image,
        ),
      );
    }
  });

  testWidgets('tapping a product card invokes its callback', (tester) async {
    var tapped = false;
    final product = testProduct();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductCard(
            product: product,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ProductCard));
    expect(tapped, isTrue);
  });
}
