import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/routes/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/error_state_widget.dart';
import '../../../../../shared/widgets/loading_indicator.dart';
import '../providers/admin_categories_provider.dart';
import '../widgets/admin_category_tile.dart';

// The category list inside the admin shell (no Scaffold: the shell has it).
class AdminCategoriesPage extends ConsumerWidget {
  const AdminCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider);

    // .when() handles the three states of data that loads: loading, error, data.
    return categories.when(
      loading: () => const LoadingIndicator(),
      error: (error, _) => ErrorStateWidget(
        message: ErrorMapper.toMessage(error),
        onRetry: () => ref.invalidate(adminCategoriesProvider),
      ),
      data: (list) => ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        children: [
          Text(
            'YOUR STORE / CATEGORIES',
            style: AppTextStyles.bodyMuted.copyWith(
              color: AppColors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text('A fresh look for your storefront.', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Curate your aisles and put your best offers in the spotlight.',
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: AppDimensions.padding),
          AppButton(
            label: 'Add category',
            trailingIcon: Icons.add,
            onPressed: () => context.push(RouteNames.adminCategoryNew),
          ),
          const SizedBox(height: AppDimensions.padding),
          Text('${list.length} categories', style: AppTextStyles.bodyMuted),
          const SizedBox(height: 8),
          if (list.isEmpty)
            const _EmptyState()
          else
            for (final category in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AdminCategoryTile(
                  category: category,
                  onTap: () => context.push(
                    RouteNames.adminCategoryEditPath(category.id),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.dashboard_customize_outlined, size: 48, color: AppColors.fieldBorder),
          const SizedBox(height: 12),
          Text('No categories yet', style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text('Add your first aisle to get started.', style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}