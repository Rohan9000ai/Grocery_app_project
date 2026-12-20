// One line in the cart. We save the name, size and image too,
// so the cart screen needs no extra reads.
class CartItemModel {
  final String productId;
  final String variantId;
  final String name;
  final String variantLabel; // "500g"
  final String imageUrl;
  final int qty;
  final double priceAtAdd; // price when the item was added

  const CartItemModel({
    required this.productId,
    required this.variantId,
    required this.name,
    required this.variantLabel,
    required this.qty,
    required this.priceAtAdd,
    this.imageUrl = '',
  });

  double get lineTotal => priceAtAdd * qty;

  // Same item with a new quantity (used by the + and - buttons).
  CartItemModel copyWith({int? qty}) {
    return CartItemModel(
      productId: productId,
      variantId: variantId,
      name: name,
      variantLabel: variantLabel,
      imageUrl: imageUrl,
      qty: qty ?? this.qty,
      priceAtAdd: priceAtAdd,
    );
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: map['productId'] ?? '',
      variantId: map['variantId'] ?? '',
      name: map['name'] ?? '',
      variantLabel: map['variantLabel'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      qty: (map['qty'] as num?)?.toInt() ?? 1,
      priceAtAdd: (map['priceAtAdd'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'variantId': variantId,
      'name': name,
      'variantLabel': variantLabel,
      'imageUrl': imageUrl,
      'qty': qty,
      'priceAtAdd': priceAtAdd,
    };
  }
}