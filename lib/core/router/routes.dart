abstract final class AppRoutes {
  static const home = '/home';
  static const homeList = '/home/list';
  static const homeProduct = '/home/product/:id';
  static const homeSection = '/home/section';
  static const favourites = '/favourites';
  static const stores = '/stores';
  static const favouritesProduct = '/favourites/product/:id';
  static const cart = '/cart';
  static const cartCheckout = '/cart/checkout';
  static const profile = '/profile';
  static const profileOrders = '/profile/orders';
  static const profileSettings = '/profile/settings';
  static const login = '/login';
  static const signup = '/signup';

  static String homeProductFor(int id) => '/home/product/$id';

  static String homeSectionFor({
    required String title,
    required String category,
    required String subcategory,
  }) =>
      '$homeSection?title=${Uri.encodeComponent(title)}&category=${Uri.encodeComponent(category)}&subCategory=${Uri.encodeComponent(subcategory)}';

  static String homeListProductFor(int id) => '/home/list/product/$id';

  static String favouritesProductFor(int id) => '/favourites/product/$id';
}
