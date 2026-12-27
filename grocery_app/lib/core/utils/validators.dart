// Checks what the user typed in forms.
// Each function returns null when the value is fine,
// or an error message to show under the field.
class Validators {
  Validators._();

  static String? notEmpty(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your name.';
    if (text.length < 2) return 'Name is too short.';
    if (text.length > 50) return 'Name is too long.';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email.';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(text)) return 'Please enter a valid email address.';
    return null;
  }

  // Used when creating an account: 8+ characters, with a letter and a number.
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password.';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
    final hasNumber = RegExp(r'[0-9]').hasMatch(text);
    if (text.length < 8 || !hasLetter || !hasNumber) {
      return 'Use at least 8 characters, with letters and numbers.';
    }
    return null;
  }
}