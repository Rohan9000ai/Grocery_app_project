import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../data/services/image_upload_service.dart';
import '../../../../../shared/widgets/app_image.dart';

// The wide picture box on the banner form. Tap it to choose a picture.
// It only picks the picture. Uploading happens when the form is saved.
class BannerImagePicker extends StatelessWidget {
  final Uint8List? pickedBytes; // a picture chosen just now
  final String existingUrl; // the saved picture (when editing)
  final bool hasError; // show "please choose" under the box
  final ValueChanged<Uint8List> onPicked;
  final ValueChanged<String> onProblem; // e.g. "Image is too big"

  const BannerImagePicker({
    super.key,
    required this.pickedBytes,
    required this.existingUrl,
    required this.onPicked,
    required this.onProblem,
    this.hasError = false,
  });

  Future<void> _pick() async {
    // Opens the gallery (or the file chooser in Chrome).
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return; // the user cancelled

    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > ImageUploadService.maxBytes) {
      onProblem('Image is too big. Please choose one under 5 MB.');
      return;
    }
    onPicked(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final hasPicture = pickedBytes != null || existingUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Banner image', style: AppTextStyles.title),
            Text('Required', style: AppTextStyles.bodyMuted.copyWith(color: AppColors.accent)),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pick,
          // 16:9 is the shape of a wide slide on the home screen.
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppDimensions.radius),
                border: Border.all(
                  color: hasError ? AppColors.error : AppColors.fieldBorder,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radius),
                child: _preview(),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            'Please choose an image.',
            style: AppTextStyles.bodyMuted.copyWith(color: AppColors.error),
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.upload_outlined),
            label: Text(hasPicture ? 'Change image' : 'Choose image'),
          ),
        ),
      ],
    );
  }

  // What is shown inside the box.
  Widget _preview() {
    if (pickedBytes != null) {
      return Image.memory(pickedBytes!, fit: BoxFit.cover, width: double.infinity);
    }
    if (existingUrl.isNotEmpty) {
      return AppImage(
        url: existingUrl,
        width: double.infinity,
        height: double.infinity,
        borderRadius: 0,
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.upload_outlined, size: 28, color: AppColors.accent),
          const SizedBox(height: 6),
          Text('Choose a wide picture', style: AppTextStyles.title),
          const SizedBox(height: 2),
          Text('16:9 looks best · up to 5 MB', style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}