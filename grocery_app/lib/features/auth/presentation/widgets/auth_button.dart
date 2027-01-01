import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/app_button.dart';

// The main pink button of the auth pages ("Log in  →").
class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      trailingIcon: Icons.arrow_forward,
    );
  }
}