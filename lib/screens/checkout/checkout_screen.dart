import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/order_service.dart';
import '../../core/services/razorpay_service.dart';
import '../../providers/cart_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _address1Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  String _paymentMethod = 'cash_on_delivery';
  bool _isPlacingOrder = false;
  String? _statusMessage;

  // Stored during Razorpay flow so the success callback can access them
  Map<String, dynamic>? _pendingOrderData;
  final _razorpay = RazorpayService();

  @override
  void initState() {
    super.initState();
    _razorpay.initialize(
      onSuccess: _handleRazorpaySuccess,
      onFailure: _handleRazorpayFailure,
      onExternalWallet: (_) {},
    );
  }

  @override
  void dispose() {
    _razorpay.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _address1Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _shippingAddress => {
        'fullName': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'addressLine1': _address1Ctrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'state': _stateCtrl.text.trim(),
        'pincode': _pincodeCtrl.text.trim(),
      };

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isPlacingOrder = true;
      _statusMessage = null;
    });

    try {
      final cartItems = ref.read(cartNotifierProvider).value ?? [];
      if (cartItems.isEmpty) {
        _showError('Your cart is empty.');
        return;
      }
      final totals = ref.read(cartTotalsProvider);

      if (_paymentMethod == 'razorpay') {
        // Step 1: Create a Razorpay order on the server to get a real order ID
        setState(() => _statusMessage = 'Creating payment order…');
        final rzpOrder =
            await OrderService.createRazorpayOrder(totals['totalAmount']!);
        final razorpayOrderId = rzpOrder['orderId'] as String;

        // Step 2: Save order data so the success callback can use it
        final userEmail = await AuthService.getCurrentUserEmail();
        _pendingOrderData = {
          'userEmail': userEmail,
          'shippingAddress': _shippingAddress,
          'cartItems': cartItems
              .map((item) => {
                    'productId': item.productId,
                    'productTable': item.productTable,
                    'quantity': item.quantity,
                    'selectedPricing': item.selectedPricing?.toJson(),
                  })
              .toList(),
          'totals': totals,
        };

        // Step 3: Open Razorpay SDK with the real server order ID
        setState(() => _statusMessage = 'Opening payment…');
        _razorpay.openCheckout(
          orderId: razorpayOrderId,
          amountInPaise: (totals['totalAmount']! * 100).toInt(),
          userEmail: userEmail ?? '',
          userName: _nameCtrl.text.trim(),
          userPhone: _phoneCtrl.text.trim(),
          description: 'NexaGrow Order Payment',
        );
        // Razorpay SDK takes over — success/failure handled in callbacks
      } else {
        // Cash on Delivery
        setState(() => _statusMessage = 'Placing order…');
        final result = await OrderService.createOrder(
          shippingAddress: _shippingAddress,
          paymentMethod: 'cash_on_delivery',
          cartItems: cartItems
              .map((item) => {
                    'productId': item.productId,
                    'productTable': item.productTable,
                    'quantity': item.quantity,
                    'selectedPricing': item.selectedPricing?.toJson(),
                  })
              .toList(),
          totals: totals,
        );
        if (!mounted) return;
        await ref.read(cartNotifierProvider.notifier).clearCart();
        final orderId = result['order']?['orderId'] ?? 'your order';
        context.go('/orders');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Order $orderId placed! 🎉'),
              backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      _showError(e.toString().replaceFirst('ApiException(\\d+): ', ''));
    } finally {
      if (mounted)
        setState(() {
          _isPlacingOrder = false;
          _statusMessage = null;
        });
    }
  }

  void _handleRazorpaySuccess(dynamic response) async {
    setState(() {
      _isPlacingOrder = true;
      _statusMessage = 'Verifying payment…';
    });
    try {
      final result = await OrderService.verifyAndCreateRazorpayOrder(
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
        orderData: _pendingOrderData ?? {},
      );
      if (!mounted) return;
      await ref.read(cartNotifierProvider.notifier).clearCart();
      _pendingOrderData = null;
      context.go('/orders');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Payment successful! Order ${result['orderId'] ?? ''} confirmed 🎉'),
            backgroundColor: AppColors.success),
      );
    } catch (e) {
      _showError(
          'Payment verified but order creation failed. Contact support.');
    } finally {
      if (mounted)
        setState(() {
          _isPlacingOrder = false;
          _statusMessage = null;
        });
    }
  }

  void _handleRazorpayFailure(dynamic response) {
    _showError(
        'Payment failed: ${response.message ?? 'Unknown error'}. Please try again.');
    setState(() {
      _isPlacingOrder = false;
      _statusMessage = null;
    });
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totals = ref.watch(cartTotalsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Checkout')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(AppStrings.shippingAddress),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: (v) =>
                          (v?.trim().isEmpty ?? true) ? 'Required' : null),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: Icon(Icons.phone_outlined)),
                      validator: (v) => (v?.trim().length ?? 0) < 10
                          ? 'Enter a valid 10-digit number'
                          : null),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _address1Ctrl,
                      decoration: const InputDecoration(
                          labelText: 'Address',
                          prefixIcon: Icon(Icons.location_on_outlined)),
                      validator: (v) =>
                          (v?.trim().isEmpty ?? true) ? 'Required' : null),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: TextFormField(
                            controller: _cityCtrl,
                            decoration:
                                const InputDecoration(labelText: 'City'),
                            validator: (v) => (v?.trim().isEmpty ?? true)
                                ? 'Required'
                                : null)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: TextFormField(
                            controller: _pincodeCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            decoration: const InputDecoration(
                                labelText: 'Pincode', counterText: ''),
                            validator: (v) => (v?.trim().length ?? 0) < 6
                                ? 'Invalid'
                                : null)),
                  ]),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _stateCtrl,
                      decoration: const InputDecoration(
                          labelText: 'State',
                          prefixIcon: Icon(Icons.map_outlined)),
                      validator: (v) =>
                          (v?.trim().isEmpty ?? true) ? 'Required' : null),
                  const SizedBox(height: 28),
                  _SectionTitle(AppStrings.paymentMethod),
                  const SizedBox(height: 12),
                  _PaymentOption(
                      value: 'cash_on_delivery',
                      label: AppStrings.cashOnDelivery,
                      icon: Icons.money_outlined,
                      selected: _paymentMethod == 'cash_on_delivery',
                      onTap: () =>
                          setState(() => _paymentMethod = 'cash_on_delivery')),
                  _PaymentOption(
                      value: 'razorpay',
                      label: AppStrings.payWithRazorpay,
                      icon: Icons.payment_outlined,
                      selected: _paymentMethod == 'razorpay',
                      onTap: () => setState(() => _paymentMethod = 'razorpay')),
                  const SizedBox(height: 28),
                  _SectionTitle(AppStrings.orderSummary),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _SummaryRow('Subtotal',
                              '₹${totals['subtotal']!.toStringAsFixed(0)}'),
                          _SummaryRow(
                              'Shipping',
                              totals['shippingCost'] == 0
                                  ? 'FREE'
                                  : '₹${totals['shippingCost']!.toStringAsFixed(0)}',
                              valueColor: totals['shippingCost'] == 0
                                  ? AppColors.success
                                  : null),
                          _SummaryRow('Tax (GST)',
                              '₹${totals['tax']!.toStringAsFixed(0)}'),
                          const Divider(height: 20),
                          _SummaryRow('Total',
                              '₹${totals['totalAmount']!.toStringAsFixed(0)}',
                              bold: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Sticky Place Order button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: ElevatedButton(
                onPressed: _isPlacingOrder ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: _isPlacingOrder
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white)),
                            const SizedBox(width: 12),
                            Text(_statusMessage ?? 'Processing…',
                                style: const TextStyle(color: Colors.white)),
                          ])
                    : Text(_paymentMethod == 'razorpay'
                        ? 'Pay ₹${totals['totalAmount']!.toStringAsFixed(0)}'
                        : AppStrings.placeOrder),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary));
}

class _PaymentOption extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _PaymentOption(
      {required this.value,
      required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.leaf50 : Colors.white,
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.leaf200,
              width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon,
              color: selected ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      color:
                          selected ? AppColors.primary : AppColors.textPrimary,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal))),
          if (selected)
            const Icon(Icons.check_circle, color: AppColors.primary),
        ]),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  final Color? valueColor;
  const _SummaryRow(this.label, this.value,
      {this.bold = false, this.valueColor});
  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : const TextStyle(color: AppColors.textSecondary, fontSize: 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: style),
        Text(value,
            style: style.copyWith(
                color: valueColor ?? (bold ? AppColors.primary : null))),
      ]),
    );
  }
}
