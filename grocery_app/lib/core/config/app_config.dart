// Settings that depend on your own accounts.
// Paste your two Cloudinary values between the quotes below.
// These are not passwords, but anyone who has them can upload images to
// your account. That is acceptable for a project, not for a big app.
class AppConfig {
  AppConfig._();

  // Cloudinary dashboard -> "Cloud name"
  static const String cloudinaryCloudName = 's3okskae';

  // Settings -> Upload -> Upload presets (Signing mode must be "Unsigned")
  static const String cloudinaryUploadPreset = 'petal_unsigned';

  // True when both values are filled in. Do not edit this line.
  static bool get isCloudinaryConfigured =>
      cloudinaryCloudName.isNotEmpty && cloudinaryUploadPreset.isNotEmpty;
}