import 'package:cloud_firestore/cloud_firestore.dart';

// A hero carousel slide: banners/{bannerId}
// The home screen shows one slide for every live banner.
class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String linkType; // "none", "category" or "product"
  final String linkId; // id of that category or product
  final int displayOrder;
  final bool isActive;
  final DateTime? startAt; // optional schedule
  final DateTime? endAt;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.linkType = 'none',
    this.linkId = '',
    this.displayOrder = 0,
    this.isActive = true,
    this.startAt,
    this.endAt,
  });

  // True when the banner is switched on AND inside its schedule.
  bool get isLive {
    final now = DateTime.now();
    if (!isActive) return false;
    if (startAt != null && now.isBefore(startAt!)) return false;
    if (endAt != null && now.isAfter(endAt!)) return false;
    return true;
  }

  factory BannerModel.fromMap(Map<String, dynamic> map) {
    return BannerModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      linkType: map['linkType'] ?? 'none',
      linkId: map['linkId'] ?? '',
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] ?? true,
      startAt: (map['startAt'] as Timestamp?)?.toDate(),
      endAt: (map['endAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'linkType': linkType,
      'linkId': linkId,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'startAt': startAt == null ? null : Timestamp.fromDate(startAt!),
      'endAt': endAt == null ? null : Timestamp.fromDate(endAt!),
    };
  }
}