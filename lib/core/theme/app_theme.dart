import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color.fromARGB(255, 161, 79, 177),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 101, 94, 183),
      brightness: Brightness.dark,
    ),
  );
}
