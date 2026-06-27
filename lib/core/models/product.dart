class PricingOption {
  final int quantity;
  final String unit;
  final double price;
  final String? sizeLabel;

  const PricingOption(
      {required this.quantity,
      required this.unit,
      required this.price,
      this.sizeLabel});

  factory PricingOption.fromJson(Map<String, dynamic> json) => PricingOption(
        quantity: (json['quantity'] as num).toInt(),
        unit: json['unit'] as String,
        price: (json['price'] as num).toDouble(),
        sizeLabel: json['sizeLabel'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'quantity': quantity,
        'unit': unit,
        'price': price,
        if (sizeLabel != null) 'sizeLabel': sizeLabel
      };

  String get displayLabel {
    if (sizeLabel != null && sizeLabel!.isNotEmpty) return sizeLabel!;
    return '$quantity $unit';
  }
}

class Product {
  final String id;
  final String name;
  final String? description;
  final String? image;
  final String type;
  final double gstPercentage;
  final List<PricingOption> pricing;
  final double? price;
  final String productTable;

  const Product({
    required this.id,
    required this.name,
    this.description,
    this.image,
    required this.type,
    this.gstPercentage = 18,
    required this.pricing,
    this.price,
    this.productTable = 'products',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final pricingRaw = json['pricing'];
    List<PricingOption> pricingList = [];
    if (pricingRaw is List) {
      pricingList = pricingRaw
          .map((e) => PricingOption.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      type: json['type'] as String? ?? 'latest',
      gstPercentage: (json['gst_percentage'] as num?)?.toDouble() ?? 18,
      pricing: pricingList,
      price: (json['price'] as num?)?.toDouble(),
      productTable: json['productTable'] as String? ?? 'products',
    );
  }

  double get startingPrice => pricing.isNotEmpty
      ? pricing.map((p) => p.price).reduce((a, b) => a < b ? a : b)
      : price ?? 0;
}
