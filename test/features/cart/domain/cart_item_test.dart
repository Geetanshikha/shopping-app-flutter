import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/features/cart/domain/cart_item.dart';

void main() {
  test('reads a nested product and calculates line total', () {
    final item = CartItem.fromJson({
      'quantity': 2,
      'product': <String, dynamic>{'id': 1, 'name': 'Lamp', 'price': '100'},
    });
    expect(item.product.id, 1);
    expect(item.product.name, 'Lamp');
    expect(item.lineTotal, 200);
  });

  test('reads a flat item with default values', () {
    final item = CartItem.fromJson({'product_id': 7});
    expect(item.product.id, 7);
    expect(item.product.name, 'Product');
    expect(item.product.price, 0);
    expect(item.quantity, 1);
  });

  test('copyWith changes only the quantity', () {
    final item = CartItem.fromJson({'product_id': 7});
    final copy = item.copyWith(quantity: 3);
    expect(copy.quantity, 3);
    expect(copy.product, item.product);
  });
}