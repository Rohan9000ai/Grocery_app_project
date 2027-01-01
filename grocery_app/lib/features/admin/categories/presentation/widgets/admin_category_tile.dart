import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../data/models/category_model.dart';
import '../../../../../shared/widgets/app_image.dart';

// One row of the admin category list: picture, name, product count, Edit.
class AdminCategoryTile extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const AdminCategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radius);

    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AppImage(url: category.mainImageUrl, width: 64, height: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${category.productCount} products · order ${category.displayOrder}',
                      style: AppTextStyles.bodyMuted,
                    ),
                    // A hidden category is not shown to customers.
                    if (!category.isActive) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.softCard,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                        ),
                        child: Text('Hidden', style: AppTextStyles.bodyMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, size: 20, color: AppColors.accent),
            ],
          ),
        ),
      ),
    );
  }
}