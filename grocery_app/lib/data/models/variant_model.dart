// A size option of a product: products/{productId}/variants/{variantId}
// Example: label "500g", price 450, stock 85.
// Prices live here, not on the product.
class VariantModel {
  final String id;
  final String label; // "200g", "500g", "1kg"
  final int weightGrams;
  final double price;
  final int stock;
  final String sku;
  final bool isActive;

  const VariantModel({
    required this.id,
    required this.label,
    required this.weightGrams,
    required this.price,
    required this.stock,
    this.sku = '',
    this.isActive = true,
  });

  // Out-of-stock sizes get a disabled "Add to Cart".
  bool get isInStock => stock > 0;

  // "Low stock" badge in the admin list.
  bool get isLowStock => stock > 0 && stock <= 10;

  factory VariantModel.fromMap(Map<String, dynamic> map) {
    return VariantModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      weightGrams: (map['weightGrams'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      sku: map['sku'] ?? '',
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'weightGrams': weightGrams,
      'price': price,
      'stock': stock,
      'sku': sku,
      'isActive': isActive,
    };
  }
}