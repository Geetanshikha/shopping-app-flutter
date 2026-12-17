import 'package:flutter_application_1/features/products/presentation/screen/home_screen.dart';
import 'package:flutter_application_1/features/products/application/product_providers.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeProductsRepository extends ProductsRepository {
  FakeProductsRepository() : super();

  final _products = const [
    Product(
      id: 1,
      name: 'Linen Overshirt999',
      image: 'assets/images/products/overshirt.webp',
      category: 'Fashion',
      price: 2499,
      rating: 4.8,
      description: 'Linen overshirt',
    ),
    Product(
      id: 2,
      name: 'Wireless Headphones',
      image: 'assets/images/products/headset.png',
      category: 'Electronics',
      price: 3999,
      rating: 4.7,
      description: 'Wireless headphones',
    ),
  ];

  @override
  Future<ProductPage> fetchProducts({
    String? search,
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    final query = search?.trim().toLowerCase() ?? '';
    final products = query.isEmpty
        ? _products
        : _products
            .where((product) => product.name.toLowerCase().contains(query))
            .toList();
    return ProductPage(products: products, page: page, limit: limit);
  }
}

void main() {
  testWidgets('home screen filters products by search query', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider
              .overrideWithValue(FakeProductsRepository()),
        ],
        child: MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Linen Overshirt999'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wireless headphones');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Linen Overshirt999'), findsNothing);
  });
}
