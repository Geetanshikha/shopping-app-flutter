import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

void main() {
  const fullJson = <String, dynamic>{
    'id': 1,
    'name': 'Linen Overshirt',
    'category': 'Fashion',
    'subcategory': 'Clothing',
    'price': 2499,
    'rating': 4.5,
    'description': 'Cotton linen shirt',
    'image': 'shirt.png',
    'stock': 8,
    'is_favorite': true,
  };

  test('constructor sets default values', () {
    const product = Product(
      id: 1,
      name: 'Lamp',
      category: 'Home',
      price: 1899,
      rating: 4,
      description: 'Ceramic lamp',
      image: 'lamp.png',
    );

    expect(product.subcategory, 'Other');
    expect(product.stock, 0);
    expect(product.isFavourite, isFalse);
  });

  group('fromJson', () {
    test('reads every field', () {
      final product = Product.fromJson(fullJson);

      expect(product.id, 1);
      expect(product.name, 'Linen Overshirt');
      expect(product.category, 'Fashion');
      expect(product.subcategory, 'Clothing');
      expect(product.price, 2499.0);
      expect(product.rating, 4.5);
      expect(product.description, 'Cotton linen shirt');
      expect(product.image, AppAssets.productImage('shirt.png'));
      expect(product.stock, 8);
      expect(product.isFavourite, isTrue);
    });

    test('uses defaults when only the id is given', () {
      final product = Product.fromJson({'id': 2});

      expect(product.name, 'Unnamed product');
      expect(product.category, 'Other');
      expect(product.subcategory, 'Other');
      expect(product.price, 0);
      expect(product.rating, 0);
      expect(product.description, '');
      expect(product.image, AppAssets.productImage(null));
      expect(product.stock, 0);
      expect(product.isFavourite, isFalse);
    });

    test('parses price and rating sent as text', () {
      final product = Product.fromJson({
        'id': 3,
        'price': '1999.50',
        'rating': '3.8',
      });

      expect(product.price, 1999.5);
      expect(product.rating, 3.8);
    });

    test('uses 0 for invalid price and rating', () {
      final product = Product.fromJson({
        'id': 4,
        'price': 'free',
        'rating': 'good',
      });

      expect(product.price, 0);
      expect(product.rating, 0);
    });

    for (final key in ['image_url', 'product_image']) {
      test('reads the image from $key', () {
        final product = Product.fromJson({'id': 5, key: 'bag.png'});

        expect(product.image, AppAssets.productImage('bag.png'));
      });
    }

    test('throws when the id is missing', () {
      expect(() => Product.fromJson({}), throwsA(isA<TypeError>()));
    });
  });
}
