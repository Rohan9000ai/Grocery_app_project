import 'package:material_ui/material_ui.dart';

// Small shortcuts that make code shorter and easier to read.

extension StringExtensions on String {
  // "fresh fruits" -> "Fresh fruits"
  String get capitalized {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}

extension ContextExtensions on BuildContext {
  // Instead of MediaQuery.of(context).size.width
  double get screenWidth => MediaQuery.of(this).size.width;

  // Instead of Theme.of(context).textTheme
  TextTheme get textTheme => Theme.of(this).textTheme;
}