import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_page.dart';

class MockProduct extends Mock implements Product {}

ProductPage buildPage({
  int count = 0,
  int page = 1,
  int limit = 2,
  int? total,
}) {
  return ProductPage(
    products: List.generate(count, (_) => MockProduct()),
    page: page,
    limit: limit,
    total: total,
  );
}

void main() {
  group('hasMore with a total', () {
    test('is true when items remain', () {
      expect(buildPage(total: 5).hasMore, isTrue);
    });

    test('is false when the total ends exactly on the page', () {
      expect(buildPage(count: 2, page: 2, total: 4).hasMore, isFalse);
    });

    test('is false past the total', () {
      expect(buildPage(page: 3, total: 5).hasMore, isFalse);
    });
  });

  group('hasMore without a total', () {
    test('is true for a full page', () {
      expect(buildPage(count: 2).hasMore, isTrue);
    });

    test('is false for a short page', () {
      expect(buildPage(count: 1).hasMore, isFalse);
    });
  });

  group('fromJson', () {
    test('reads page, limit and total', () {
      final result = ProductPage.fromJson({
        'data': <dynamic>[],
        'page': 2,
        'limit': 20,
        'total': 45,
      });

      expect(result.page, 2);
      expect(result.limit, 20);
      expect(result.total, 45);
      expect(result.products, isEmpty);
    });

    test('converts decimal numbers to int', () {
      final result = ProductPage.fromJson({
        'page': 2.0,
        'limit': 20.0,
        'total': 45.0,
      });

      expect(result.page, 2);
      expect(result.limit, 20);
      expect(result.total, 45);
    });

    test('uses defaults for missing fields', () {
      final result = ProductPage.fromJson({});

      expect(result.products, isEmpty);
      expect(result.page, 1);
      expect(result.limit, 100);
      expect(result.total, isNull);
    });

    test('skips entries that are not objects', () {
      final result = ProductPage.fromJson({
        'data': [1, 'text', null],
      });

      expect(result.products, isEmpty);
    });
  });
}
