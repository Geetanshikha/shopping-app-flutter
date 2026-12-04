import 'package:go_router/go_router.dart';

import '../../features/products/presentation/screen/home_screen.dart';
import '../../features/products/presentation/screen/product_details_screen.dart';
import '../../features/favourites/presentation/screen/favourites_screen.dart';
import '../../features/cart/presentation/screen/cart_screen.dart';
import '../../features/checkout/presentation/screen/checkout_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) {
        final productId = int .parse(state.pathParameters['id']!);
        return ProductDetailsScreen(productId: productId);
      },
    ),
    GoRoute(
      path: '/favourites',
      builder: (context, state) => const FavouritesScreen(),
    ),
    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
  ],
);
