import 'package:cloud_firestore/cloud_firestore.dart';

import 'address_model.dart';

// A user document: users/{uid}
class UserModel {
  static const String roleCustomer = 'customer';
  static const String roleAdmin = 'admin';

  final String id; // same as the Firebase Auth uid
  final String name;
  final String email;
  final String phone;
  final String role; // "customer" or "admin"
  final List<AddressModel> addresses;
  final String fcmToken; // phone's notification token
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.phone = '',
    this.role = roleCustomer,
    this.addresses = const [],
    this.fcmToken = '',
  });

  bool get isAdmin => role == roleAdmin;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final addressList = (map['addresses'] as List? ?? []);
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? roleCustomer,
      addresses: addressList
          .map((a) => AddressModel.fromMap(Map<String, dynamic>.from(a)))
          .toList(),
      fcmToken: map['fcmToken'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // fcmToken is not written here: MessagingService saves it on its own,
  // so editing a profile can never overwrite it.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'addresses': addresses.map((a) => a.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}