import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

// The soft pink dropdown. T is the type of what is chosen (for example String).
// Colors and borders come from the theme, like AppTextField.
class AppDropdown<T> extends StatelessWidget {
  final String label;
  final T? value; // the starting choice
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      borderRadius: BorderRadius.circular(AppDimensions.radius),
      dropdownColor: AppColors.surface,
      style: AppTextStyles.body,
      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.accent),
      decoration: InputDecoration(labelText: label),
    );
  }
}