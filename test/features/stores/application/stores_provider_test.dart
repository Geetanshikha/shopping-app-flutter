import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/features/stores/application/location_controller.dart';
import 'package:flutter_application_1/features/stores/application/stores_providers.dart';
import 'package:flutter_application_1/features/stores/data/stores_repository.dart';
import 'package:flutter_application_1/features/stores/domain/store.dart';

class MockStoresRepository extends Mock implements StoresRepository {}

class FakeLocationController extends LocationController {
  FakeLocationController(this.value);
  final LocationState value;

  @override
  Future<LocationState> build() async => value;
}

const user = LatLng(26.9, 75.8);

const apiStore = Store(
  id: 'api',
  name: 'API Store',
  address: 'Jaipur',
  phone: '-',
  hours: '-',
  location: user,
);

void main() {
  late MockStoresRepository repository;

  setUpAll(() => registerFallbackValue(const LatLng(0, 0)));
  setUp(() => repository = MockStoresRepository());

  Future<List<Store>> load(LocationState location) async {
    final container = ProviderContainer(
      overrides: [
        storesRepositoryProvider.overrideWithValue(repository),
        locationControllerProvider
            .overrideWith(() => FakeLocationController(location)),
      ],
    );
    addTearDown(container.dispose);

    await container.read(locationControllerProvider.future);
    return container.read(realStoresProvider.future);
  }

  test('without location returns sample stores', () async {
    expect(await load(const LocationPermissionDenied()), sampleStores);
    verifyZeroInteractions(repository);
  });

  test('with location returns nearby stores', () async {
    when(() => repository.fetchNearby(any()))
        .thenAnswer((_) async => [apiStore]);
    expect(await load(const LocationGranted(user)), [apiStore]);
  });

  test('empty result falls back to sample stores', () async {
    when(() => repository.fetchNearby(any())).thenAnswer((_) async => []);
    expect(await load(const LocationGranted(user)), sampleStores);
  });

  test('error falls back to sample stores', () async {
    when(() => repository.fetchNearby(any()))
        .thenAnswer((_) async => throw Exception('boom'));
    expect(await load(const LocationGranted(user)), sampleStores);
  });
}