import 'package:material_ui/material_ui.dart';
import '../../domain/product.dart';
import '../../../../shared/widgets/shimmer_asset_image.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          onTap();
        },
        child: Card(
          color: const Color(0xFF1E1E1E),
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rating and Product Name
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(70, 31, 157, 85),
                        border: Border.all(
                          color: const Color.fromARGB(150, 86, 190, 130),
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.star,
                            size: 11,
                            color: Color(0xFFFFC107),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ShimmerAssetImage(
                    assetPath: product.image,
                    height: 130,
                    width: double.infinity,
                  ),
                ),

                const SizedBox(height: 6),

                //Product Description
                Text(
                  product.description,
                  maxLines: 2,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),

                // Product Price and Arrow
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      avatar: const Icon(
                        Icons.sell_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      label: Text(
                        '₹${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: const Color.fromARGB(45, 128, 101, 232),
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      labelPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      side: const BorderSide(color: Color(0xFF8065E8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    // const Icon(
                    //   Icons.arrow_forward_ios,
                    //   size: 14,
                    //   color: Color(0xFF8B80F9),
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
