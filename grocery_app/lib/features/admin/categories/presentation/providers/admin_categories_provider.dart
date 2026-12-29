import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/di/providers.dart';
import '../../../../../core/errors/app_exception.dart';
import '../../../../../core/errors/error_mapper.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../data/models/category_model.dart';
import '../../../../../data/repositories/category_repository.dart';

// The live list of all categories. It updates by itself when data changes.
final adminCategoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.watch(categoryRepositoryProvider).streamAll();
});

// Runs save and delete for the form.
// The state is one bool: "is a request running?" (shows the button spinner).
class AdminCategoryFormNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  CategoryRepository get _repository => ref.read(categoryRepositoryProvider);

  // existing == null means a new category.
  // Returns null on success, or a friendly error message.
  Future<String?> save({
    CategoryModel? existing,
    required String name,
    required String description,
    required int displayOrder,
    required bool isActive,
    Uint8List? newImage,
  }) {
    return _run(() async {
      // 1. Use the old picture, unless a new one was chosen.
      var imageUrl = existing?.mainImageUrl ?? '';
      if (newImage != null) {
        imageUrl = await ref.read(imageUploadServiceProvider).uploadImage(newImage);
      }
      if (imageUrl.isEmpty) {
        throw const AppException('Please choose a category image.');
      }

      // 2. Build the category and save it.
      final category = CategoryModel(
        id: existing?.id ?? '',
        name: name.trim(),
        slug: name.slug,
        description: description.trim(),
        mainImageUrl: imageUrl,
        displayOrder: displayOrder,
        isActive: isActive,
      );

      if (existing == null) {
        await _repository.addCategory(category);
      } else {
        await _repository.updateCategory(category);
      }
    });
  }

  Future<String?> delete(String id) => _run(() => _repository.deleteCategory(id));

  Future<String?> _run(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } catch (e) {
      return ErrorMapper.toMessage(e);
    } finally {
      state = false;
    }
  }
}

final adminCategoryFormProvider =
    NotifierProvider<AdminCategoryFormNotifier, bool>(
  AdminCategoryFormNotifier.new,
);