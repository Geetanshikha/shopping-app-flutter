import '../../products/domain/product.dart';
import '../../../core/utils/app_assets.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productId = (json['product_id'] as num).toInt();
    final product = Product(
      id: productId,
      name: json['name'] as String? ?? 'Product',
      category: json['category'] as String? ?? 'Product',
      price: double.tryParse('${json['price']}') ?? 0,
      rating: double.tryParse('${json['rating']}') ?? 0,
      description: json['description'] as String? ?? '',
      image: AppAssets.productImage(json['image'] as String?),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );

    return CartItem(
      product: product,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}
