import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../providers/product_form_provider.dart';
import 'category_dropdown.dart';
import 'product_image_uploader.dart';
import 'variant_list_editor.dart';

// The "Add item" form: essentials, sizes and photos.
// It reports back through onDone (saved) or onCancel (cancelled).
class ProductForm extends ConsumerStatefulWidget {
  final void Function(String message) onDone;
  final VoidCallback onCancel;

  const ProductForm({super.key, required this.onDone, required this.onCancel});

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skuController = TextEditingController();
  final _variants = VariantListController();

  String? _categoryId;
  List<Uint8List> _images = [];
  bool _imagesMissing = false;
  bool _publishing = true; // which button was tapped (for its spinner)

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _variants.dispose();
    super.dispose();
  }

  // publish == true: customers can see it. false: saved as a draft.
  Future<void> _save({required bool publish}) async {
    FocusScope.of(context).unfocus();

    setState(() {
      _publishing = publish;
      _imagesMissing = publish && _images.isEmpty;
    });

    // validate() runs first, so every field error shows at the same time.
    final formIsValid = _formKey.currentState!.validate();
    if (!formIsValid || _imagesMissing) return;

    final error = await ref.read(adminProductFormProvider.notifier).save(
          name: _nameController.text,
          description: _descriptionController.text,
          categoryId: _categoryId!,
          sku: _skuController.text,
          publish: publish,
          images: _images,
          variants: _variants.toVariants(),
        );

    if (!mounted) return;
    if (error != null) {
      SnackbarHelper.showError(context, error);
      return;
    }
    widget.onDone(publish ? 'Item published.' : 'Draft saved.');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminProductFormProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Something fresh for your shelves.', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 4),
            Text('Add the details. We will make it look delicious.', style: AppTextStyles.bodyMuted),
            const SizedBox(height: AppDimensions.paddingLarge),

            // ---------- 01 The essentials ----------
            _SectionCard(
              number: '01',
              title: 'The essentials',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    label: 'Product name',
                    controller: _nameController,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Product name is required.';
                      if (text.length > 80) return 'Name is too long (max 80 letters).';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    maxLength: 500,
                    style: AppTextStyles.body,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CategoryDropdown(
                    value: _categoryId,
                    onChanged: (id) => setState(() => _categoryId = id),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'SKU (optional)',
                    controller: _skuController,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.padding),

            // ---------- 02 Sizes ----------
            _SectionCard(
              number: '02',
              title: 'A size for every basket',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add a size, set your price, and keep stock in check.',
                    style: AppTextStyles.bodyMuted,
                  ),
                  const SizedBox(height: AppDimensions.padding),
                  VariantListEditor(controller: _variants),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.padding),

            // ---------- 03 Photos ----------
            _SectionCard(
              number: '03',
              title: 'Photos',
              child: ProductImageUploader(
                images: _images,
                hasError: _imagesMissing,
                onChanged: (images) => setState(() {
                  _images = images;
                  _imagesMissing = false;
                }),
                onProblem: (message) => SnackbarHelper.showError(context, message),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLarge),

            AppButton(
              label: 'Publish item',
              isLoading: isLoading && _publishing,
              onPressed: isLoading ? null : () => _save(publish: true),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: isLoading ? null : () => _save(publish: false),
                child: Text(isLoading && !_publishing ? 'Saving...' : 'Save as draft'),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: isLoading ? null : widget.onCancel,
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// A white card with a numbered title, like "01 The essentials" in the design.
class _SectionCard extends StatelessWidget {
  final String number;
  final String title;
  final Widget child;

  const _SectionCard({required this.number, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
                child: Text(
                  number,
                  style: AppTextStyles.bodyMuted.copyWith(color: AppColors.accent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: AppTextStyles.title)),
            ],
          ),
          const SizedBox(height: AppDimensions.padding),
          child,
        ],
      ),
    );
  }
}