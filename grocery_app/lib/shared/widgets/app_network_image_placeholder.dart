import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

// A soft pink box with an icon. Shown while an image loads,
// when it fails, or when there is no image yet.
class AppNetworkImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final IconData icon;

  const AppNetworkImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.icon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(child: Icon(icon, color: AppColors.fieldBorder)),
    );
  }
}