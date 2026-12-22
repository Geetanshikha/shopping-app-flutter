import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../domain/store.dart';

class StoresRepository {
  StoresRepository(this._dio);

  final Dio _dio;

  Future<List<Store>> fetchNearby(LatLng user) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://overpass-api.de/api/interpreter',
      queryParameters: {
        'data': '[out:json][timeout:25];'
            'nwr["shop"]["name"]'
            '(around:5000,${user.latitude},${user.longitude});'
            'out center 100;',
      },
      options: Options(headers: {'User-Agent': 'com.kart.shopping'}),
    );

    final elements = response.data?['elements'] as List? ?? const [];
    return elements.map(_toStore).whereType<Store>().toList();
  }

  Store? _toStore(dynamic e) {
    final tags = e['tags'];
    final lat = e['lat'] ?? e['center']?['lat'];
    final lon = e['lon'] ?? e['center']?['lon'];
    if (tags?['name'] == null || lat == null || lon == null) return null;

    return Store(
      id: '${e['id']}',
      name: tags['name'],
      address: tags['addr:street'] ?? 'Address not available',
      phone: tags['phone'] ?? 'Phone not available',
      hours: tags['opening_hours'] ?? 'Hours not available',
      location: LatLng((lat as num).toDouble(), (lon as num).toDouble()),
    );
  }
}