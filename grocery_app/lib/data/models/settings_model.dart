import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';

// The single settings document: settings/app
class SettingsModel {
  final String storeName;
  final String currency;
  final double deliveryFee;
  final double minOrder;
  final bool freeDeliveryEnabled;
  final double freeDeliveryThreshold;
  final bool storeOpen;
  final String supportPhone;
  final bool newOrderNotifications;
  final bool lowStockAlerts;
  final DateTime? updatedAt;

  const SettingsModel({
    this.storeName = AppConstants.appName,
    this.currency = AppConstants.currencyCode,
    this.deliveryFee = AppConstants.defaultDeliveryFee,
    this.minOrder = AppConstants.defaultMinOrder,
    this.freeDeliveryEnabled = false,
    this.freeDeliveryThreshold = 0,
    this.storeOpen = true,
    this.supportPhone = '',
    this.newOrderNotifications = true,
    this.lowStockAlerts = true,
    this.updatedAt,
  });

  // Used until the admin saves real settings.
  factory SettingsModel.defaults() => const SettingsModel();

  // Delivery fee for a given cart total (free above the threshold).
  double deliveryFeeFor(double subtotal) {
    if (freeDeliveryEnabled && subtotal >= freeDeliveryThreshold) return 0;
    return deliveryFee;
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      storeName: map['storeName'] ?? AppConstants.appName,
      currency: map['currency'] ?? AppConstants.currencyCode,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ??
          AppConstants.defaultDeliveryFee,
      minOrder: (map['minOrder'] as num?)?.toDouble() ??
          AppConstants.defaultMinOrder,
      freeDeliveryEnabled: map['freeDeliveryEnabled'] ?? false,
      freeDeliveryThreshold:
          (map['freeDeliveryThreshold'] as num?)?.toDouble() ?? 0,
      storeOpen: map['storeOpen'] ?? true,
      supportPhone: map['supportPhone'] ?? '',
      newOrderNotifications: map['newOrderNotifications'] ?? true,
      lowStockAlerts: map['lowStockAlerts'] ?? true,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'currency': currency,
      'deliveryFee': deliveryFee,
      'minOrder': minOrder,
      'freeDeliveryEnabled': freeDeliveryEnabled,
      'freeDeliveryThreshold': freeDeliveryThreshold,
      'storeOpen': storeOpen,
      'supportPhone': supportPhone,
      'newOrderNotifications': newOrderNotifications,
      'lowStockAlerts': lowStockAlerts,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
  }
}