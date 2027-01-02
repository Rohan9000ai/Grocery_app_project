// All screen paths in one place.
class RouteNames {
  RouteNames._();

  // Before login
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  // After login (one area per role)
  static const String customerHome = '/customer';
  static const String adminHome = '/admin';

  // Admin: categories
  static const String adminCategoryNew = '/admin/categories/new';
  static const String adminCategoryEdit = '/admin/categories/:id';
  static String adminCategoryEditPath(String id) => '/admin/categories/$id';
    // Admin: items (products)
  static const String adminItemNew = '/admin/items/new';
}