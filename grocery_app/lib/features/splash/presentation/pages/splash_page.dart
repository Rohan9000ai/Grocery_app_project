import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

// The first screen. It only shows the logo.
// The router decides when to leave it (see RouteGuards).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.eco_outlined, size: 64, color: AppColors.accent),
            const SizedBox(height: AppDimensions.padding),
            Text(AppConstants.appName, style: AppTextStyles.headlineLarge),
            const SizedBox(height: AppDimensions.paddingSmall),
            Text(AppConstants.tagline, style: AppTextStyles.bodyMuted),
            const SizedBox(height: 32),
            const SizedBox(
              height: 28,
              width: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}