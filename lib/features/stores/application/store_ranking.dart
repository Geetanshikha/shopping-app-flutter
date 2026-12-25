import 'package:latlong2/latlong.dart';

import '../domain/store.dart';

class StoreDistance {
  const StoreDistance(this.store, this.kilometers);

  final Store store;
  final double kilometers;
}

List<StoreDistance> rankStores(LatLng origin, List<Store> stores) {
  const distance = Distance();
  return stores
      .map(
        (s) => StoreDistance(
          s,
          distance.as(LengthUnit.Meter, origin, s.location) / 1000,
        ),
      )
      .toList()
    ..sort((a, b) => a.kilometers.compareTo(b.kilometers));
}
