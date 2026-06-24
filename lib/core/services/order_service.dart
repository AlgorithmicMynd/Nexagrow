import '../models/order.dart';
import 'api_service.dart';

class OrderService {
  static Future<List<AppOrder>> getUserOrders() async {
    final data = await ApiService.getList('/api/orders');
    return data
        .map((e) => AppOrder.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<AppOrder?> getOrderById(String orderId) async {
    final orders = await getUserOrders();
    try {
      return orders.firstWhere((o) => o.orderId == orderId);
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> createOrder({
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
    required List<Map<String, dynamic>> cartItems,
    required Map<String, dynamic> totals,
    String? notes,
  }) async {
    return ApiService.post('/api/orders', body: {
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'cartItems': cartItems,
      'totals': totals,
      if (notes != null) 'notes': notes,
    });
  }

  static Future<void> cancelOrder(String orderId) async {
    await ApiService.patch('/api/orders', body: {'orderId': orderId});
  }

  static Future<Map<String, dynamic>> createRazorpayOrder(
      double amount) async {
    return ApiService.post('/api/razorpay/create-order',
        body: {'amount': amount});
  }

  static Future<Map<String, dynamic>> verifyAndCreateRazorpayOrder({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required Map<String, dynamic> orderData,
  }) async {
    return ApiService.post('/api/razorpay/verify', body: {
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'razorpay_signature': razorpaySignature,
      'orderData': orderData,
    });
  }
}
