import 'package:material_ui/material_ui.dart';

/// Square image at the top that fades into the dark base colour.
class TopImageBackground extends StatelessWidget {
  const TopImageBackground({super.key, required this.child});

  static const _image = 'assets/images/home_background/image.png';
  static const _base = Color(0xFF121212);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: _base),
        Align(
          alignment: Alignment.topCenter,
          child: AspectRatio(
            aspectRatio: 1,
            child: Image.asset(
              _image,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        // Slightly dark at the top so the title stays readable.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66121212), _base],
              stops: [0.1, 0.45],
            ),
          ),
        ),
        child,
      ],
    );
  }
}