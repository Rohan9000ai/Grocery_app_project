import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// The sections of the admin area (same list as the sidebar in the design).
enum AdminSection {
  overview('Overview', Icons.grid_view_outlined),
  orders('Orders', Icons.shopping_bag_outlined),
  categories('Categories & banners', Icons.dashboard_customize_outlined),
  items('Items', Icons.inventory_2_outlined),
  reports('Reports', Icons.bar_chart_outlined),
  settings('Settings', Icons.settings_outlined);

  final String label;
  final IconData icon;
  const AdminSection(this.label, this.icon);
}

// The side menu that slides in from the left on the admin shell.
class AdminDrawer extends ConsumerWidget {
  final AdminSection selected;
  final ValueChanged<AdminSection> onSelect;

  const AdminDrawer({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;

    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: logo and who is logged in
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco_outlined, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Text(
                        AppConstants.appName.toLowerCase(),
                        style: AppTextStyles.title.copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(user?.name ?? '', style: AppTextStyles.body),
                  Text('Store admin', style: AppTextStyles.bodyMuted),
                ],
              ),
            ),

            // One row for every section
            for (final section in AdminSection.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: ListTile(
                  leading: Icon(
                    section.icon,
                    color: section == selected
                        ? AppColors.accent
                        : AppColors.textMuted,
                  ),
                  title: Text(
                    section.label,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: section == selected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  selected: section == selected,
                  selectedTileColor: AppColors.fieldFill,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  onTap: () {
                    Navigator.of(context).pop(); // close the drawer
                    onSelect(section);
                  },
                ),
              ),

            const Spacer(),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: ListTile(
                leading: const Icon(Icons.logout, color: AppColors.textMuted),
                title: Text('Log out', style: AppTextStyles.body),
                onTap: () => ref.read(authRepositoryProvider).logout(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}