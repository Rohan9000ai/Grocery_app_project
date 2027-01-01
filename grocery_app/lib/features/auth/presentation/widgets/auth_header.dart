import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

// Top part of the auth pages: logo row, big headline, small subtitle.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showHero; // the big picture box (login page only)

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showHero = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHero) ...[
          // Placeholder for the basket photo from the design.
          // Later: replace the child with Image.asset(...).
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            ),
            child: const Center(
              child: Icon(Icons.eco_outlined, size: 72, color: AppColors.accent),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
        ],
        Row(
          children: [
            const Icon(Icons.eco_outlined, size: 20, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              AppConstants.appName.toLowerCase(),
              style: AppTextStyles.title.copyWith(color: AppColors.accent),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.padding),
        Text(title, style: AppTextStyles.headlineLarge),
        const SizedBox(height: AppDimensions.paddingSmall),
        Text(subtitle, style: AppTextStyles.bodyMuted),
      ],
    );
  }
}