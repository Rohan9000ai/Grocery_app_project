import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/dev_tools_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// PLACEHOLDER. The real bottom-navigation shell is built later.
class CustomerShellPage extends ConsumerWidget {
  const CustomerShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Customer shell')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            children: [
              Text(
                'Welcome, ${user?.name ?? ''}',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: AppDimensions.paddingSmall),
              Text('Role: ${user?.role ?? ''}', style: AppTextStyles.bodyMuted),
              const SizedBox(height: AppDimensions.paddingLarge),
              AppButton(
                label: 'Log out',
                onPressed: () => ref.read(authRepositoryProvider).logout(),
              ),
              const SizedBox(height: AppDimensions.paddingLarge),
              const DevToolsCard(),
            ],
          ),
        ),
      ),
    );
  }
}