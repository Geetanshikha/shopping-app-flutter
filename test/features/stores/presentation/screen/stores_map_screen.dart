import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/stores/application/location_controller.dart';
import 'package:flutter_application_1/features/stores/application/stores_providers.dart';
import 'package:flutter_application_1/features/stores/domain/store.dart';
import 'package:flutter_application_1/features/stores/presentation/screen/stores_map_screen.dart';

const user = LatLng(26.9, 75.8);

const testStore = Store(
  id: 't1',
  name: 'Test Store',
  address: 'Test Road',
  phone: '12345',
  hours: '9 to 5',
  location: LatLng(26.91, 75.8),
);

class FakeLocationController extends LocationController {
  FakeLocationController(this.value);
  final LocationState value;
  int retries = 0;
  int appSettings = 0;
  int locationSettings = 0;

  @override
  Future<LocationState> build() async => value;

  @override
  Future<void> retry() async => retries++;

  @override
  Future<bool> openAppSettings() async {
    appSettings++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettings++;
    return true;
  }
}

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<FakeLocationController> pumpMap(
    WidgetTester tester,
    LocationState location,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = FakeLocationController(location);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationControllerProvider.overrideWith(() => controller),
          realStoresProvider.overrideWith((ref) async => [testStore]),
        ],
        child: const MaterialApp(home: StoresMapScreen()),
      ),
    );
    await settle(tester);
    return controller;
  }

  testWidgets('shows the nearest store and distance', (tester) async {
    await pumpMap(tester, const LocationGranted(user));
    expect(find.text('Nearest store: Test Store'), findsOneWidget);
    expect(find.text('1.1 km'), findsOneWidget);
  });

  testWidgets('tap opens details and close hides them', (tester) async {
    await pumpMap(tester, const LocationGranted(user));

    await tester.tap(find.byIcon(Icons.location_on));
    await settle(tester);
    expect(find.text('Test Road'), findsOneWidget);
    expect(find.text('12345'), findsOneWidget);

    await tester.tap(find.byTooltip('Close details'));
    await settle(tester);
    expect(find.text('Test Road'), findsNothing);
  });

  testWidgets('permission denied shows retry', (tester) async {
    final controller =
        await pumpMap(tester, const LocationPermissionDenied());
    expect(find.textContaining('permission is denied'), findsOneWidget);
    expect(find.textContaining('Nearest store'), findsNothing);

    await tester.tap(find.text('Retry'));
    expect(controller.retries, 1);
  });

  testWidgets('denied forever opens app settings', (tester) async {
    final controller =
        await pumpMap(tester, const LocationPermissionDeniedForever());
    await tester.tap(find.text('Settings'));
    expect(controller.appSettings, 1);
  });

  testWidgets('disabled service opens location settings', (tester) async {
    final controller =
        await pumpMap(tester, const LocationServiceDisabled());
    await tester.tap(find.text('Location settings'));
    expect(controller.locationSettings, 1);
  });

  testWidgets('shows the location error', (tester) async {
    await pumpMap(tester, const LocationError('GPS failed'));
    expect(find.text('Unable to read location: GPS failed'), findsOneWidget);
  });
}