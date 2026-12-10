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
    final nestedProduct = json['product'];
    final productJson =
        nestedProduct is Map ? Map<String, dynamic>.from(nestedProduct) : json;
    final productId =
        ((productJson['id'] ?? json['product_id']) as num).toInt();
    final product = Product(
      id: productId,
      name: productJson['name'] as String? ?? 'Product',
      category: productJson['category'] as String? ?? 'Product',
      price: double.tryParse('${productJson['price']}') ?? 0,
      rating: double.tryParse('${productJson['rating']}') ?? 0,
      description: productJson['description'] as String? ?? '',
      image: AppAssets.productImage(
        (productJson['image'] ??
            json['image'] ??
            productJson['image_url'] ??
            json['image_url'] ??
            productJson['product_image'] ??
            json['product_image']) as String?,
      ),
      stock: (productJson['stock'] as num?)?.toInt() ?? 0,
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
