// One product line inside an order. It is a snapshot,
// so later price or name changes never change old orders.
class OrderItemModel {
  final String productId;
  final String name;
  final String variantLabel;
  final String imageUrl;
  final int qty;
  final double unitPrice;
  final double lineTotal;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.variantLabel,
    required this.qty,
    required this.unitPrice,
    required this.lineTotal,
    this.imageUrl = '',
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      variantLabel: map['variantLabel'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      qty: (map['qty'] as num?)?.toInt() ?? 1,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      lineTotal: (map['lineTotal'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'variantLabel': variantLabel,
      'imageUrl': imageUrl,
      'qty': qty,
      'unitPrice': unitPrice,
      'lineTotal': lineTotal,
    };
  }
}