import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_application_1/core/network/api_config.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/features/cart/data/cart_repository.dart';

class MockDio extends Mock implements Dio {}

class MockDioClient extends Mock implements DioClient {}

Response<T> response<T>([T? data, int status = 200]) => Response<T>(
      requestOptions: RequestOptions(),
      data: data,
      statusCode: status,
    );

void main() {
  late MockDio dio;
  late CartRepository repository;

  setUp(() {
    dio = MockDio();
    final client = MockDioClient();
    when(() => client.dio).thenReturn(dio);
    repository = CartRepository(client: client);
  });

  void respondWith(Map<String, dynamic>? data) {
    when(() => dio.get<Map<String, dynamic>>(any()))
        .thenAnswer((_) async => response<Map<String, dynamic>>(data));
  }

  test('addProduct posts id and quantity', () async {
    when(() => dio.post<void>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => response<void>());
    await repository.addProduct(productId: 5, quantity: 2);
    verify(() => dio.post<void>(
          ApiConfig.cartEndpoint,
          data: {'product_id': 5, 'quantity': 2},
        ),).called(1);
  });

  test('setQuantity patches the item', () async {
    when(() => dio.patch<void>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => response<void>());
    await repository.setQuantity(productId: 5, quantity: 3);
    verify(() => dio.patch<void>(
          '${ApiConfig.cartEndpoint}/5',
          data: {'quantity': 3},
        ),).called(1);
  });

  test('removeProduct deletes the item', () async {
    when(() => dio.delete<void>(any()))
        .thenAnswer((_) async => response<void>());
    await repository.removeProduct(5);
    verify(() => dio.delete<void>('${ApiConfig.cartEndpoint}/5')).called(1);
  });

  test('getCart parses the response', () async {
    respondWith({
      'items': [
        <String, dynamic>{'product_id': 1, 'quantity': 2},
      ],
      'item_count': 2,
      'subtotal': '200',
    });
    final cart = await repository.getCart();
    expect(cart.items.single.quantity, 2);
    expect(cart.itemCount, 2);
    expect(cart.subtotal, 200);
  });

  test('getCart handles missing fields', () async {
    respondWith({});
    final cart = await repository.getCart();
    expect(cart.items, isEmpty);
    expect(cart.itemCount, 0);
    expect(cart.subtotal, 0);
  });

  test('getCart throws on null data', () async {
    respondWith(null);
    await expectLater(
      repository.getCart(),
      throwsA(isA<CartApiException>()),
    );
  });

  test('error messages', () {
    final unauthorised = DioException(
      requestOptions: RequestOptions(),
      response: response<void>(null, 401),
    );
    expect(CartRepository.errorMessage(unauthorised),
        'Please sign in again to manage your cart.',);
    expect(CartRepository.errorMessage(const CartApiException('Bad')), 'Bad');
    expect(CartRepository.errorMessage(Exception()),
        'Unable to update your cart. Please try again.',);
  });
}