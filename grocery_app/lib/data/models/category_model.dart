// A category document: categories/{categoryId}
class CategoryModel {
  final String id;
  final String name;
  final String slug; // url-friendly name, e.g. "fresh-fruits"
  final String description;
  final String mainImageUrl; // the tile picture set by the admin
  final int displayOrder; // smaller number = shown first
  final bool isActive; // "Visible in storefront"
  final int productCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.mainImageUrl,
    this.slug = '',
    this.description = '',
    this.displayOrder = 0,
    this.isActive = true,
    this.productCount = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      slug: map['slug'] ?? '',
      description: map['description'] ?? '',
      mainImageUrl: map['mainImageUrl'] ?? '',
      displayOrder: (map['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] ?? true,
      productCount: (map['productCount'] as num?)?.toInt() ?? 0,
    );
  }

  // productCount is not written here. The server keeps it up to date,
  // so editing a category can never overwrite it with an old number.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'mainImageUrl': mainImageUrl,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }
}