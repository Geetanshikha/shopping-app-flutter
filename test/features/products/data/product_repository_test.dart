import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/network/api_config.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/features/products/data/products_repository.dart';

class MockDioClient extends Mock implements DioClient {}

class MockDio extends Mock implements Dio {}

// Make these match the keys and types in Product.fromJson
// and ProductPage.fromJson.
const productJson = <String, dynamic>{
  'id': 1,
  'name': 'Linen Overshirt',
  'description': 'Cotton linen shirt',
  'price': 2499.0,
  'category': 'Fashion',
  'subCategory': 'Clothing',
  'rating': 4.5,
  'image': 'shirt.png',
};

Map<String, dynamic> pageJson(List<dynamic> groups) => {
      'data': groups,
      'page': 1,
      'limit': 20,
      'total': 1,
    };

final throwsApiError = throwsA(isA<ProductApiException>());

void main() {
  late MockDio dio;
  late ProductsRepository repository;

  setUp(() {
    dio = MockDio();
    final client = MockDioClient();
    when(() => client.dio).thenReturn(dio);
    repository = ProductsRepository(client: client);
  });

  Future<Response<Map<String, dynamic>>> request() =>
      dio.get<Map<String, dynamic>>(
        any(),
        queryParameters: any(named: 'queryParameters'),
      );

  void respondWith(Map<String, dynamic>? data) {
    when(request).thenAnswer(
      (_) async => Response(requestOptions: RequestOptions(), data: data),
    );
  }

  Map<String, dynamic> sentQuery() => verify(
        () => dio.get<Map<String, dynamic>>(
          ApiConfig.productsEndpoint,
          queryParameters: captureAny(named: 'queryParameters'),
        ),
      ).captured.single as Map<String, dynamic>;

  group('fetchProduct', () {
    test('calls the product URL and parses the result', () async {
      respondWith(productJson);

      final product = await repository.fetchProduct(1);

      expect(product.id, 1);
      verify(
        () => dio.get<Map<String, dynamic>>(
          '${ApiConfig.productsEndpoint}/1',
        ),
      ).called(1);
    });

    test('throws when the response is empty', () async {
      respondWith(null);

      await expectLater(repository.fetchProduct(1), throwsApiError);
    });
  });

  group('fetchProducts', () {
    test('sends only page and limit by default', () async {
      respondWith(null);

      await expectLater(repository.fetchProducts(), throwsApiError);

      expect(sentQuery(), {'page': 1, 'limit': 20});
    });

    test('trims search and sends the category', () async {
      respondWith(null);

      await expectLater(
        repository.fetchProducts(
          search: '  shirt ',
          category: 'Fashion',
          page: 2,
          limit: 10,
        ),
        throwsApiError,
      );

      expect(sentQuery(), {
        'search': 'shirt',
        'category': 'Fashion',
        'page': 2,
        'limit': 10,
      });
    });

    test('leaves out blank search and All category', () async {
      respondWith(null);

      await expectLater(
        repository.fetchProducts(search: '   ', category: 'All'),
        throwsApiError,
      );

      expect(sentQuery(), {'page': 1, 'limit': 20});
    });

    test('flattens grouped products into one list', () async {
      respondWith(
        pageJson([
          {
            'subcategories': [
              {
                'products': [productJson],
              },
              {
                'products': [
                  {...productJson, 'id': 2},
                ],
              },
            ],
          },
        ]),
      );

      final page = await repository.fetchProducts();

      expect(page.products.map((p) => p.id), [1, 2]);
    });

    test('returns an empty list when there is no data', () async {
      respondWith(pageJson([]));

      final page = await repository.fetchProducts();

      expect(page.products, isEmpty);
    });

    test('passes Dio errors to the caller', () async {
      when(request).thenThrow(
        DioException(requestOptions: RequestOptions()),
      );

      await expectLater(
        repository.fetchProducts(),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('fetchSectionProducts', () {
    test('sends search, category and subcategory', () async {
      respondWith(null);

      await expectLater(
        repository.fetchSectionProducts(
          search: ' bag ',
          category: 'Fashion',
          subcategory: 'Bags',
        ),
        throwsApiError,
      );

      expect(sentQuery(), {
        'search': 'bag',
        'category': 'Fashion',
        'subCategory': 'Bags',
        'page': 1,
        'limit': 20,
      });
    });

    test('leaves out All filters', () async {
      respondWith(null);

      await expectLater(
        repository.fetchSectionProducts(category: 'All', subcategory: 'All'),
        throwsApiError,
      );

      expect(sentQuery(), {'page': 1, 'limit': 20});
    });
  });
}
