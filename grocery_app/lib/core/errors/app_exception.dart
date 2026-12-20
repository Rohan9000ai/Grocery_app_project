// Our own error. We throw it when WE detect a problem
// (for example: "Image is too big").
class AppException implements Exception {
  final String message; // text safe to show to the user
  final String? code; // optional short code

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}