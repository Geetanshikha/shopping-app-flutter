import 'routes.dart';

bool isProtectedLocation(Uri uri) {
  final path = uri.path;
  return path == AppRoutes.profile ||
      path.startsWith('${AppRoutes.profile}/') ||
      path == AppRoutes.cartCheckout ||
      path == AppRoutes.favourites ||
      path.startsWith('${AppRoutes.favourites}/');
}

String loginLocationFor(Uri destination) {
  return Uri(
    path: AppRoutes.login,
    queryParameters: {'from': destination.toString()},
  ).toString();
}

String? safeReturnLocation(String? value) {
  if (value == null || value.isEmpty) return null;

  final destination = Uri.tryParse(value);
  if (destination == null ||
      destination.hasScheme ||
      destination.host.isNotEmpty) {
    return null;
  }

  // Never allow a stale/crafted return target to loop through auth screens.
  if (destination.path == AppRoutes.login ||
      destination.path == AppRoutes.signup ||
      destination.path.isEmpty) {
    return null;
  }
  return destination.toString();
}
