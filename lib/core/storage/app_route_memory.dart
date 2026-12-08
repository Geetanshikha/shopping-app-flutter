import 'package:shared_preferences/shared_preferences.dart';

class AppRouteMemory {
  const AppRouteMemory._();

  static const _lastRouteKey = 'last_authenticated_route';

  static Future<void> save(String route) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_lastRouteKey, route);
  }

  static Future<String?> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_lastRouteKey);
  }

  static Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_lastRouteKey);
  }
}
