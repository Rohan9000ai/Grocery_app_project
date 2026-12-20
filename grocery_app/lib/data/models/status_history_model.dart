import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/order_status.dart';

// One step of the order timeline: "Packed at 10:12 AM by admin".
class StatusHistoryModel {
  final OrderStatus status;
  final DateTime at;
  final String by; // uid of who changed it

  const StatusHistoryModel({
    required this.status,
    required this.at,
    required this.by,
  });

  factory StatusHistoryModel.fromMap(Map<String, dynamic> map) {
    return StatusHistoryModel(
      status: OrderStatus.fromValue(map['status']),
      at: (map['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      by: map['by'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status.value,
      'at': Timestamp.fromDate(at),
      'by': by,
    };
  }
}