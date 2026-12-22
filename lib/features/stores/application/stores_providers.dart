import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores_repository.dart';
import '../domain/store.dart';
import 'location_controller.dart';

final storesRepositoryProvider = Provider<StoresRepository>(
  (ref) => OverpassStoresRepository(Dio()),
);

final realStoresProvider = FutureProvider<List<Store>>((ref) async {
  final state = ref.watch(locationControllerProvider).value;
  if (state is! LocationGranted) return sampleStores;

  try {
    final stores = await ref
        .read(storesRepositoryProvider)
        .fetchNearby(state.location);
    debugPrint('Overpass returned ${stores.length} stores');
    return stores.isEmpty ? sampleStores : stores;
  } catch (error) {
    debugPrint('Overpass failed: $error');
    return sampleStores;
  }
});