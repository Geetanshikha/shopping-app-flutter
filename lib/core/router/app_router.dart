import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/products/presentation/screen/home_screen.dart';
import '../../features/products/presentation/screen/product_details_screen.dart';
import '../../features/favourites/presentation/screen/favourites_screen.dart';
import '../../features/cart/presentation/screen/cart_screen.dart';
import '../../features/checkout/presentation/screen/checkout_screen.dart';
import '../../features/auth/presentation/screen/login_screen.dart';
import '../../features/auth/presentation/screen/signup_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) {
        final productId = int.tryParse(state.pathParameters['id'] ?? '');
        if (productId == null) {
          return const Scaffold(
            body: Center(child: Text('Product not found')),
          );
        }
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
