import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/cart_item.dart';
import '../core/models/product.dart';
import '../core/services/cart_service.dart';
import '../core/constants/app_config.dart';
import 'auth_provider.dart';

final cartProvider = FutureProvider.autoDispose<List<CartItem>>((ref) async {
  ref.watch(isAuthenticatedProvider);
  return CartService.getCart();
});

class CartNotifier extends StateNotifier<AsyncValue<List<CartItem>>> {
  CartNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => CartService.getCart());
  }

  Future<void> addToCart({
    required String productId,
    required String productTable,
    required int quantity,
    PricingOption? selectedPricing,
  }) async {
    await CartService.addToCart(
      productId: productId,
      productTable: productTable,
      quantity: quantity,
      selectedPricing: selectedPricing?.toJson(),
    );
    await _load();
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    await CartService.updateQuantity(cartItemId, quantity);
    await _load();
  }

  Future<void> removeFromCart(String cartItemId) async {
    await CartService.removeFromCart(cartItemId);
    await _load();
  }

  Future<void> clearCart() async {
    await CartService.clearCart();
    await _load();
  }

  void refresh() => _load();
}

final cartNotifierProvider =
    StateNotifierProvider.autoDispose<CartNotifier, AsyncValue<List<CartItem>>>(
        (ref) => CartNotifier());

final cartTotalsProvider = Provider.autoDispose<Map<String, double>>((ref) {
  final cartState = ref.watch(cartNotifierProvider);
  return cartState.when(
    data: (items) {
      final subtotal = items.fold(0.0, (sum, item) => sum + item.itemTotal);
      final shippingCost = subtotal >= AppConfig.freeShippingThreshold
          ? 0.0
          : AppConfig.shippingCost;
      final tax = items.fold(0.0, (sum, item) {
        final gst = (item.product?.gstPercentage ?? 18) / 100;
        return sum + (item.itemTotal * gst);
      });
      return {
        'subtotal': subtotal,
        'shippingCost': shippingCost,
        'tax': tax,
        'totalAmount': subtotal + shippingCost + tax
      };
    },
    loading: () =>
        {'subtotal': 0, 'shippingCost': 0, 'tax': 0, 'totalAmount': 0},
    error: (_, __) =>
        {'subtotal': 0, 'shippingCost': 0, 'tax': 0, 'totalAmount': 0},
  );
});

final cartItemCountProvider = Provider.autoDispose<int>((ref) {
  final cartState = ref.watch(cartNotifierProvider);
  return cartState.when(
      data: (items) => items.fold(0, (sum, item) => sum + item.quantity),
      loading: () => 0,
      error: (_, __) => 0);
});
