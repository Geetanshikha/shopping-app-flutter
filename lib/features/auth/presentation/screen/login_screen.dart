import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/auth_providers.dart';
import '../../../../core/storage/app_route_memory.dart';
import '../../../../shared/widgets/app_notification.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/router/auth_redirect.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isRestoringSession = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreSession();
    });
  }

  Future<void> _restoreSession() async {
    final requestedDestination = safeReturnLocation(
      GoRouterState.of(context).uri.queryParameters['from'],
    );
    try {
      final restored = await ref.read(authProvider.notifier).restoreSession();
      if (!mounted) return;

      if (restored) {
        final lastRoute = await AppRouteMemory.read();
        if (!mounted) return;
        context.go(
          requestedDestination ??
              safeReturnLocation(lastRoute) ??
              AppRoutes.home,
        );
        return;
      }

      setState(() => _isRestoringSession = false);
    } catch (_) {
      if (mounted) {
        setState(() => _isRestoringSession = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Password is required';
    if (value!.length < 6) return 'Use at least 6 characters';
    return null;
  }

  void _handleBack() {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    if (from == null) {
      context.go(AppRoutes.home);
      return;
    }

    final destination = safeReturnLocation(from);
    if (destination == null) {
      context.go(AppRoutes.home);
      return;
    }
    context.go(
      isProtectedLocation(Uri.parse(destination))
          ? AppRoutes.home
          : destination,
    );
  }

  Widget _withBackHandling(Widget child) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: child,
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final destination = safeReturnLocation(
      GoRouterState.of(context).uri.queryParameters['from'],
    );

    final success = await ref.read(authProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (success && mounted) {
      AppNotification.show(context, message: 'Login successful');
      context.go(destination ?? AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (_isRestoringSession) {
      return _withBackHandling(
        const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (!_isRestoringSession && authState.isLoading) {
      return _withBackHandling(
        const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    return _withBackHandling(
      Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 64),
                      const SizedBox(height: 20),
                      const Text(
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign in to continue shopping with Kart.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 36),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: _validatePassword,
                        onFieldSubmitted: (_) => _login(),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text('Forgot password?'),
                        ),
                      ),
                      if (ref.watch(authProvider).errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          ref.watch(authProvider).errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              ref.watch(authProvider).isLoading ? null : _login,
                          child: ref.watch(authProvider).isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Sign in'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text("Don't have an account?"),
                          TextButton(
                            onPressed: () {
                              final from = GoRouterState.of(context)
                                  .uri
                                  .queryParameters['from'];
                              final query = from == null
                                  ? ''
                                  : '?from=${Uri.encodeComponent(from)}';
                              context.go('${AppRoutes.signup}$query');
                            },
                            child: const Text('Create one'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
