import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../application/location_controller.dart';
import '../domain/store.dart';

final realStoresProvider = FutureProvider<List<Store>>((ref) async {
  final state = ref.watch(locationControllerProvider).value;
  if (state is! LocationGranted) return sampleStores;
  final user = state.location;

  try {
    final response = await Dio().get<Map<String, dynamic>>(
      'https://overpass-api.de/api/interpreter',
      queryParameters: {
        'data': '[out:json][timeout:25];'
            'nwr["shop"]["name"]'
            '(around:5000,${user.latitude},${user.longitude});'
            'out center 100;',
      },
      options: Options(headers: {'User-Agent': 'com.kart.shopping'}),
    );

    final stores = <Store>[];
    for (final e in response.data?['elements'] as List? ?? []) {
      final tags = e['tags'];
      final lat = e['lat'] ?? e['center']?['lat'];
      final lon = e['lon'] ?? e['center']?['lon'];
      if (tags?['name'] == null || lat == null || lon == null) continue;

      stores.add(
        Store(
          id: '${e['id']}',
          name: tags['name'],
          address: tags['addr:street'] ?? 'Address not available',
          phone: tags['phone'] ?? 'Phone not available',
          hours: tags['opening_hours'] ?? 'Hours not available',
          location: LatLng((lat as num).toDouble(), (lon as num).toDouble()),
        ),
      );
    }
    return stores.isEmpty ? sampleStores : stores;
  } catch (_) {
    return sampleStores; // fallback if the service fails
  }
});
