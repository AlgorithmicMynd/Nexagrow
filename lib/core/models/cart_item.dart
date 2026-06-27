import 'product.dart';

class CartItem {
  final String id;
  final String userId;
  final String productId;
  final String productTable;
  final int quantity;
  final PricingOption? selectedPricing;
  Product? product;

  CartItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.productTable,
    required this.quantity,
    this.selectedPricing,
    this.product,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    PricingOption? pricing;
    if (json['selected_pricing'] != null) {
      pricing = PricingOption.fromJson(
          Map<String, dynamic>.from(json['selected_pricing']));
    }
    return CartItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      productId: json['product_id'] as String,
      productTable: json['product_table'] as String,
      quantity: (json['quantity'] as num).toInt(),
      selectedPricing: pricing,
    );
  }

  double get unitPrice => selectedPricing?.price ?? product?.startingPrice ?? 0;
  double get itemTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity, PricingOption? selectedPricing}) =>
      CartItem(
        id: id,
        userId: userId,
        productId: productId,
        productTable: productTable,
        quantity: quantity ?? this.quantity,
        selectedPricing: selectedPricing ?? this.selectedPricing,
        product: product,
      );
}
