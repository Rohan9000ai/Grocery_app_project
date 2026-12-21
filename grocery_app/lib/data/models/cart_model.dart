import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_item_model.dart';

// The cart document: carts/{uid}. One document per user.
class CartModel {
  final List<CartItemModel> items;
  final DateTime? updatedAt;

  const CartModel({this.items = const [], this.updatedAt});

  // A cart with nothing in it.
  factory CartModel.empty() => const CartModel();

  bool get isEmpty => items.isEmpty;

  // Number of pieces ("3 items" in the cart header).
  int get totalItems => items.fold<int>(0, (total, item) => total + item.qty);

  // Sum of all line totals, before delivery fee.
  double get subtotal => items.fold<double>(0, (total, item) => total + item.lineTotal);

  factory CartModel.fromMap(Map<String, dynamic> map) {
    final list = (map['items'] as List? ?? []);
    return CartModel(
      items: list
          .map((i) => CartItemModel.fromMap(Map<String, dynamic>.from(i)))
          .toList(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'items': items.map((i) => i.toMap()).toList(),
      'updatedAt': Timestamp.fromDate(updatedAt ?? DateTime.now()),
    };
  }
}