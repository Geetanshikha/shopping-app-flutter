import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_route_memory.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    appRouter.routerDelegate.addListener(_rememberRoute);
  }

  @override
  void dispose() {
    appRouter.routerDelegate.removeListener(_rememberRoute);
    super.dispose();
  }

  void _rememberRoute() {
    final route = appRouter.routerDelegate.currentConfiguration.uri.toString();
    if (route.startsWith('/login') || route.startsWith('/signup')) return;
    unawaited(AppRouteMemory.save(route));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      title: 'Kart Shopping App',
      theme: AppTheme.darkTheme,
    );
  }
}
