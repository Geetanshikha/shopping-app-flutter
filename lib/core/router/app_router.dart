import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/screen/login_screen.dart';
import '../../features/auth/presentation/screen/signup_screen.dart';
import '../../features/cart/application/cart_providers.dart';
import '../../features/cart/presentation/screen/cart_screen.dart';
import '../../features/checkout/presentation/screen/checkout_screen.dart';
import '../../features/favourites/presentation/screen/favourites_screen.dart';
import '../../features/stores/presentation/screen/stores_map_screen.dart';
import '../../features/products/presentation/screen/home_screen.dart';
import '../../features/products/presentation/screen/product_details_screen.dart';
import '../../features/products/presentation/screen/section_products_screen.dart';
import '../../features/products/application/product_providers.dart';
import '../../features/profile/presentation/screen/profile_screen.dart';
import '../../features/orders/presentation/screen/orders_screen.dart';
import 'auth_redirect.dart';
import 'routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _listNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'list');
final _favouritesNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'favourites');
final _storesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'stores');
final _cartNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'cart');
final _profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

String? redirectForAuth({required bool isLoggedIn, required Uri uri}) {
  if (!isLoggedIn && isProtectedLocation(uri)) {
    return loginLocationFor(uri);
  }

  if (isLoggedIn &&
      (uri.path == AppRoutes.login || uri.path == AppRoutes.signup)) {
    return safeReturnLocation(uri.queryParameters['from']) ?? AppRoutes.home;
  }

  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final authRefresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, __) {
    authRefresh.value++;
  });
  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    refreshListenable: authRefresh,
    redirect: (context, state) => redirectForAuth(
      isLoggedIn: ref.read(authProvider).isAuthenticated,
      uri: state.uri,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNavBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'section',
                    builder: (context, state) => SectionProductsScreen(
                      title: state.uri.queryParameters['title'] ?? 'Products',
                      category: state.uri.queryParameters['category'] ?? 'All',
                      subcategory:
                          state.uri.queryParameters['subCategory'] ?? 'All',
                    ),
                  ),
                  GoRoute(
                    path: 'product/:id',
                    builder: (context, state) => _productDetails(state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _listNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.homeList,
                builder: (context, state) => const HomeScreen(
                  initialViewMode: ProductViewMode.list,
                ),
                routes: [
                  GoRoute(
                    path: 'product/:id',
                    builder: (context, state) => _productDetails(state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _favouritesNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.favourites,
                builder: (context, state) => const FavouritesScreen(),
                routes: [
                  GoRoute(
                    path: 'product/:id',
                    builder: (context, state) => _productDetails(state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _storesNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.stores,
                builder: (context, state) => const StoresMapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _cartNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.cart,
                builder: (context, state) => const CartScreen(),
                routes: [
                  GoRoute(
                    path: 'checkout',
                    builder: (context, state) => const CheckoutScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'orders',
                    builder: (context, state) => const OrdersScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) =>
                        const _SettingsPlaceholderScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

Widget _productDetails(GoRouterState state) {
  final productId = int.tryParse(state.pathParameters['id'] ?? '');
  if (productId == null) {
    return const Scaffold(
      body: Center(child: Text('Product not found')),
    );
  }
  return ProductDetailsScreen(productId: productId);
}

class ScaffoldWithNavBar extends ConsumerWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItemCount = ref.watch(cartItemCountProvider);
    final branchNavigatorKeys = [
      _homeNavigatorKey,
      _listNavigatorKey,
      _favouritesNavigatorKey,
      _storesNavigatorKey,
      _cartNavigatorKey,
      _profileNavigatorKey,
    ];
    final currentBranchNavigator =
        branchNavigatorKeys[navigationShell.currentIndex].currentState;
    final isCurrentBranchAtRoot = !(currentBranchNavigator?.canPop() ?? false);
    final shouldReturnToHome =
        navigationShell.currentIndex != 0 && isCurrentBranchAtRoot;

    return Scaffold(
      body: PopScope<Object?>(
        canPop: !shouldReturnToHome,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && shouldReturnToHome) {
            navigationShell.goBranch(0);
          }
        },
        child: navigationShell,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationBar(
          backgroundColor: const Color(0xFF1A1A1A),
          indicatorColor: const Color(0xFF8065E8),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home, color: Colors.white),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.view_list_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.view_list, color: Colors.white),
              label: 'List',
            ),
            const NavigationDestination(
              icon: Icon(Icons.favorite_border, color: Colors.white70),
              selectedIcon: Icon(Icons.favorite, color: Colors.white),
              label: 'Favourites',
            ),
            const NavigationDestination(
              icon: Icon(Icons.store_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.store, color: Colors.white),
              label: 'Stores',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: cartItemCount > 0,
                label: Text('$cartItemCount'),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white70,
                ),
              ),
              selectedIcon: Badge(
                isLabelVisible: cartItemCount > 0,
                label: Text('$cartItemCount'),
                child: const Icon(Icons.shopping_cart, color: Colors.white),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline, color: Colors.white70),
              selectedIcon: Icon(Icons.person, color: Colors.white),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsPlaceholderScreen extends StatelessWidget {
  const _SettingsPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(child: Text('Settings will appear here.')),
    );
  }
}
