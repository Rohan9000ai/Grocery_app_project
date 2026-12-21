import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/order_status.dart';
import 'address_model.dart';
import 'order_item_model.dart';
import 'status_history_model.dart';

// An order document: orders/{orderId}
class OrderModel {
  final String id; // Firestore document id
  final String orderId; // readable id, e.g. ORD-20261210-0001
  final String userId;
  final String userName;
  final String phone;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double grandTotal;
  final AddressModel address;
  final OrderStatus status;
  final List<StatusHistoryModel> statusHistory;
  final String paymentMethod; // "cod" (cash on delivery)
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.phone,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.grandTotal,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
    this.status = OrderStatus.placed,
    this.statusHistory = const [],
    this.paymentMethod = 'cod',
  });

  // Total number of pieces in the order ("3 items").
  int get totalItems => items.fold<int>(0, (total, item) => total + item.qty);

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final itemList = (map['items'] as List? ?? []);
    final historyList = (map['statusHistory'] as List? ?? []);

    return OrderModel(
      id: map['id'] ?? '',
      orderId: map['orderId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      phone: map['phone'] ?? '',
      items: itemList
          .map((i) => OrderItemModel.fromMap(Map<String, dynamic>.from(i)))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0,
      address: AddressModel.fromMap(
        Map<String, dynamic>.from(map['address'] ?? {}),
      ),
      status: OrderStatus.fromValue(map['status']),
      statusHistory: historyList
          .map((h) => StatusHistoryModel.fromMap(Map<String, dynamic>.from(h)))
          .toList(),
      paymentMethod: map['paymentMethod'] ?? 'cod',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'userName': userName,
      'phone': phone,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'grandTotal': grandTotal,
      'address': address.toMap(),
      'status': status.value,
      'statusHistory': statusHistory.map((h) => h.toMap()).toList(),
      'paymentMethod': paymentMethod,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}