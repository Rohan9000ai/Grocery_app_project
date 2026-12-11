// Every Firestore collection name lives here.
// Repositories use these constants, so a name is never typed twice.
class FirestorePaths {
  FirestorePaths._();

  // Top-level collections
  static const String users = 'users';
  static const String categories = 'categories';
  static const String products = 'products';
  static const String banners = 'banners';
  static const String carts = 'carts';
  static const String orders = 'orders';
  static const String settings = 'settings';
  static const String reports = 'reports';

  // Sub-collections
  static const String variants = 'variants'; // products/{id}/variants
  static const String reviews = 'reviews'; // products/{id}/reviews
  static const String favorites = 'favorites'; // users/{uid}/favorites

  // The single settings document: settings/app
  static const String appSettingsDoc = 'app';
}