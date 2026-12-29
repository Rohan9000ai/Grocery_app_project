// Settings that depend on your own accounts.
// Fill in the two Cloudinary values from your Cloudinary dashboard.
// These are not passwords, but anyone who has them can upload images to
// your account. That is acceptable for a project, not for a big app.
class AppConfig {
  AppConfig._();

  // Dashboard -> top left: "Cloud name"
  static const String cloudinaryCloudName = 'YOUR_CLOUD_NAME';

  // Settings -> Upload -> Upload presets (Signing mode must be "Unsigned")
  static const String cloudinaryUploadPreset = 'YOUR_UPLOAD_PRESET';

  // False until you replace the two placeholders above.
  static bool get isCloudinaryConfigured =>
      cloudinaryCloudName != 'YOUR_CLOUD_NAME' &&
      cloudinaryUploadPreset != 'YOUR_UPLOAD_PRESET';
}