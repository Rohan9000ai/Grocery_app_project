import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../data/models/banner_model.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/error_state_widget.dart';
import '../../../../../shared/widgets/loading_indicator.dart';
import '../../../categories/presentation/providers/admin_categories_provider.dart';
import '../providers/admin_banners_provider.dart';
import '../widgets/banner_form_sheet.dart';
import '../widgets/banner_order_reorder.dart';

// The banner list inside the admin shell (no Scaffold: the shell has it).
class AdminBannersPage extends ConsumerWidget {
  const AdminBannersPage({super.key});

  // Opens the add/edit sheet. When it closes with a message, show it.
  Future<void> _openForm(
    BuildContext context, {
    BannerModel? banner,
    required int nextOrder,
  }) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true, // lets the sheet grow tall
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLarge),
        ),
      ),
      builder: (_) => BannerFormSheet(banner: banner, nextOrder: nextOrder),
    );

    if (message != null && context.mounted) {
      SnackbarHelper.showSuccess(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(adminBannersProvider);

    // Category names, so a banner row can say "Opens: Fresh fruits".
    final categories = ref.watch(adminCategoriesProvider).valueOrNull ?? [];
    final categoryNames = {for (final c in categories) c.id: c.name};

    return banners.when(
      loading: () => const LoadingIndicator(),
      error: (error, _) => ErrorStateWidget(
        message: ErrorMapper.toMessage(error),
        onRetry: () => ref.invalidate(adminBannersProvider),
      ),
      data: (list) {
        // A new banner goes last: highest slide number + 1.
        final highest = list.fold<int>(
          0,
          (top, banner) => banner.displayOrder > top ? banner.displayOrder : top,
        );
        final nextOrder = highest + 1;

        final header = _Header(
          count: list.length,
          onAdd: () => _openForm(context, nextOrder: nextOrder),
        );

        if (list.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(AppDimensions.padding),
            children: [header, const _EmptyState()],
          );
        }

        return BannerOrderReorder(
          banners: list,
          header: header,
          categoryNames: categoryNames,
          onEdit: (banner) => _openForm(context, banner: banner, nextOrder: nextOrder),
          onActiveChanged: (banner, isActive) async {
            final error = await ref
                .read(adminBannerActionsProvider.notifier)
                .setActive(banner, isActive);
            if (error != null && context.mounted) {
              SnackbarHelper.showError(context, error);
            }
          },
          onReorder: (oldIndex, newIndex) async {
            final error = await ref
                .read(adminBannerActionsProvider.notifier)
                .reorder(list, oldIndex, newIndex);
            if (error != null && context.mounted) {
              SnackbarHelper.showError(context, error);
            }
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final int count;
  final VoidCallback onAdd;

  const _Header({required this.count, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR STORE / BANNERS',
            style: AppTextStyles.bodyMuted.copyWith(
              color: AppColors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text('Little moments. Big impressions.', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Add slides, switch them on or off, and drag the handle to '
            'change their order.',
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: AppDimensions.padding),
          AppButton(label: 'Add banner', trailingIcon: Icons.add, onPressed: onAdd),
          const SizedBox(height: AppDimensions.padding),
          Text('$count banners', style: AppTextStyles.bodyMuted),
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
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.view_carousel_outlined, size: 48, color: AppColors.fieldBorder),
          const SizedBox(height: 12),
          Text('No banners yet', style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text(
            'Without banners, the home screen shows no slides.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}