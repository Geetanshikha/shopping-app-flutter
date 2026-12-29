import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../domain/store.dart';

abstract interface class StoresRepository {
  Future<List<Store>> fetchNearby(LatLng user);
}

class OverpassStoresRepository implements StoresRepository {
  OverpassStoresRepository(this._dio);

  final Dio _dio;

  static const _servers = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.private.coffee/api/interpreter',
  ];

  @override
  Future<List<Store>> fetchNearby(LatLng user) async {
    final query = '[out:json][timeout:25];'
        'nwr["shop"]["name"]'
        '(around:5000,${user.latitude},${user.longitude});'
        'out center 100;';

    Object lastError = Exception('No Overpass server available');

    for (final url in _servers) {
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          url,
          queryParameters: {'data': query},
          options: Options(
            headers: {'User-Agent': 'com.kart.shopping'},
            receiveTimeout: const Duration(seconds: 30),
          ),
        );
        final elements = response.data?['elements'] as List? ?? const [];
        return elements.map(_toStore).whereType<Store>().toList();
      } on DioException catch (error) {
        lastError = error; // try the next server
      }
    }
    throw lastError;
  }
  // Future<List<Store>> fetchNearby(LatLng user) async {
  //   final response = await _dio.get<Map<String, dynamic>>(
  //     'https://overpass-api.de/api/interpreter',
  //     queryParameters: {
  //       'data': '[out:json][timeout:25];'
  //           'nwr["shop"]["name"]'
  //           '(around:5000,${user.latitude},${user.longitude});'
  //           'out center 100;',
  //     },
  //     options: Options(headers: {'User-Agent': 'com.kart.shopping'}),
  //   );

  //   final elements = response.data?['elements'] as List? ?? const [];
  //   return elements.map(_toStore).whereType<Store>().toList();
  // }

  Store? _toStore(dynamic e) {
    final tags = e['tags'];
    final lat = e['lat'] ?? e['center']?['lat'];
    final lon = e['lon'] ?? e['center']?['lon'];
    if (tags?['name'] == null || lat == null || lon == null) return null;

    final address = [
      tags['addr:housenumber'],
      tags['addr:street'],
      tags['addr:suburb'],
      tags['addr:city'],
    ].whereType<String>().join(', ');

    return Store(
      id: '${e['id']}',
      name: tags['name'],
      address: address.isNotEmpty
          ? address
          : tags['addr:full'] ?? 'Address not available',
      phone: tags['phone'] ?? tags['contact:phone'] ?? 'Phone not available',
      hours: tags['opening_hours'] ?? 'Hours not available',
      location: LatLng((lat as num).toDouble(), (lon as num).toDouble()),
    );
  }
}
