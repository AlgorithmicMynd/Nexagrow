import '../models/cart_item.dart';
import 'api_service.dart';

class CartService {
  static Future<List<CartItem>> getCart() async {
    final data = await ApiService.getList('/api/cart');
    return data.map((e) => CartItem.fromJson(e)).toList();
  }

  static Future<void> addToCart({
    required String productId,
    required String productTable,
    required int quantity,
    Map<String, dynamic>? selectedPricing,
  }) async {
    await ApiService.post('/api/cart', body: {
      'productId': productId,
      'productTable': productTable,
      'quantity': quantity,
      if (selectedPricing != null) 'selectedPricing': selectedPricing,
    });
  }

  static Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(cartItemId);
      return;
    }
    await ApiService.put('/api/cart',
        body: {'id': cartItemId, 'quantity': quantity});
  }

  static Future<void> removeFromCart(String cartItemId) async {
    await ApiService.delete('/api/cart', body: {'id': cartItemId});
  }

  static Future<void> clearCart() async {
    await ApiService.post('/api/cart/clear', body: {});
  }
}
