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

  // The opposite of weight(): "500g" -> 500,  "1kg" -> 1000,  "1.5 kg" -> 1500.
  // Text we cannot read (for example "2 pcs") gives 0.
  static int parseWeight(String label) {
    final match = RegExp(
      r'^\s*(\d+(?:\.\d+)?)\s*(kg|g)\s*$',
      caseSensitive: false,
    ).firstMatch(label);
    if (match == null) return 0;

    final number = double.parse(match.group(1)!);
    final isKg = match.group(2)!.toLowerCase() == 'kg';
    return (isKg ? number * 1000 : number).round();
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