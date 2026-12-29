import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/stores/domain/store.dart';

void main() {
  test('sample stores have unique ids', () {
    final ids = sampleStores.map((store) => store.id).toSet();
    expect(ids.length, sampleStores.length);
  });

  test('sample stores have the required details', () {
    for (final store in sampleStores) {
      expect(store.name, isNotEmpty);
      expect(store.address, isNotEmpty);
      expect(store.hours, isNotEmpty);
    }
  });
}