import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:flutter_application_1/features/stores/application/location_controller.dart';

class MockGeolocator extends Mock
    with MockPlatformInterfaceMixin
    implements GeolocatorPlatform {}

final position = Position(
  latitude: 26.9,
  longitude: 75.8,
  timestamp: DateTime(2026),
  accuracy: 1,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late MockGeolocator geolocator;
  setUpAll(() => registerFallbackValue(const LocationSettings()));

  void serviceEnabled(bool value) {
    when(() => geolocator.isLocationServiceEnabled())
        .thenAnswer((_) async => value);
  }

  void permission(LocationPermission value) {
    when(() => geolocator.checkPermission()).thenAnswer((_) async => value);
  }

  void positionAnswer(Future<Position> Function() answer) {
    when(() => geolocator.getCurrentPosition(
          locationSettings: any(named: 'locationSettings'),
        ),).thenAnswer((_) => answer());
  }

  setUp(() {
    geolocator = MockGeolocator();
    GeolocatorPlatform.instance = geolocator;
    serviceEnabled(true);
    permission(LocationPermission.whileInUse);
    positionAnswer(() async => position);
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  Future<LocationState> read() =>
      makeContainer().read(locationControllerProvider.future);

  test('granted returns the current location', () async {
    final state = await read();
    expect(state, isA<LocationGranted>());
    expect(state.mapCenter, const LatLng(26.9, 75.8));
  });

  test('service disabled', () async {
    serviceEnabled(false);
    final state = await read();
    expect(state, isA<LocationServiceDisabled>());
    expect(state.mapCenter, defaultJaipurLocation);
  });

  test('asks for permission when denied', () async {
    permission(LocationPermission.denied);
    when(() => geolocator.requestPermission())
        .thenAnswer((_) async => LocationPermission.denied);

    expect(await read(), isA<LocationPermissionDenied>());
    verify(() => geolocator.requestPermission()).called(1);
  });

  test('denied forever', () async {
    permission(LocationPermission.deniedForever);
    expect(await read(), isA<LocationPermissionDeniedForever>());
  });

  test('unable to determine gives an error', () async {
    permission(LocationPermission.unableToDetermine);
    expect(await read(), isA<LocationError>());
  });

  test('timeout gives a helpful message', () async {
    positionAnswer(() async => throw TimeoutException('slow'));
    final state = await read();
    expect((state as LocationError).message, contains('retry'));
  });

  test('retry reads the location again', () async {
    serviceEnabled(false);
    final container = makeContainer();
    await container.read(locationControllerProvider.future);

    serviceEnabled(true);
    await container.read(locationControllerProvider.notifier).retry();

    expect(
      container.read(locationControllerProvider).value,
      isA<LocationGranted>(),
    );
  });

  test('opens app and location settings', () async {
    when(() => geolocator.openAppSettings()).thenAnswer((_) async => true);
    when(() => geolocator.openLocationSettings())
        .thenAnswer((_) async => true);
    final container = makeContainer();
    final controller = container.read(locationControllerProvider.notifier);

    expect(await controller.openAppSettings(), isTrue);
    expect(await controller.openLocationSettings(), isTrue);
  });
}