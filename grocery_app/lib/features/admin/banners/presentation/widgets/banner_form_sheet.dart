import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../data/models/banner_model.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../../../../../shared/widgets/confirm_dialog.dart';
import '../../../categories/presentation/providers/admin_categories_provider.dart';
import '../providers/admin_banners_provider.dart';
import 'banner_image_picker.dart';

// The sheet that slides up from the bottom to add or edit a banner.
// banner == null means a new banner.
// On success it closes and gives back a message like "Banner added."
class BannerFormSheet extends ConsumerStatefulWidget {
  final BannerModel? banner;
  final int nextOrder; // slide number for a new banner

  const BannerFormSheet({super.key, this.banner, required this.nextOrder});

  @override
  ConsumerState<BannerFormSheet> createState() => _BannerFormSheetState();
}

class _BannerFormSheetState extends ConsumerState<BannerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late String _linkType; // "none" or "category"
  late String _linkId;
  Uint8List? _pickedImage; // a new picture chosen on this sheet
  bool _imageMissing = false;
  bool _linkMissing = false;
  String _error = ''; // shown inside the sheet (a snackbar would be hidden)

  bool get _isEditing => widget.banner != null;

  @override
  void initState() {
    super.initState();
    final banner = widget.banner;
    _titleController = TextEditingController(text: banner?.title ?? '');
    _subtitleController = TextEditingController(text: banner?.subtitle ?? '');
    // Product links come later, so everything except "category" is "none".
    _linkType = banner?.linkType == 'category' ? 'category' : 'none';
    _linkId = _linkType == 'category' ? (banner?.linkId ?? '') : '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final hasImage = _pickedImage != null ||
        (widget.banner?.imageUrl.isNotEmpty ?? false);
    final needsLink = _linkType == 'category' && _linkId.isEmpty;
    setState(() {
      _imageMissing = !hasImage;
      _linkMissing = needsLink;
      _error = '';
    });

    // validate() runs first, so the field errors always show.
    if (!_formKey.currentState!.validate() || !hasImage || needsLink) return;

    final error = await ref.read(adminBannerActionsProvider.notifier).save(
          existing: widget.banner,
          title: _titleController.text,
          subtitle: _subtitleController.text,
          linkType: _linkType,
          linkId: _linkId,
          nextOrder: widget.nextOrder,
          newImage: _pickedImage,
        );

    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(_isEditing ? 'Banner updated.' : 'Banner added.');
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete banner?',
      message: 'This slide will be removed from the home screen. '
          'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final error = await ref
        .read(adminBannerActionsProvider.notifier)
        .delete(widget.banner!.id);

    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop('Banner deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminBannerActionsProvider);
    final categories = ref.watch(adminCategoriesProvider).valueOrNull ?? [];

    // Lifts the sheet above the keyboard.
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit banner' : 'Add banner',
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'This slide appears on the home screen of your customers.',
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: AppDimensions.padding),

              BannerImagePicker(
                pickedBytes: _pickedImage,
                existingUrl: widget.banner?.imageUrl ?? '',
                hasError: _imageMissing,
                onPicked: (bytes) => setState(() {
                  _pickedImage = bytes;
                  _imageMissing = false;
                  _error = '';
                }),
                onProblem: (message) => setState(() => _error = message),
              ),
              const SizedBox(height: 8),

              AppTextField(
                label: 'Title',
                controller: _titleController,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Title is required.';
                  if (text.length > 60) return 'Title is too long (max 60 letters).';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Subtitle (optional)',
                controller: _subtitleController,
                validator: (value) {
                  if ((value?.trim().length ?? 0) > 120) {
                    return 'Subtitle is too long (max 120 letters).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.padding),

              // ---------- What happens when a customer taps the slide ----------
              Text('When tapped, open', style: AppTextStyles.title),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('No link'),
                    selected: _linkType == 'none',
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() {
                      _linkType = 'none';
                      _linkId = '';
                      _linkMissing = false;
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('A category'),
                    selected: _linkType == 'category',
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _linkType = 'category'),
                  ),
                ],
              ),
              if (_linkType == 'category') ...[
                const SizedBox(height: 8),
                if (categories.isEmpty)
                  Text('Add a category first.', style: AppTextStyles.bodyMuted)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in categories)
                        ChoiceChip(
                          label: Text(category.name),
                          selected: _linkId == category.id,
                          selectedColor: AppColors.primary,
                          onSelected: (_) => setState(() {
                            _linkId = category.id;
                            _linkMissing = false;
                          }),
                        ),
                    ],
                  ),
                if (_linkMissing) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Please choose a category.',
                    style: AppTextStyles.bodyMuted.copyWith(color: AppColors.error),
                  ),
                ],
              ],
              const SizedBox(height: AppDimensions.padding),

              if (_error.isNotEmpty) ...[
                Text(
                  _error,
                  style: AppTextStyles.body.copyWith(color: AppColors.error),
                ),
                const SizedBox(height: 12),
              ],

              AppButton(
                label: _isEditing ? 'Save banner' : 'Add banner',
                isLoading: isLoading,
                onPressed: _save,
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              if (_isEditing)
                Center(
                  child: TextButton.icon(
                    onPressed: isLoading ? null : _delete,
                    style: TextButton.styleFrom(foregroundColor: AppColors.error),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete banner'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}