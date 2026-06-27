import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartNotifierProvider);
    final totals = ref.watch(cartTotalsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(AppStrings.cart), actions: [
        if (cartState.value?.isNotEmpty == true)
          TextButton(
              onPressed: () =>
                  ref.read(cartNotifierProvider.notifier).clearCart(),
              child: const Text('Clear',
                  style: TextStyle(color: AppColors.error))),
      ]),
      body: cartState.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined,
                      size: 80, color: AppColors.leaf300),
                  const SizedBox(height: 16),
                  const Text(AppStrings.cartEmpty,
                      style: TextStyle(
                          fontSize: 18, color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                      onPressed: () => context.go('/shop'),
                      child: const Text(AppStrings.continueShopping)),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 70,
                                height: 70,
                                child: item.product?.image != null
                                    ? CachedNetworkImage(
                                        imageUrl: item.product!.image!,
                                        fit: BoxFit.cover)
                                    : Container(
                                        color: AppColors.leaf100,
                                        child: const Icon(Icons.eco,
                                            color: AppColors.leaf400)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product?.name ?? 'Product',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  if (item.selectedPricing != null)
                                    Text(item.selectedPricing!.displayLabel,
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12)),
                                  Text('₹${item.unitPrice.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                    icon:
                                        const Icon(Icons.remove_circle_outline),
                                    onPressed: () => ref
                                        .read(cartNotifierProvider.notifier)
                                        .updateQuantity(
                                            item.id, item.quantity - 1),
                                    iconSize: 20),
                                Text('${item.quantity}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => ref
                                        .read(cartNotifierProvider.notifier)
                                        .updateQuantity(
                                            item.id, item.quantity + 1),
                                    iconSize: 20),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Order summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4))
                ]),
                child: Column(
                  children: [
                    _SummaryRow('Subtotal',
                        '₹${totals['subtotal']!.toStringAsFixed(0)}'),
                    _SummaryRow(
                        'Shipping',
                        totals['shippingCost'] == 0
                            ? AppStrings.freeShipping
                            : AppStrings.shippingCost),
                    _SummaryRow('Tax', '₹${totals['tax']!.toStringAsFixed(0)}'),
                    const Divider(),
                    _SummaryRow('Total',
                        '₹${totals['totalAmount']!.toStringAsFixed(0)}',
                        bold: true),
                    const SizedBox(height: 12),
                    ElevatedButton(
                        onPressed: () => context.go('/checkout'),
                        child: const Text(AppStrings.proceedToCheckout)),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : const TextStyle(color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: style),
        Text(value,
            style: style.copyWith(color: bold ? AppColors.primary : null))
      ]),
    );
  }
}
