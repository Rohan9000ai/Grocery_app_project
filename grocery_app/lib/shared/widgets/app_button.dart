import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

// The pink pill button used everywhere. It can show a spinner while loading.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? trailingIcon; // optional icon after the text, e.g. an arrow

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      // While loading, the button is disabled, so it cannot be tapped twice.
      onPressed: isLoading ? null : onPressed,
      // Keep the pink color even when disabled.
      style: ElevatedButton.styleFrom(
        disabledBackgroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.textDark,
      ),
      child: isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.textDark,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, size: 20),
                ],
              ],
            ),
    );
  }
}