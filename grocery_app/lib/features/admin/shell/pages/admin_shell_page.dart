import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// PLACEHOLDER. The real admin shell (drawer / bottom nav) is built later.
class AdminShellPage extends ConsumerWidget {
  const AdminShellPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin shell')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hello admin, ${user?.name ?? ''}',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: AppDimensions.paddingSmall),
              Text('Role: ${user?.role ?? ''}', style: AppTextStyles.bodyMuted),
              const SizedBox(height: AppDimensions.paddingLarge),
              AppButton(
                label: 'Log out',
                onPressed: () => ref.read(authRepositoryProvider).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}