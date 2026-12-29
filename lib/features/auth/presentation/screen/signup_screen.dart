import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/auth_providers.dart';
import '../widgets/auth_style.dart';
import '../../../../shared/widgets/app_notification.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/router/auth_redirect.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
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

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    final destination = safeReturnLocation(
      GoRouterState.of(context).uri.queryParameters['from'],
    );

    final success = await ref.read(authProvider.notifier).signup(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (success && mounted) {
      AppNotification.show(context, message: 'Signup successful');
      final query = destination == null
          ? ''
          : '?from=${Uri.encodeComponent(destination)}';
      context.go('${AppRoutes.login}$query');
    }
  }

  String _loginLocation() {
    final from = safeReturnLocation(
      GoRouterState.of(context).uri.queryParameters['from'],
    );
    return from == null
        ? AppRoutes.login
        : '${AppRoutes.login}?from=${Uri.encodeComponent(from)}';
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    required FormFieldValidator<String> validator,
    TextInputAction action = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      textInputAction: action,
      autofillHints: const [AutofillHints.newPassword],
      cursorColor: AuthStyle.accent,
      style: AuthStyle.text,
      decoration: AuthStyle.field(
        label,
        Icons.lock_outline,
        suffix: IconButton(
          tooltip: obscure ? 'Show password' : 'Hide password',
          onPressed: onToggle,
          color: Colors.white70,
          icon: Icon(
            obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: validator,
      onFieldSubmitted: onSubmitted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return AuthBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          leading: IconButton(
            onPressed: () => context.go(_loginLocation()),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Create your account',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Join Kart and discover products made for you.',
                          style: AuthStyle.mutedText,
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          cursorColor: AuthStyle.accent,
                          style: AuthStyle.text,
                          decoration: AuthStyle.field(
                            'Full name',
                            Icons.person_outline,
                          ),
                          validator: (value) => _required(value, 'Full name'),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          enableSuggestions: false,
                          cursorColor: AuthStyle.accent,
                          style: AuthStyle.text,
                          decoration: AuthStyle.field(
                            'Email address',
                            Icons.email_outlined,
                          ),
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 16),
                        _passwordField(
                          controller: _passwordController,
                          label: 'Password',
                          obscure: _obscurePassword,
                          onToggle: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 16),
                        _passwordField(
                          controller: _confirmPasswordController,
                          label: 'Confirm password',
                          obscure: _obscureConfirmation,
                          onToggle: () => setState(
                            () => _obscureConfirmation = !_obscureConfirmation,
                          ),
                          validator: _validateConfirmation,
                          action: TextInputAction.done,
                          onSubmitted: (_) => _createAccount(),
                        ),
                        if (authState.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            authState.errorMessage!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ],
                        const SizedBox(height: 28),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            style: AuthStyle.primaryButton,
                            onPressed:
                                authState.isLoading ? null : _createAccount,
                            child: authState.isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Create account'),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account?',
                              style: AuthStyle.mutedText,
                            ),
                            TextButton(
                              onPressed: () => context.go(_loginLocation()),
                              child: const Text('Sign in'),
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
      ),
    );
  }
}