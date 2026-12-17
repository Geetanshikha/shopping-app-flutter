import 'package:material_ui/material_ui.dart';

import '../../core/utils/app_assets.dart';

class ShimmerAssetImage extends StatefulWidget {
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
  State<ShimmerAssetImage> createState() => _ShimmerAssetImageState();
}

class _ShimmerAssetImageState extends State<ShimmerAssetImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: Image.asset(
        AppAssets.productImage(widget.assetPath),
        fit: widget.fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return child;
          }

          return _ShimmerPlaceholder(controller: _controller);
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('IMAGE ERROR: $error');
          return Container(
            color: const Color(0xFF2A2A2A),
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.grey,
            ),
          );
        },
      ),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  const _ShimmerPlaceholder({required this.controller});

  final Animation<double> controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final shift = -1.5 + (controller.value * 3);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(shift - 0.5, 0),
              end: Alignment(shift + 0.5, 0),
              colors: const [
                Color(0xFF252525),
                Color(0xFF414141),
                Color(0xFF252525),
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: const ColoredBox(color: Color(0xFF252525)),
    );
  }
}
