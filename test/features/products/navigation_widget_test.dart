import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/features/products/application/product_providers.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_page.dart';
import 'package:flutter_application_1/features/products/presentation/screen/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class ManyProductsRepository extends ProductsRepository {
  ManyProductsRepository() : super();

  @override
  Future<ProductPage> fetchProducts({
    String? search,
    String? category,
    int page = 1,
    int limit = 100,
  }) async {
    return ProductPage(
      products: List.generate(
        24,
        (index) => Product(
          id: index + 1,
          name: 'Product ${index + 1}',
          image: 'assets/images/products/overshirt.webp',
          category: 'Category ${index % 3}',
          subcategory: 'Subcategory $index',
          price: 100 + index.toDouble(),
          rating: 4.5,
          description: 'Test product',
        ),
      ),
      page: page,
      limit: 24,
      total: 24,
    );
  }
}

class TabSwitchHarness extends StatefulWidget {
  const TabSwitchHarness({super.key});

  @override
  State<TabSwitchHarness> createState() => _TabSwitchHarnessState();
}

class _TabSwitchHarnessState extends State<TabSwitchHarness> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: _index,
            children: const [
              HomeScreen(initialViewMode: ProductViewMode.list),
              Scaffold(body: Center(child: Text('Favourites'))),
            ],
          ),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _index = 0),
              child: const Text('Home'),
            ),
            TextButton(
              onPressed: () => setState(() => _index = 1),
              child: const Text('Favourites'),
            ),
          ],
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Home scroll position survives switching tabs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider
              .overrideWithValue(ManyProductsRepository()),
        ],
        child: MaterialApp(
          home: PageStorage(
            bucket: PageStorageBucket(),
            child: const TabSwitchHarness(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final list = find.byKey(const PageStorageKey<String>('home-product-list'));
    final scrollable = find
        .descendant(
          of: list,
          matching: find.byType(Scrollable),
        )
        .first;
    expect(list, findsOneWidget);
    await tester.drag(list, const Offset(0, -500));
    await tester.pump();

    final offset = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(find.text('Favourites'));
    await tester.pump();
    await tester.tap(find.text('Home'));
    await tester.pump();

    expect(
      tester.state<ScrollableState>(scrollable).position.pixels,
      closeTo(offset, 1),
    );
  });
}
