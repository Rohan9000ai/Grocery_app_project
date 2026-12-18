import 'package:material_ui/material_ui.dart';

// All colors of the Petal Market design in one place.
class AppColors {
  AppColors._(); // stops anyone from creating an object of this class

  // Main brand colors
  static const Color primary = Color(0xFFF5A5A5); // pink buttons
  static const Color accent = Color(0xFFA04858); // rose text, links, prices
  static const Color background = Color(0xFFFAF8F4); // cream screen background
  static const Color surface = Color(0xFFFFFFFF); // white cards

  // Fields and soft backgrounds
  static const Color fieldFill = Color(0xFFFCE4E1); // light pink input fields
  static const Color fieldBorder = Color(0xFFF2C4C4);
  static const Color softCard = Color(0xFFF0EDE8); // beige summary cards

  // Text
  static const Color textDark = Color(0xFF2B2523);
  static const Color textMuted = Color(0xFF8A817C);

  // Status colors (used for order chips)
  static const Color success = Color(0xFF6B8F5E);
  static const Color successSoft = Color(0xFFE6EBDD);
  static const Color error = Color(0xFFC0392B);
  static const Color warning = Color(0xFFE0A030);
}