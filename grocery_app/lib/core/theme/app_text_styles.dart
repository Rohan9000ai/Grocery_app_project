import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

// Two fonts: a serif for big headlines, a clean sans for everything else.
class AppTextStyles {
  AppTextStyles._();

  // Big serif headlines, e.g. "Fresh starts here."
  static TextStyle get headlineLarge => GoogleFonts.dmSerifDisplay(
        fontSize: 32,
        height: 1.2,
        color: AppColors.textDark,
      );

  static TextStyle get headlineMedium => GoogleFonts.dmSerifDisplay(
        fontSize: 24,
        height: 1.2,
        color: AppColors.textDark,
      );

  // Normal text styles (sans)
  static TextStyle get title => GoogleFonts.dmSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      );

  static TextStyle get body => GoogleFonts.dmSans(
        fontSize: 14,
        color: AppColors.textDark,
      );

  static TextStyle get bodyMuted => GoogleFonts.dmSans(
        fontSize: 13,
        color: AppColors.textMuted,
      );

  static TextStyle get button => GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      );

  static TextStyle get price => GoogleFonts.dmSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.accent,
      );
}