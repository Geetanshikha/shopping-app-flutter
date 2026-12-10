import '../../../core/utils/app_assets.dart';

class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final String description;
  final String image;
  final int stock;
  final bool isFavourite;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.description,
    required this.image,
    this.stock = 0,
    this.isFavourite = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? 'Unnamed product',
      category: json['category'] as String? ?? 'Other',
      price: double.tryParse('${json['price']}') ?? 0,
      rating: double.tryParse('${json['rating']}') ?? 0,
      description: json['description'] as String? ?? '',
      image: AppAssets.productImage(json['image'] as String?),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      isFavourite: json['is_favorite'] as bool? ?? false,
    );
  }
}
