import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/network/api_config.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/features/favourites/data/favourites_repository.dart';

class MockDio extends Mock implements Dio {}

class MockDioClient extends Mock implements DioClient {}

Response<T> response<T>([T? data, int status = 200]) => Response<T>(
      requestOptions: RequestOptions(),
      data: data,
      statusCode: status,
    );

const item = {
  'id': 1,
  'name': 'Lamp',
  'category': 'Home',
  'price': 1899,
  'rating': 4,
  'description': 'Table lamp',
};

void main() {
  late MockDio dio;
  late FavouritesRepository repository;

  setUp(() {
    dio = MockDio();
    final client = MockDioClient();
    when(() => client.dio).thenReturn(dio);
    repository = FavouritesRepository(client: client);
  });

  void respondWith(dynamic data) {
    when(() => dio.get<dynamic>(any()))
        .thenAnswer((_) async => response<dynamic>(data));
  }

  test('addFavorite posts the product id', () async {
    when(() => dio.post<void>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => response<void>());

    await repository.addFavorite(5);

    verify(() => dio.post<void>(
          ApiConfig.favoritesEndpoint,
          data: {'product_id': 5},
        ),).called(1);
  });

  test('removeFavorite calls delete with the id', () async {
    when(() => dio.delete<void>(any()))
        .thenAnswer((_) async => response<void>());

    await repository.removeFavorite(5);

    verify(() => dio.delete<void>('${ApiConfig.favoritesEndpoint}/5'))
        .called(1);
  });

  test('reads a plain list', () async {
    respondWith([item]);
    final products = await repository.getFavorites();
    expect(products.single.id, 1);
  });

  for (final key in ['data', 'favorites', 'products']) {
    test('reads a list under "$key"', () async {
      respondWith(<String, dynamic>{
        key: [item],
      });
      final products = await repository.getFavorites();
      expect(products.single.id, 1);
    });
  }

  test('reads a nested product', () async {
    respondWith([
      <String, dynamic>{'product': item},
    ]);
    final products = await repository.getFavorites();
    expect(products.single.id, 1);
  });

  test('unknown response gives an empty list', () async {
    respondWith('hello');
    expect(await repository.getFavorites(), isEmpty);
  });

  test('invalid list throws', () async {
    respondWith(<String, dynamic>{'data': 'wrong'});
    await expectLater(
      repository.getFavorites(),
      throwsA(isA<FavoritesApiException>()),
    );
  });

  test('401 asks the user to sign in', () {
    final error = DioException(
      requestOptions: RequestOptions(),
      response: response<void>(null, 401),
    );
    expect(
      FavouritesRepository.errorMessage(error),
      'Please sign in again to manage favourites.',
    );
  });

  test('other errors show a general message', () {
    expect(
      FavouritesRepository.errorMessage(Exception()),
      'Unable to update favourites. Please try again.',
    );
  });

  test('api exception shows its own message', () {
  expect(
    FavouritesRepository.errorMessage(const FavoritesApiException('Bad')),
    'Bad',
  );
});
}