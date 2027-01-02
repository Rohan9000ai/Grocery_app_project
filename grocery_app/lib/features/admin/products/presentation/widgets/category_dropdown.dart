import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/app_dropdown.dart';
import '../../../categories/presentation/providers/admin_categories_provider.dart';

// Lets the admin choose which category a product belongs to.
// The list comes live from Firestore (the same list as the Categories tab).
class CategoryDropdown extends ConsumerWidget {
  final String? value; // the chosen category id
  final ValueChanged<String?> onChanged;

  const CategoryDropdown({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider);

    return categories.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: LinearProgressIndicator(color: AppColors.accent),
      ),
      error: (error, _) => Text(
        ErrorMapper.toMessage(error),
        style: AppTextStyles.body.copyWith(color: AppColors.error),
      ),
      data: (list) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppDropdown<String>(
            label: 'Category',
            value: value,
            onChanged: onChanged,
            validator: (choice) => choice == null ? 'Please choose a category.' : null,
            items: [
              for (final category in list)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(
                    category.isActive ? category.name : '${category.name} (hidden)',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          if (list.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'No categories yet. Add one in the Categories tab first.',
              style: AppTextStyles.bodyMuted,
            ),
          ],
        ],
      ),
    );
  }
}