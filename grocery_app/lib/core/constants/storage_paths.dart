// Folder names inside Firebase Storage.
class StoragePaths {
  StoragePaths._();

  static String bannerImage(String bannerId) => 'banners/$bannerId.jpg';

  static String categoryImage(String categoryId) =>
      'categories/$categoryId.jpg';

  // n = image number (0, 1, 2 ...) because a product can have many images.
  static String productImage(String productId, int n) =>
      'products/$productId/$n.jpg';
}