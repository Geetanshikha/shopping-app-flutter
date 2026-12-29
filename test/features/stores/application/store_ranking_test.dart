import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_application_1/features/stores/application/store_ranking.dart';
import 'package:flutter_application_1/features/stores/domain/store.dart';

Store store(String id, double latitude) => Store(
      id: id,
      name: id,
      address: 'Jaipur',
      phone: '-',
      hours: '-',
      location: LatLng(latitude, 75.8),
    );

void main() {
  const origin = LatLng(26.9, 75.8);

  test('nearest store comes first', () {
    final result = rankStores(origin, [store('far', 27.0), store('near', 26.91)]);
    expect(result.map((r) => r.store.id), ['near', 'far']);
  });

  test('distance is in kilometres', () {
    final result = rankStores(origin, [store('a', 26.91)]);
    expect(result.single.kilometers, closeTo(1.1, 0.1));
  });

  test('empty list stays empty', () {
    expect(rankStores(origin, []), isEmpty);
  });
}