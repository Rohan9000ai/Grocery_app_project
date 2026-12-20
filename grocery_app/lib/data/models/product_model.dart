import 'package:cloud_firestore/cloud_firestore.dart';

// A product document: products/{productId}
// The size options are NOT inside it. They are in the "variants" sub-collection.
class ProductModel {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String sku;
  final List<String> images; // image urls
  final List<String> tags;

  // isActive = visible to customers. A draft is simply isActive: false.
  final bool isActive;

  // Copies of variant data, filled in when the admin saves the product.
  // They let lists and cards show "From Rs 450" without reading variants.
  final double minPrice;
  final int totalStock;

  // Updated by a Cloud Function when reviews change.
  final double ratingAvg;
  final int ratingCount;

  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.createdAt,
    this.description = '',
    this.sku = '',
    this.images = const [],
    this.tags = const [],
    this.isActive = true,
    this.minPrice = 0,
    this.totalStock = 0,
    this.ratingAvg = 0,
    this.ratingCount = 0,
  });

  // First image is the cover picture.
  String get coverImage => images.isNotEmpty ? images.first : '';

  bool get isLowStock => totalStock > 0 && totalStock <= 10;

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      categoryId: map['categoryId'] ?? '',
      sku: map['sku'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      isActive: map['isActive'] ?? true,
      minPrice: (map['minPrice'] as num?)?.toDouble() ?? 0,
      totalStock: (map['totalStock'] as num?)?.toInt() ?? 0,
      ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // nameLower is saved automatically, for the search feature.
  // ratingAvg and ratingCount are not written here (Cloud Function owns them).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nameLower': name.toLowerCase(),
      'description': description,
      'categoryId': categoryId,
      'sku': sku,
      'images': images,
      'tags': tags,
      'isActive': isActive,
      'minPrice': minPrice,
      'totalStock': totalStock,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}