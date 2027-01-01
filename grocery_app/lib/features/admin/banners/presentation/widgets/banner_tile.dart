import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../data/models/banner_model.dart';
import '../../../../../shared/widgets/app_image.dart';

// One row of the banner list: drag handle, picture, title, on/off switch.
// Tapping the row opens the edit sheet.
class BannerTile extends StatelessWidget {
  final BannerModel banner;
  final String linkText; // "No link" or "Opens: Fresh fruits"
  final Widget dragHandle;
  final VoidCallback onTap;
  final ValueChanged<bool> onActiveChanged;

  const BannerTile({
    super.key,
    required this.banner,
    required this.linkText,
    required this.dragHandle,
    required this.onTap,
    required this.onActiveChanged,
  });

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
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              dragHandle,
              const SizedBox(width: 6),
              AppImage(url: banner.imageUrl, width: 64, height: 44, borderRadius: 10),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      banner.title.isEmpty ? 'Untitled banner' : banner.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${banner.isActive ? 'Active' : 'Hidden'} · $linkText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMuted,
                    ),
                  ],
                ),
              ),
              Switch(
                value: banner.isActive,
                onChanged: onActiveChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}