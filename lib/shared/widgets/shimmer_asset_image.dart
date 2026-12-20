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
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didUpdateWidget(ShimmerAssetImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _loaded = false;
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showShimmer() {
    if (_loaded || _controller.isAnimating) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loaded || _controller.isAnimating) return;
      _controller.repeat();
    });
  }

  void _hideShimmer() {
    if (_loaded) return;
    _loaded = true;
    if (!_controller.isAnimating) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.stop();
    });
  }

  Widget _image(double logicalWidth, double logicalHeight) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = _cachePixels(logicalWidth, devicePixelRatio);
    final cacheHeight = _cachePixels(logicalHeight, devicePixelRatio);

    return Image.asset(
      AppAssets.productImage(widget.assetPath),
      fit: widget.fit,
      gaplessPlayback: true,
      filterQuality: FilterQuality.low,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          _hideShimmer();
          return child;
        }
        _showShimmer();
        return _ShimmerPlaceholder(controller: _controller);
      },
      errorBuilder: (context, error, stackTrace) {
        _hideShimmer();
        return Container(
          color: const Color(0xFF2A2A2A),
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: widget.width.isFinite
          ? _image(widget.width, widget.height)
          : LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : widget.width;
                return _image(width, widget.height);
              },
            ),
    );
  }
}

int? _cachePixels(double logical, double devicePixelRatio) {
  if (!logical.isFinite || logical <= 0 || devicePixelRatio <= 0) return null;
  final pixels = (logical * devicePixelRatio).round();
  return pixels > 0 ? pixels : null;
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
