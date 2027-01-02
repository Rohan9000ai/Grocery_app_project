import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/di/providers.dart';
import '../../../../../core/errors/app_exception.dart';
import '../../../../../core/errors/error_mapper.dart';
import '../../../../../data/models/product_model.dart';
import '../../../../../data/models/variant_model.dart';
import '../../../../../data/repositories/product_repository.dart';

// Runs "save item" for the form.
// The state is one bool: "is a request running?" (shows the button spinner).
class AdminProductFormNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  ProductRepository get _repository => ref.read(productRepositoryProvider);

  // publish == true  -> customers can see the item.
  // publish == false -> saved as a draft (hidden from customers).
  // Returns null on success, or a friendly error message.
  Future<String?> save({
    required String name,
    required String description,
    required String categoryId,
    required String sku,
    required bool publish,
    required List<Uint8List> images,
    required List<VariantModel> variants,
  }) async {
    state = true;
    try {
      if (variants.isEmpty) {
        throw const AppException('Add at least one size.');
      }
      if (publish && images.isEmpty) {
        throw const AppException('Please add at least one photo to publish.');
      }
      if (images.length > AppConstants.maxProductImages) {
        throw const AppException('You can add up to 5 photos.');
      }

      // 1. Upload the photos one by one. The first one is the cover.
      final uploader = ref.read(imageUploadServiceProvider);
      final urls = <String>[];
      for (final bytes in images) {
        urls.add(await uploader.uploadImage(bytes));
      }

      // 2. Save the product and its sizes together.
      final product = ProductModel(
        id: '', // the repository makes the real id
        name: name.trim(),
        description: description.trim(),
        categoryId: categoryId,
        sku: sku.trim(),
        images: urls,
        isActive: publish,
        createdAt: DateTime.now(),
      );
      await _repository.createProduct(product, variants);
      return null;
    } catch (e) {
      return ErrorMapper.toMessage(e);
    } finally {
      state = false;
    }
  }
}

final adminProductFormProvider =
    NotifierProvider<AdminProductFormNotifier, bool>(
  AdminProductFormNotifier.new,
);