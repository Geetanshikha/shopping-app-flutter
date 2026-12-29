import 'package:material_ui/material_ui.dart';

import '../../core/utils/app_assets.dart';

class ShimmerAssetImage extends StatelessWidget {
  const ShimmerAssetImage({
    super.key,
    required this.assetPath,
    required this.height,
    required this.width,
    this.fit = BoxFit.contain,
  });

  final String assetPath;
  final double height;
  final double width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Image.asset(
        AppAssets.productImage(assetPath),
        fit: fit,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        cacheHeight: (height * MediaQuery.devicePixelRatioOf(context)).round(),
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return const ColoredBox(color: Color(0xFF252525));
        },
        errorBuilder: (context, error, stackTrace) => const ColoredBox(
          color: Color(0xFF2A2A2A),
          child: Center(
            child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
