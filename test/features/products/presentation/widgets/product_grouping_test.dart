import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/product_grouping.dart';

Product makeProduct({
  int id = 1,
  String name = 'Test Product',
  String category = 'Electronics',
  String subcategory = 'Mobiles',
}) {
  return Product(
    id: id,
    name: name,
    category: category,
    subcategory: subcategory,
    price: 999,
    rating: 4.5,
    description: 'Test product description',
    image: 'assets/images/product.png',
  );
}

void main() {
  group('CatalogGroup', () {
    test('creates CatalogGroup with correct values', () {
      final products = [
        makeProduct(),
        makeProduct(id: 2, name: 'Product 2'),
      ];

      final group = CatalogGroup(
        category: 'Electronics',
        subcategory: 'Mobiles',
        products: products,
        showCategoryHeader: true,
      );

      expect(group.category, 'Electronics');
      expect(group.subcategory, 'Mobiles');
      expect(group.products.length, 2);
      expect(group.showCategoryHeader, isTrue);
    });

    test('creates CatalogGroup with showCategoryHeader false', () {
      final group = CatalogGroup(
        category: 'Electronics',
        subcategory: 'Accessories',
        products: [makeProduct()],
        showCategoryHeader: false,
      );

      expect(group.showCategoryHeader, isFalse);
    });
  });

  group('groupProducts', () {
    test('returns empty list when products list is empty', () {
      final result = groupProducts([]);

      expect(result, isEmpty);
    });

    test('creates one group for a single product', () {
      final products = [
        makeProduct(),
      ];

      final result = groupProducts(products);

      expect(result.length, 1);
      expect(result.first.category, 'Electronics');
      expect(result.first.subcategory, 'Mobiles');
      expect(result.first.products.length, 1);
      expect(result.first.showCategoryHeader, isTrue);
    });

    test('groups products by category', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Electronics',
          subcategory: 'Mobiles',
        ),
        makeProduct(
          id: 2,
          category: 'Home',
          subcategory: 'Furniture',
        ),
        makeProduct(
          id: 3,
          category: 'Electronics',
          subcategory: 'Laptops',
        ),
      ];

      final result = groupProducts(products);

      expect(result.length, 3);

      expect(result[0].category, 'Electronics');
      expect(result[1].category, 'Electronics');
      expect(result[2].category, 'Home');
    });

    test('groups products by subcategory within a category', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Electronics',
          subcategory: 'Mobiles',
        ),
        makeProduct(
          id: 2,
          category: 'Electronics',
          subcategory: 'Laptops',
        ),
        makeProduct(
          id: 3,
          category: 'Electronics',
          subcategory: 'Mobiles',
        ),
      ];

      final result = groupProducts(products);

      expect(result.length, 2);

      expect(result[0].subcategory, 'Mobiles');
      expect(result[0].products.length, 2);

      expect(result[1].subcategory, 'Laptops');
      expect(result[1].products.length, 1);
    });

    test('preserves original category order', () {
      final products = [
        makeProduct(id: 1, category: 'Home'),
        makeProduct(id: 2, category: 'Electronics'),
        makeProduct(id: 3, category: 'Fashion'),
        makeProduct(id: 4, category: 'Home'),
      ];

      final result = groupProducts(products);

      final categories = result.map((group) => group.category).toSet().toList();

      expect(
        categories,
        ['Home', 'Electronics', 'Fashion'],
      );
    });

    test('preserves original subcategory order', () {
      final products = [
        makeProduct(
          id: 1,
          subcategory: 'Mobiles',
        ),
        makeProduct(
          id: 2,
          subcategory: 'Laptops',
        ),
        makeProduct(
          id: 3,
          subcategory: 'Accessories',
        ),
      ];

      final result = groupProducts(products);

      expect(
        result.map((group) => group.subcategory).toList(),
        ['Mobiles', 'Laptops', 'Accessories'],
      );
    });

    test('preserves product order within each subcategory', () {
      final products = [
        makeProduct(id: 1, name: 'Product 1'),
        makeProduct(id: 2, name: 'Product 2'),
        makeProduct(id: 3, name: 'Product 3'),
      ];

      final result = groupProducts(products);

      expect(
        result.first.products.map((product) => product.id).toList(),
        [1, 2, 3],
      );
    });

    test('sets category header true for first subcategory', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Electronics',
          subcategory: 'Mobiles',
        ),
        makeProduct(
          id: 2,
          category: 'Electronics',
          subcategory: 'Laptops',
        ),
      ];

      final result = groupProducts(products);

      expect(result[0].showCategoryHeader, isTrue);
      expect(result[1].showCategoryHeader, isFalse);
    });

    test('sets category header true for every new category', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Electronics',
          subcategory: 'Mobiles',
        ),
        makeProduct(
          id: 2,
          category: 'Electronics',
          subcategory: 'Laptops',
        ),
        makeProduct(
          id: 3,
          category: 'Home',
          subcategory: 'Furniture',
        ),
        makeProduct(
          id: 4,
          category: 'Home',
          subcategory: 'Lighting',
        ),
      ];

      final result = groupProducts(products);

      expect(
        result.map((group) => group.showCategoryHeader).toList(),
        [true, false, true, false],
      );
    });

    test('groups multiple products in the same subcategory', () {
      final products = [
        makeProduct(id: 1, name: 'Phone 1'),
        makeProduct(id: 2, name: 'Phone 2'),
        makeProduct(id: 3, name: 'Phone 3'),
        makeProduct(
          id: 4,
          name: 'Laptop',
          subcategory: 'Laptops',
        ),
      ];

      final result = groupProducts(products);

      expect(result.length, 2);
      expect(result[0].products.length, 3);
      expect(result[1].products.length, 1);
    });

    test('handles identical subcategory names in different categories', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Electronics',
          subcategory: 'Accessories',
        ),
        makeProduct(
          id: 2,
          category: 'Fashion',
          subcategory: 'Accessories',
        ),
      ];

      final result = groupProducts(products);

      expect(result.length, 2);

      expect(result[0].category, 'Electronics');
      expect(result[0].subcategory, 'Accessories');

      expect(result[1].category, 'Fashion');
      expect(result[1].subcategory, 'Accessories');
    });

    test('does not combine different categories with same subcategory', () {
      final products = [
        makeProduct(
          id: 1,
          category: 'Home',
          subcategory: 'Storage',
        ),
        makeProduct(
          id: 2,
          category: 'Fashion',
          subcategory: 'Storage',
        ),
      ];

      final result = groupProducts(products);

      expect(result.length, 2);
      expect(result[0].products.length, 1);
      expect(result[1].products.length, 1);
    });
  });
}
