import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/network/api_config.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/features/checkout/data/checkout_repository.dart';

class MockDio extends Mock implements Dio {}

class MockDioClient extends Mock implements DioClient {}

const generalError = 'Unable to place the order. Please try again.';

DioException dioError(dynamic data) => DioException(
      requestOptions: RequestOptions(),
      response: Response<dynamic>(
        requestOptions: RequestOptions(),
        data: data,
      ),
    );

void main() {
  late MockDio dio;
  late CheckoutRepository repository;

  setUp(() {
    dio = MockDio();
    final client = MockDioClient();
    when(() => client.dio).thenReturn(dio);
    repository = CheckoutRepository(client: client);
  });

  Future<dynamic> place() => repository.placeOrder(
        shippingAddress: 'Jaipur',
        paymentMethod: 'cod',
      );

  test('placeOrder sends the data and returns the response', () async {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data'))).thenAnswer(
      (_) async => Response<dynamic>(
        requestOptions: RequestOptions(),
        data: {'order_id': 7},
      ),
    );

    expect(await place(), {'order_id': 7});
    verify(() => dio.post<dynamic>(
          ApiConfig.checkoutEndpoint,
          data: {'shipping_address': 'Jaipur', 'payment_method': 'cod'},
        ),).called(1);
  });

  test('placeOrder passes on the error', () async {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => throw dioError(null));
    await expectLater(place(), throwsA(isA<DioException>()));
  });

  test('errorMessage uses the server message', () {
    final error = dioError(<String, dynamic>{'message': 'Out of stock'});
    expect(CheckoutRepository.errorMessage(error), 'Out of stock');
  });

  test('errorMessage falls back to a general message', () {
    expect(CheckoutRepository.errorMessage(dioError(null)), generalError);
    expect(CheckoutRepository.errorMessage(Exception()), generalError);
  });

  test('successMessage uses the server message', () {
    expect(
      CheckoutRepository.successMessage(<String, dynamic>{'message': 'Done'}),
      'Done',
    );
  });

  test('successMessage shows the order number', () {
    for (final key in ['order_id', 'id']) {
      expect(
        CheckoutRepository.successMessage(<String, dynamic>{key: 7}),
        'Order placed successfully. Order #7',
      );
    }
  });

  test('successMessage has a default', () {
    expect(
      CheckoutRepository.successMessage(null),
      'Order placed successfully',
    );
  });
}