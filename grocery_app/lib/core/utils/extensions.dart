import 'package:material_ui/material_ui.dart';

// Small shortcuts that make code shorter and easier to read.

extension StringExtensions on String {
  // "fresh fruits" -> "Fresh fruits"
  String get capitalized {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  // "Dairy & eggs" -> "dairy-eggs" (a url-friendly name)
  String get slug {
    return toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
  }
}

extension ContextExtensions on BuildContext {
  // Instead of MediaQuery.of(context).size.width
  double get screenWidth => MediaQuery.of(this).size.width;

  // Instead of Theme.of(context).textTheme
  TextTheme get textTheme => Theme.of(this).textTheme;
}

extension ListExtensions<T> on List<T> {
  // Returns a new list with one item moved to a new place.
  // newIndex is read the way ReorderableListView reports it: when dragging
  // downward it counts the item that is being moved, so we subtract one.
  List<T> moved(int oldIndex, int newIndex) {
    final list = [...this];
    final item = list.removeAt(oldIndex);
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    list.insert(target, item);
    return list;
  }
}