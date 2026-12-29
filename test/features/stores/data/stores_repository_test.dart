import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_application_1/features/stores/data/stores_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;
  late OverpassStoresRepository repository;
  const user = LatLng(26.9, 75.8);

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    dio = MockDio();
    repository = OverpassStoresRepository(dio);
  });

  Response<Map<String, dynamic>> response(List<dynamic> elements) => Response(
        requestOptions: RequestOptions(),
        data: {'elements': elements},
      );

  void stubGet(Future<Response<Map<String, dynamic>>> Function(String) answer) {
    when(() => dio.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),).thenAnswer(
      (call) => answer(call.positionalArguments.first as String),
    );
  }

  test('parses a store and its address', () async {
    stubGet((_) async => response([
          {
            'id': 1,
            'lat': 26.91,
            'lon': 75.81,
            'tags': {
              'name': 'Shop',
              'addr:street': 'MI Road',
              'addr:city': 'Jaipur',
            },
          },
        ]),);

    final store = (await repository.fetchNearby(user)).single;
    expect(store.id, '1');
    expect(store.address, 'MI Road, Jaipur');
    expect(store.phone, 'Phone not available');
  });

  test('uses center and skips incomplete items', () async {
    stubGet((_) async => response([
          {
            'id': 2,
            'center': {'lat': 26.9, 'lon': 75.8},
            'tags': {'name': 'Way shop'},
          },
          {'id': 3, 'lat': 26.9, 'lon': 75.8, 'tags': <String, dynamic>{}},
        ]),);

    final stores = await repository.fetchNearby(user);
    expect(stores.single.name, 'Way shop');
  });

  test('tries the second server when the first fails', () async {
    stubGet((url) async {
      if (url.contains('overpass-api.de')) {
        throw DioException(requestOptions: RequestOptions());
      }
      return response([]);
    });

    expect(await repository.fetchNearby(user), isEmpty);
  });

  test('throws when both servers fail', () async {
    stubGet((_) async => throw DioException(requestOptions: RequestOptions()));
    await expectLater(
      repository.fetchNearby(user),
      throwsA(isA<DioException>()),
    );
  });
}