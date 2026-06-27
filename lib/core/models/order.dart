class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final String? productImage;
  final int quantity;
  final Map<String, dynamic> selectedPricing;
  final double itemTotal;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
    required this.selectedPricing,
    required this.itemTotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'] as String,
        orderId: json['order_id'] as String,
        productId: json['product_id'] as String,
        productName: json['product_name'] as String,
        productImage: json['product_image'] as String?,
        quantity: (json['quantity'] as num).toInt(),
        selectedPricing:
            Map<String, dynamic>.from(json['selected_pricing'] ?? {}),
        itemTotal: (json['item_total'] as num).toDouble(),
      );
}

class AppOrder {
  final String id;
  final String orderId;
  final String userId;
  final String userEmail;
  final Map<String, dynamic> shippingAddress;
  final String orderStatus;
  final String paymentStatus;
  final String paymentMethod;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double totalAmount;
  final String? notes;
  final String? estimatedDelivery;
  final String? deliveredAt;
  final String? cancelledAt;
  final String createdAt;
  final List<OrderItem> items;

  const AppOrder({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userEmail,
    required this.shippingAddress,
    required this.orderStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingCost,
    required this.tax,
    required this.totalAmount,
    this.notes,
    this.estimatedDelivery,
    this.deliveredAt,
    this.cancelledAt,
    required this.createdAt,
    this.items = const [],
  });

  factory AppOrder.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['order_items'];
    final List<OrderItem> items = itemsRaw is List
        ? itemsRaw
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [];

    return AppOrder(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      userId: json['user_id'] as String,
      userEmail: json['user_email'] as String,
      shippingAddress:
          Map<String, dynamic>.from(json['shipping_address'] ?? {}),
      orderStatus: json['order_status'] as String,
      paymentStatus: json['payment_status'] as String,
      paymentMethod: json['payment_method'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      shippingCost: (json['shipping_cost'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      notes: json['notes'] as String?,
      estimatedDelivery: json['estimated_delivery'] as String?,
      deliveredAt: json['delivered_at'] as String?,
      cancelledAt: json['cancelled_at'] as String?,
      createdAt: json['created_at'] as String,
      items: items,
    );
  }
}
