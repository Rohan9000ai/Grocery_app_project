import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

// Turns raw values into text the user sees.
class Formatters {
  Formatters._();

  // 1250 -> "Rs 1,250"
  static String price(num amount) {
    final number = NumberFormat('#,##0.##').format(amount);
    return '${AppConstants.currencySymbol} $number';
  }

  // 500 -> "500g",  1000 -> "1kg",  1500 -> "1.5kg"
  static String weight(int grams) {
    if (grams < 1000) return '${grams}g';
    final kg = grams / 1000;
    return '${kg.toString().replaceAll('.0', '')}kg';
  }

  // Example: "10 Dec 2026, 10:42 AM"
  static String dateTime(DateTime date) {
    return DateFormat('d MMM yyyy, h:mm a').format(date);
  }

  // Example: "10 Dec 2026"
  static String date(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }
}