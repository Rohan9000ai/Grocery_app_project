import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../data/services/image_upload_service.dart';

// Lets the admin choose up to 5 photos. It only picks them.
// The photos are uploaded when the item is saved. The first one is the cover.
class ProductImageUploader extends StatelessWidget {
  final List<Uint8List> images;
  final ValueChanged<List<Uint8List>> onChanged;
  final ValueChanged<String> onProblem; // e.g. "a photo is too big"
  final bool hasError; // show "please add a photo"

  const ProductImageUploader({
    super.key,
    required this.images,
    required this.onChanged,
    required this.onProblem,
    this.hasError = false,
  });

  Future<void> _pickMore() async {
    final room = AppConstants.maxProductImages - images.length;
    if (room <= 0) return;

    // Opens the gallery (or the file chooser in Chrome), several photos at once.
    final files = await ImagePicker().pickMultiImage(
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (files.isEmpty) return; // the user cancelled

    if (files.length > room) {
      onProblem('You can add up to ${AppConstants.maxProductImages} photos.');
    }

    final added = <Uint8List>[];
    for (final file in files.take(room)) {
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > ImageUploadService.maxBytes) {
        onProblem('A photo was skipped because it is over 5 MB.');
        continue;
      }
      added.add(bytes);
    }
    if (added.isNotEmpty) onChanged([...images, ...added]);
  }

  @override
  Widget build(BuildContext context) {
    final canAddMore = images.length < AppConstants.maxProductImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${images.length} of ${AppConstants.maxProductImages} photos',
          style: AppTextStyles.bodyMuted,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < images.length; i++)
              _PhotoTile(
                bytes: images[i],
                isCover: i == 0,
                onRemove: () => onChanged([...images]..removeAt(i)),
              ),
            if (canAddMore) _AddTile(hasError: hasError, onTap: _pickMore),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            'Please add at least one photo to publish.',
            style: AppTextStyles.bodyMuted.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'JPG or PNG, up to 5 MB each. The first photo is the cover.',
          style: AppTextStyles.bodyMuted,
        ),
      ],
    );
  }
}

const double _tileSize = 96;

class _PhotoTile extends StatelessWidget {
  final Uint8List bytes;
  final bool isCover;
  final VoidCallback onRemove;

  const _PhotoTile({required this.bytes, required this.isCover, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _tileSize,
      height: _tileSize,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          if (isCover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Text('Cover', style: AppTextStyles.bodyMuted.copyWith(fontSize: 11)),
              ),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: const CircleAvatar(
                radius: 11,
                backgroundColor: AppColors.surface,
                child: Icon(Icons.close, size: 14, color: AppColors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  final bool hasError;
  final VoidCallback onTap;

  const _AddTile({required this.hasError, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _tileSize,
        height: _tileSize,
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          border: Border.all(color: hasError ? AppColors.error : AppColors.fieldBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_photo_alternate_outlined, color: AppColors.accent),
            const SizedBox(height: 4),
            Text('Add photo', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}