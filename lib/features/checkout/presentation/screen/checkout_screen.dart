import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../cart/application/cart_providers.dart';
import '../../../auth/presentation/widgets/auth_style.dart';
import '../../../../shared/widgets/top_image_background.dart';
import '../../data/checkout_repository.dart';
import '../../../../core/router/routes.dart';
import '../../application/checkout_providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  //final _checkoutRepository = CheckoutRepository();
  bool _isSubmitting = false;
  String? _checkoutError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  String? _validatePostalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Postal code is required';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit postal code';
    }
    return null;
  }

  
Future<void> _placeOrder() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _isSubmitting = true;
    _checkoutError = null;
  });

  final shippingAddress = [
    _addressController.text.trim(),
    _cityController.text.trim(),
    _stateController.text.trim(),
    _postalCodeController.text.trim(),
  ].join(', ');

  try {
   final response = await ref.read(checkoutRepositoryProvider).placeOrder(
      shippingAddress: shippingAddress,
      paymentMethod: 'cod',
    );

    ref.read(cartProvider.notifier).clearCart();

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.greenAccent,
                size: 65,
              ),
              const SizedBox(height: 16),
              const Text(
                'Order Confirmed!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                CheckoutRepository.successMessage(response),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('OK'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    context.go(AppRoutes.cart);

  } catch (error) {
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _checkoutError = CheckoutRepository.errorMessage(error);
    });
  }
}


  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required FormFieldValidator<String> validator,
    required String autofillHint,
    TextInputType? keyboardType,
    TextInputAction action = TextInputAction.next,
    int maxLines = 1,
    ValueChanged<String>? onSubmitted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: action,
        textCapitalization: TextCapitalization.words,
        autofillHints: [autofillHint],
        maxLines: maxLines,
        cursorColor: AuthStyle.accent,
        style: AuthStyle.text,
        decoration: AuthStyle.field(label, icon),
        validator: validator,
        onFieldSubmitted: onSubmitted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartTotal = ref.watch(cartTotalProvider);

    return TopImageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          scrolledUnderElevation: 0,
          title: const Text('Checkout'),
          leading: IconButton(
            onPressed: context.pop,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: GestureDetector(
          onTap: FocusScope.of(context).unfocus,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Delivery address',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _field(
                      controller: _nameController,
                      label: 'Full name',
                      icon: Icons.person_outline,
                      autofillHint: AutofillHints.name,
                      validator: (value) => _required(value, 'Full name'),
                    ),
                    _field(
                      controller: _phoneController,
                      label: 'Phone number',
                      icon: Icons.phone_outlined,
                      autofillHint: AutofillHints.telephoneNumberNational,
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    _field(
                      controller: _addressController,
                      label: 'Address',
                      icon: Icons.home_outlined,
                      autofillHint: AutofillHints.fullStreetAddress,
                      maxLines: 3,
                      validator: (value) => _required(value, 'Address'),
                    ),
                    _field(
                      controller: _cityController,
                      label: 'City',
                      icon: Icons.location_city_outlined,
                      autofillHint: AutofillHints.addressCity,
                      validator: (value) => _required(value, 'City'),
                    ),
                    _field(
                      controller: _stateController,
                      label: 'State',
                      icon: Icons.map_outlined,
                      autofillHint: AutofillHints.addressState,
                      validator: (value) => _required(value, 'State'),
                    ),
                    _field(
                      controller: _postalCodeController,
                      label: 'Postal code',
                      icon: Icons.local_post_office_outlined,
                      autofillHint: AutofillHints.postalCode,
                      keyboardType: TextInputType.number,
                      action: TextInputAction.done,
                      validator: _validatePostalCode,
                      onSubmitted: (_) => _placeOrder(),
                    ),
                    const SizedBox(height: 14),
                    if (_checkoutError != null) ...[
                      Text(
                        _checkoutError!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Order total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${cartTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: AuthStyle.primaryButton,
                        onPressed: _isSubmitting ? null : _placeOrder,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Place order'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}