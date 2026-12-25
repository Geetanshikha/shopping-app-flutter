import 'package:material_ui/material_ui.dart';

/// Shared look of the login and signup screens.
abstract final class AuthStyle {
 static const background = 'assets/images/home_background/image.png';
  static const base = Color(0xFF121212);
  static const accent = Color(0xFF8B80F9);
  static const text = TextStyle(color: Colors.white);
  static const mutedText = TextStyle(color: Colors.white70);

  static final ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF4338CA),
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  static InputDecoration field(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color),
        );

    return InputDecoration(
      labelText: label,
      labelStyle: mutedText,
      prefixIcon: Icon(icon, color: Colors.white70),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.black45,
      enabledBorder: border(Colors.white24),
      focusedBorder: border(const Color.fromARGB(188, 24, 24, 24)),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent),
    );
  }
}

/// Square image at the top that fades into the dark base colour.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AuthStyle.base),
        Align(
          alignment: Alignment.topCenter,
          child: AspectRatio(
            aspectRatio: 1,
            child: Image.asset(
              AuthStyle.background,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00121212), AuthStyle.base],
              stops: [0.2, 0.45],
            ),
          ),
        ),
        child,
      ],
    );
  }
}