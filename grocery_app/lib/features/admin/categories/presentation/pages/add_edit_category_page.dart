import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/routes/route_names.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../data/models/category_model.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../../../../../shared/widgets/confirm_dialog.dart';
import '../../../../../shared/widgets/error_state_widget.dart';
import '../../../../../shared/widgets/loading_indicator.dart';
import '../providers/admin_categories_provider.dart';
import '../widgets/category_image_picker.dart';

// Goes back. If the page was opened directly (no page behind it), go home.
void _leaveCategoryForm(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(RouteNames.adminHome);
  }
}

// One page for both "Add category" and "Edit category".
// categoryId == null means a new category.
class AddEditCategoryPage extends ConsumerWidget {
  final String? categoryId;

  const AddEditCategoryPage({super.key, this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryId == null ? 'Add category' : 'Edit category'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _leaveCategoryForm(context),
        ),
      ),
      body: SafeArea(
        child: categories.when(
          loading: () => const LoadingIndicator(),
          error: (error, _) => ErrorStateWidget(
            message: ErrorMapper.toMessage(error),
            onRetry: () => ref.invalidate(adminCategoriesProvider),
          ),
          data: (list) {
            // New category: suggest the next display order number.
            if (categoryId == null) {
              final highest = list.fold<int>(
                0,
                (highest, c) => c.displayOrder > highest ? c.displayOrder : highest,
              );
              return _CategoryForm(suggestedOrder: highest + 1);
            }

            // Edit: find the category in the list.
            final matches = list.where((c) => c.id == categoryId);
            if (matches.isEmpty) {
              return const ErrorStateWidget(message: 'This category no longer exists.');
            }
            return _CategoryForm(
              category: matches.first,
              suggestedOrder: matches.first.displayOrder,
            );
          },
        ),
      ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  final CategoryModel? category;
  final int suggestedOrder;

  const _CategoryForm({this.category, required this.suggestedOrder});

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _orderController;
  late bool _isActive;
  Uint8List? _pickedImage; // a new picture chosen on this screen
  bool _imageMissing = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _descriptionController = TextEditingController(text: category?.description ?? '');
    _orderController = TextEditingController(text: widget.suggestedOrder.toString());
    _isActive = category?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    // A category needs a picture: a new one, or the saved one.
    final hasImage = _pickedImage != null ||
        (widget.category?.mainImageUrl.isNotEmpty ?? false);
    setState(() => _imageMissing = !hasImage);

    final formIsValid = _formKey.currentState!.validate();
    if (!formIsValid || !hasImage) return;

    final error = await ref.read(adminCategoryFormProvider.notifier).save(
          existing: widget.category,
          name: _nameController.text,
          description: _descriptionController.text,
          displayOrder: int.parse(_orderController.text.trim()),
          isActive: _isActive,
          newImage: _pickedImage,
        );

    if (!mounted) return;
    if (error != null) {
      SnackbarHelper.showError(context, error);
      return;
    }
    SnackbarHelper.showSuccess(
      context,
      _isEditing ? 'Category updated.' : 'Category added.',
    );
    _leaveCategoryForm(context);
  }

  Future<void> _delete() async {
    final category = widget.category!;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete category?',
      message: '"${category.name}" will be removed. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final error = await ref.read(adminCategoryFormProvider.notifier).delete(category.id);

    if (!mounted) return;
    if (error != null) {
      SnackbarHelper.showError(context, error);
      return;
    }
    SnackbarHelper.showSuccess(context, 'Category deleted.');
    _leaveCategoryForm(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(adminCategoryFormProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Make every aisle feel inviting.', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'A few thoughtful details help customers find their favorites.',
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: AppDimensions.paddingLarge),

            AppTextField(
              label: 'Category name',
              controller: _nameController,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Category name is required.';
                if (text.length > 50) return 'Name is too long (max 50 letters).';
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              maxLength: 200,
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),

            CategoryImagePicker(
              pickedBytes: _pickedImage,
              existingUrl: widget.category?.mainImageUrl ?? '',
              hasError: _imageMissing,
              onPicked: (bytes) => setState(() {
                _pickedImage = bytes;
                _imageMissing = false;
              }),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _orderController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                labelText: 'Display order (smaller shows first)',
              ),
              validator: (value) {
                final number = int.tryParse((value ?? '').trim());
                if (number == null) return 'Enter a number, 0 or more.';
                return null;
              },
            ),
            const SizedBox(height: 8),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Visible in storefront', style: AppTextStyles.title),
              subtitle: Text('Customers can browse this category.', style: AppTextStyles.bodyMuted),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: AppDimensions.padding),

            AppButton(
              label: 'Save category',
              isLoading: isLoading,
              onPressed: _save,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: isLoading ? null : () => _leaveCategoryForm(context),
                child: const Text('Cancel'),
              ),
            ),

            // Only when editing an existing category.
            if (_isEditing)
              Center(
                child: TextButton.icon(
                  onPressed: isLoading ? null : _delete,
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete category'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}