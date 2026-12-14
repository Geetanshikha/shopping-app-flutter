import 'package:flutter_application_1/core/router/app_router.dart';
import 'package:flutter_application_1/core/router/auth_redirect.dart';
import 'package:flutter_application_1/core/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('auth redirects preserve the original location and logout is guarded',
      () {
    final loginLocation = redirectForAuth(
      isLoggedIn: false,
      uri: Uri.parse(AppRoutes.profileOrders),
    );

    expect(loginLocation, isNotNull);
    final loginUri = Uri.parse(loginLocation!);
    expect(loginUri.path, AppRoutes.login);
    expect(loginUri.queryParameters['from'], AppRoutes.profileOrders);

    expect(
      redirectForAuth(
        isLoggedIn: true,
        uri: loginUri,
      ),
      AppRoutes.profileOrders,
    );

    final logoutLocation = redirectForAuth(
      isLoggedIn: false,
      uri: Uri.parse(AppRoutes.profileOrders),
    );
    expect(Uri.parse(logoutLocation!).path, AppRoutes.login);
    expect(
      Uri.parse(logoutLocation).queryParameters['from'],
      AppRoutes.profileOrders,
    );

    final favouritesLocation = redirectForAuth(
      isLoggedIn: false,
      uri: Uri.parse(AppRoutes.favouritesProductFor(42)),
    );
    expect(
      Uri.parse(favouritesLocation!).queryParameters['from'],
      AppRoutes.favouritesProductFor(42),
    );

    expect(safeReturnLocation('https://example.com/login'), isNull);
  });
}
