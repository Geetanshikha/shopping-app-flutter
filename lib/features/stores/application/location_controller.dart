import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../domain/store.dart';
import 'dart:async';

const defaultJaipurLocation = LatLng(26.9124, 75.7873);

sealed class LocationState {
  const LocationState({this.mapCenter = defaultJaipurLocation});

  final LatLng mapCenter;
}

final class LocationLoading extends LocationState {
  const LocationLoading({super.mapCenter});
}

final class LocationGranted extends LocationState {
  const LocationGranted(this.location) : super(mapCenter: location);

  final LatLng location;
}

final class LocationPermissionDenied extends LocationState {
  const LocationPermissionDenied({super.mapCenter});
}

final class LocationPermissionDeniedForever extends LocationState {
  const LocationPermissionDeniedForever({super.mapCenter});
}

final class LocationServiceDisabled extends LocationState {
  const LocationServiceDisabled({super.mapCenter});
}

final class LocationError extends LocationState {
  const LocationError(this.message, {super.mapCenter});

  final String message;
}

final locationControllerProvider =
    AsyncNotifierProvider<LocationController, LocationState>(
  LocationController.new,
);

class LocationController extends AsyncNotifier<LocationState> {
  @override
  Future<LocationState> build() => _readLocation();

  Future<void> retry() async {
    state = const AsyncData(LocationLoading());
    state = AsyncData(await _readLocation());
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<LocationState> _readLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationServiceDisabled();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      switch (permission) {
        case LocationPermission.denied:
          return const LocationPermissionDenied();
        case LocationPermission.deniedForever:
          return const LocationPermissionDeniedForever();
        case LocationPermission.always:
        case LocationPermission.whileInUse:
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20),
            ),
          );
          return LocationGranted(
            LatLng(position.latitude, position.longitude),
          );
        case LocationPermission.unableToDetermine:
          return const LocationError(
            'Unable to determine location permission.',
          );
      }
    } on LocationServiceDisabledException {
      return const LocationServiceDisabled();
    } on PermissionDeniedException {
      return const LocationPermissionDenied();
    } on TimeoutException {
      return const LocationError(
        'Could not get your location. Move near a window and retry.',
      );
    } on Exception catch (error) {
      return LocationError(error.toString());
    }
  }
}



