import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_text_styles.dart';

// Blank placeholder home page, only to prove the theme works.
// We will build the real home screen later.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppConstants.appName, style: AppTextStyles.headlineLarge),
            const SizedBox(height: 8),
            Text(AppConstants.tagline, style: AppTextStyles.bodyMuted),
          ],
        ),
      ),
    );
  }
}