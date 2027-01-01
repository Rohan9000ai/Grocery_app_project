import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_text_styles.dart';

// The soft pink text field. The colors and borders come from the theme,
// so this widget only needs the label, the controller and the rules.
class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText; // true for passwords
  final Widget? suffixIcon;
  final void Function(String)? onSubmitted;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.suffixIcon,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onFieldSubmitted: onSubmitted,
      style: AppTextStyles.body,
      decoration: InputDecoration(labelText: label, suffixIcon: suffixIcon),
    );
  }
}