// General values used across the app.
class AppConstants {
  AppConstants._();

  // Branding
  static const String appName = 'Petal Market';
  static const String tagline = 'Fresh finds. Everyday joy.';

  // Currency (PKR). The admin can also change it later in settings/app.
  static const String currencyCode = 'PKR';
  static const String currencySymbol = 'Rs';

  // Images
  static const int maxProductImages = 5;
  static const int maxImageSizeKb = 500;

  // Lists: how many items to load per page.
  static const int pageSize = 10;

  // Defaults, used until the admin saves real values in settings.
  static const double defaultDeliveryFee = 150;
  static const double defaultMinOrder = 500;
}